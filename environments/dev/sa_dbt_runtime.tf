# --------------------------------------------------------------------
# dbt runtime service account and its IAM roles
# Reads silver and builds gold
# --------------------------------------------------------------------

# create dbt runtime service account
resource "google_service_account" "dbt_runtime_sa" {
  account_id      = var.dbt_runtime_sa_id
  project         = var.dev_project
  display_name    = "Service Account for dbt Runtime"
  description     = "This service account is used by dbt at runtime"
  deletion_policy = "PREVENT"
}

# assign project level roles to the dbt runtime service account
resource "google_project_iam_member" "dbt_sa_project_iam" {
  project = var.dev_project
  role    = "roles/bigquery.jobUser"
  member  = google_service_account.dbt_runtime_sa.member # implicit dependency
}

# assign dataset level roles to the dbt runtime service account
resource "google_bigquery_dataset_iam_member" "dbt_sa_bq_iam" {
  for_each = {
    silver = "roles/bigquery.dataViewer" # read-only access to silver
    gold   = "roles/bigquery.dataEditor" # write access to gold
  }

  project    = var.dev_project
  dataset_id = each.key
  role       = each.value
  member     = google_service_account.dbt_runtime_sa.member # implicit dependency
  depends_on = [module.bq_datasets]                         # explicit dependency to ensure datasets are created before assigning IAM roles 
}

# allow the admin user to impersonate the dbt runtime service account
resource "google_service_account_iam_member" "dbt_sa_iam" {
  service_account_id = google_service_account.dbt_runtime_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}" # implicit dependency
}