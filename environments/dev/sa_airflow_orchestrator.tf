# ---------------------------------------------------------------------
# Airflow Orchestrator SA and its IAM roles
# Only starts the jobs, no access to the data
# ---------------------------------------------------------------------

# create Airflow orchestrator service account
resource "google_service_account" "airflow_orchestrator_sa" {
  account_id      = var.airflow_orchestrator_sa_id
  project         = var.dev_project
  display_name    = "Service Account for Airflow Orchestrator — submits Dataproc batches (runs as dataproc-runtime-sa)"
  description     = "Submits and manages Dataproc Serverless batches on behalf of Airflow. Does not execute workloads itself — holds serviceAccountUser on dataproc-runtime-sa"
  deletion_policy = "PREVENT"
}

# assign project level roles to the Airflow orchestrator service account
resource "google_project_iam_member" "airflow_orch_sa_project_iam" {
  project = var.dev_project
  role    = "roles/dataproc.editor"
  member  = google_service_account.airflow_orchestrator_sa.member
}

# assign bucket level roles to the Airflow orchestrator service account
resource "google_storage_bucket_iam_member" "airflow_orch_sa_bucket_iam" {
  bucket = local.airflow_logs_bucket
  role   = "roles/storage.objectUser"
  member = google_service_account.airflow_orchestrator_sa.member
}

# grant the Airflow orchestrator service account the ability to act as the Dataproc runtime service account
resource "google_service_account_iam_member" "airflow_orch_sa_dataproc_runtime_iam" {
  service_account_id = google_service_account.dataproc_runtime_sa.name
  role               = "roles/iam.serviceAccountUser"
  member             = google_service_account.airflow_orchestrator_sa.member
}

# allow the admin user to impersonate the Airflow orchestrator service account
resource "google_service_account_iam_member" "airflow_orch_sa_iam" {
  service_account_id = google_service_account.airflow_orchestrator_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}