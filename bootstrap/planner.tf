# =========================================================================================
# THE PLANNER: a service account that can look, but not touch
# =========================================================================================
# WHY A SECOND SERVICE ACCOUNT?
#   For every pull request, GitHub runs "terraform plan" to show what would change.
#   That runs code which isn't reviewed or merged yet. If it ran as the provisioner,
#   such code could change or delete everything in the dev project.
#   The planner can only read. So the worst case is that somebody sees settings.
#
#     dev-tf-planner-sa       pull request     may read       GitHub environment dev-plan
#     dev-tf-provisioner-sa   after the merge  may change     GitHub environment dev
#
# This is in bootstrap, and applied with your own user, for the same reason as wif.tf:
# it decides who has access.
# =========================================================================================

resource "google_service_account" "dev_planner" {
  account_id   = var.dev_terraform_planner_sa_id
  display_name = "Service Account for Terraform to plan changes in the dev project"
  description  = "Read-only. Used by GitHub Actions to run terraform plan for pull requests."
  project      = var.dev_project
}

# ------------------------------------------------------------------------------
# WHAT IT MAY READ IN THE PROJECT
# ------------------------------------------------------------------------------
# "terraform plan" compares your code with what exists in Google Cloud. For that it must
# read the settings of every resource, and who has access to it (getIamPolicy).
#
# Why not the ready-made role "Viewer"? It is much wider, and would also give access to
# data. This list has no permission to read rows of a table or files in a bucket.
#
# When you add a new type of resource to environments/dev, the plan may fail with
# "Permission 'x.y.get' denied". Then add that permission here and apply bootstrap again.
resource "google_project_iam_custom_role" "dev_planner" {
  project     = var.dev_project
  role_id     = "terraformPlanner"
  title       = "Terraform Planner"
  description = "Reads the settings of the resources that Terraform manages, but no data"

  permissions = [
    # Project: its settings, and who has which role
    "resourcemanager.projects.get",
    "resourcemanager.projects.getIamPolicy",

    # Service accounts
    "iam.serviceAccounts.get",
    "iam.serviceAccounts.getIamPolicy",

    # Buckets: the settings, not the files in them
    "storage.buckets.get",
    "storage.buckets.getIamPolicy",

    # BigQuery: datasets and the structure of tables, not the rows
    "bigquery.datasets.get",
    "bigquery.datasets.getIamPolicy",
    "bigquery.tables.get",

    # Network
    "compute.networks.get",
    "compute.subnetworks.get",
    "compute.firewalls.get",
  ]
}

resource "google_project_iam_member" "dev_planner" {
  project = var.dev_project
  role    = google_project_iam_custom_role.dev_planner.name
  member  = google_service_account.dev_planner.member
}

# ------------------------------------------------------------------------------
# THE TERRAFORM STATE
# ------------------------------------------------------------------------------
# The state is Terraform's memory: the list of everything that it has created.
# The planner needs to read it, and only it: this role is for this one bucket.
# It can't write, so it can't set a lock either. That's why the workflow plans with
# -lock=false. Write access would be worse: unreviewed code could damage the state
resource "google_storage_bucket_iam_member" "dev_planner_state" {
  bucket = google_storage_bucket.dev_terraform_state_bucket.name
  role   = "roles/storage.objectViewer"
  member = google_service_account.dev_planner.member
}

# ------------------------------------------------------------------------------
# WHO MAY ACT AS THE PLANNER
# ------------------------------------------------------------------------------
# GitHub: jobs of the infra repo with the environment "dev-plan". Same idea as in wif.tf
resource "google_service_account_iam_member" "dev_github_infra_planner" {
  service_account_id = google_service_account.dev_planner.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.dev_github_pool.name}/attribute.repo_env/${var.github_infra_repo_id}/dev-plan"
}

# You: to try out on your laptop whether its permissions are enough
resource "google_service_account_iam_member" "dev_admin_planner" {
  service_account_id = google_service_account.dev_planner.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}