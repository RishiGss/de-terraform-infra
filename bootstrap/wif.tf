# Workload Identity Federation (WIF): lets GitHub Actions log in to the dev project without a key.
#
# 1. A GitHub job asks GitHub for a short-lived, signed token. It says which repo and which
#    environment the job belongs to.
# 2. Google checks the signature and the condition below.
# 3. If the repo and the environment have been granted access, the job may act as the service account.
#
# This is in bootstrap, and applied with your own user, because it decides who may become the
# provisioner. The provisioner must not be able to change that by itself.

# The pool: a container for identities from outside Google Cloud. On its own it gives no access.
resource "google_iam_workload_identity_pool" "dev_github_pool" {
  project                   = var.dev_project
  workload_identity_pool_id = "github-actions"
  display_name              = "GitHub Actions"
  description               = "Identities of GitHub Actions jobs that deploy to the dev project"

  # Terraform refuses to delete the pool. Reason: Google keeps the ID of a deleted pool
  # reserved for 30 days, so you couldn't simply create it again with the same ID
  lifecycle {
    prevent_destroy = true
  }

  # Switch on the APIs first. Without them, Google can't create the pool
  depends_on = [google_project_service.dev_api_services]
}

# The provider: Says whose tokens are trusted, which of them are accepted, and what to read from them.
resource "google_iam_workload_identity_pool_provider" "dev_github_provider" {
  project                            = var.dev_project
  workload_identity_pool_id          = google_iam_workload_identity_pool.dev_github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-oidc"
  display_name                       = "GitHub OIDC"

  # Every GitHub user in the world gets tokens from this same address.
  # That is why the condition below is essential
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  # First gate: only tokens from repos of this GitHub account.
  # The numeric ID is used, because a deleted account name can be taken by somebody else
  attribute_condition = "assertion.repository_owner_id == '${var.github_owner_id}'"

  # left = the name in Google Cloud, right = the value from GitHub's token ("assertion")
  attribute_mapping = {
    "google.subject" = "assertion.sub" # required. Shown in the audit logs

    # Repo and environment in one value, such as 123456/dev. A job without an environment
    # doesn't match any permission below, so it can't act as a service account
    "attribute.repo_env" = "assertion.repository_id + '/' + assertion.environment"
  }
}

# Second gate: only the infra repo, and only its GitHub environment "dev", may act as the provisioner
resource "google_service_account_iam_member" "dev_github_infra_provisioner" {
  service_account_id = google_service_account.dev_terraform_service_account.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.dev_github_pool.name}/attribute.repo_env/${var.github_infra_repo_id}/dev"
}