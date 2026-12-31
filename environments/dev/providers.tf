provider "google" {
  # Configuration options
  project                     = var.dev_project
  region                      = var.region
  impersonate_service_account = local.dev_tf_provisioner_sa_email
  default_labels = {
    env          = "dev",
    "managed-by" = "terraform",
    owner        = "rishi"
  }
  add_terraform_attribution_label = true
}