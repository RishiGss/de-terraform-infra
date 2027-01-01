# Service Account for Terraform to provision resources in the dev project
resource "google_service_account" "dev_terraform_service_account" {
  account_id      = var.dev_terraform_service_account_id
  display_name    = "Service Account for Terraform to provision resources in the dev project"
  description     = "This service account is used by Terraform to provision resources in the dev project."
  project         = var.dev_project
  deletion_policy = "PREVENT"
}

# IAM roles for the service account to provision resources in the dev project
resource "google_project_iam_member" "dev_tf_sa_iam_member" {

  for_each = toset([
    "roles/storage.admin",                   # Manage GCS buckets and objects
    "roles/bigquery.admin",                  # Manage BigQuery resources and jobs
    "roles/iam.serviceAccountAdmin",         # Manage service accounts (not keys)
    "roles/resourcemanager.projectIamAdmin", # Manage project-level IAM policies
    "roles/compute.networkAdmin",            # Manage VPC networks, subnets and routes
    "roles/compute.securityAdmin",           # Manage firewall rules and security policies
    "roles/pubsub.admin"                     # Manage Pub/Sub topics and subscriptions
  ])

  project = var.dev_project
  member  = "serviceAccount:${google_service_account.dev_terraform_service_account.email}"
  role    = each.value
}

# API services to enable for the dev project
resource "google_project_service" "dev_api_services" {
  for_each = toset([
    "bigquery.googleapis.com",             # BigQuery datasets, tables and jobs
    "compute.googleapis.com",              # Compute Engine (VMs, VPC, subnets, firewalls)
    "dataproc.googleapis.com",             # Dataproc clusters and batches
    "iam.googleapis.com",                  # Service accounts and IAM policies
    "iamcredentials.googleapis.com",       # Service account impersonation (short-lived tokens)
    "logging.googleapis.com",              # Cloud Logging
    "monitoring.googleapis.com",           # Cloud Monitoring and metrics
    "storage.googleapis.com",              # Cloud Storage buckets and objects
    "cloudresourcemanager.googleapis.com", # Project metadata and IAM policies
    "sts.googleapis.com"                   # Security Token Service and WIF
  ])

  project            = var.dev_project
  service            = each.value
  disable_on_destroy = false # Prevents accidental disabling of critical APIs when destroying the Terraform state
}

# IAM role for the admin user to impersonate the service account
resource "google_service_account_iam_member" "admin_sa_iam_member" {
  service_account_id = google_service_account.dev_terraform_service_account.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}

# GCS bucket to store Terraform state for the dev project
resource "google_storage_bucket" "dev_terraform_state_bucket" {
  name                        = var.dev_terraform_state_bucket_name
  location                    = var.region
  project                     = var.dev_project
  storage_class               = "STANDARD"
  deletion_policy             = "PREVENT"  # Terraform-side enforcement to prevent accidental deletion of the bucket
  public_access_prevention    = "enforced" # GCP-side enforcement to prevent public access to the bucket
  uniform_bucket_level_access = true
  versioning {
    enabled = true
  }
  labels = {
    env          = "dev",
    system       = "platform",
    purpose      = "terraform-state"
    "managed-by" = "terraform",
    owner        = "rishi"
  }
  lifecycle {
    prevent_destroy = true # Terraform-side enforcement to prevent accidental deletion of the bucket
  }
}