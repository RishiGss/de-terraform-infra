# --------------------------------------------------------------------
# Dataproc runtime service account and its IAM roles
# Runs the Spark jobs and reads/writes the data
# --------------------------------------------------------------------

# create Dataproc runtime service account
resource "google_service_account" "dataproc_runtime_sa" {
  account_id      = var.dataproc_runtime_sa_id
  project         = var.dev_project
  display_name    = "Service Account for Dataproc Runtime"
  description     = "This service account is used by Dataproc at runtime"
  deletion_policy = "PREVENT"
}

# assign project level roles to the Dataproc runtime service account
resource "google_project_iam_member" "dataproc_sa_project_iam" {
  for_each = toset([
    "roles/dataproc.serverlessNode", # run serverless batches # TODO: add logging & monitoring permissions for Dataproc Serverless jobs after removing Dataproc worker role.
    "roles/dataproc.worker",         # # TODO: remove after transition to serverless; Execute Dataproc clusters jobs (has logging & monitoring permissions)
    "roles/bigquery.jobUser"         # execute BigQuery jobs
  ])

  project = var.dev_project
  role    = each.value
  member  = google_service_account.dataproc_runtime_sa.member # implicit dependency
}

# assign bucket level roles to the Dataproc runtime service account for the datalake buckets
resource "google_storage_bucket_iam_member" "dataproc_sa_datalake_bucket_iam" {
  for_each = local.datalake_buckets

  bucket = each.value # read attribute from local.datalake_buckets
  role   = "roles/storage.objectAdmin"
  member = google_service_account.dataproc_runtime_sa.member # implicit dependency
}

# assign bucket level roles to the Dataproc runtime service account for supporting buckets
resource "google_storage_bucket_iam_member" "dataproc_sa_supporting_buckets_iam" {
  for_each = {
    code          = "roles/storage.objectViewer" # read-only access to code bucket
    dead-letter   = "roles/storage.objectUser"
    spark-staging = "roles/storage.objectUser"
    spark-temp    = "roles/storage.objectUser"
  }

  bucket = local.bucket_names[each.key] # read attribute from local.bucket_names
  role   = each.value
  member = google_service_account.dataproc_runtime_sa.member # implicit dependency
}

# assign dataset level roles to the Dataproc runtime service account
resource "google_bigquery_dataset_iam_member" "dataproc_sa_bq_iam" {
  for_each = module.bq_datasets # implicit dependency

  project    = var.dev_project
  dataset_id = each.key
  role       = "roles/bigquery.dataEditor"
  member     = google_service_account.dataproc_runtime_sa.member # implicit dependency
}

# allow the admin user to impersonate the Dataproc runtime service account
resource "google_service_account_iam_member" "dataproc_sa_iam" {
  service_account_id = google_service_account.dataproc_runtime_sa.name # implicit dependency
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}