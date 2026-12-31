# Data Quality Audit Tables

resource "google_bigquery_table" "dq_rejected_records" {
  project         = var.dev_project
  dataset_id      = "data_quality"
  table_id        = "rejected_records"
  description     = "This table holds rows that didn't meet data quality expectations"
  schema          = file("${path.root}/../../bq_table_schema/rejected_records.json")
  deletion_policy = "PREVENT"
  labels          = { purpose = "data-quality", system = "platform" }
  clustering      = ["target_table", "run_date"]

  time_partitioning {
    type          = "DAY"
    field         = "rejected_at"
    expiration_ms = 7776000000 # 90 days
  }

  depends_on = [module.bq_datasets]
}

resource "google_bigquery_table" "dq_rule_results" {
  project         = var.dev_project
  dataset_id      = "data_quality"
  table_id        = "rule_results"
  description     = "This table stores data quality rule execution results"
  schema          = file("${path.root}/../../bq_table_schema/rule_results.json")
  deletion_policy = "PREVENT"
  labels          = { purpose = "data-quality", system = "platform" }
  clustering      = ["target_table"]

  time_partitioning {
    type  = "DAY"
    field = "run_date"
  }

  depends_on = [module.bq_datasets]
}

resource "google_bigquery_table" "dq_load_counts" {
  project         = var.dev_project
  dataset_id      = "data_quality"
  table_id        = "load_counts"
  description     = "This table stores batch data ingestion metrics"
  schema          = file("${path.root}/../../bq_table_schema/load_counts.json")
  deletion_policy = "PREVENT"
  labels          = { purpose = "data-quality", system = "platform" }
  clustering      = ["target_table"]

  time_partitioning {
    type  = "DAY"
    field = "run_date"
  }

  depends_on = [module.bq_datasets]
}