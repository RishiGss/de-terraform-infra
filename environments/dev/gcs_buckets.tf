locals {

  # GCS bucket labels and other properties
  dev_gcs_buckets = {
    raw = {
      labels                           = { purpose = "datalake", system = "lakehouse" },
      versioning_enabled               = true,
      noncurrent_object_retention_days = 30
    }

    curated = {
      labels                           = { purpose = "datalake", system = "lakehouse" },
      versioning_enabled               = true,
      noncurrent_object_retention_days = 30
    }

    airflow-logs = {
      labels                        = { purpose = "airflow-logs", system = "platform" },
      versioning_enabled            = false,
      current_object_retention_days = 60
    }

    code = {
      labels             = { purpose = "code", system = "platform" },
      versioning_enabled = false,
      soft_delete_days   = 0
    }

    dead-letter = {
      labels                           = { purpose = "dead-letter", system = "platform" },
      versioning_enabled               = true,
      noncurrent_object_retention_days = 30
    }

    spark-staging = {
      labels                        = { purpose = "spark-staging", system = "platform" },
      versioning_enabled            = false,
      current_object_retention_days = 30,
      soft_delete_days              = 0
    }

    spark-temp = {
      labels                        = { purpose = "spark-temp", system = "platform" },
      versioning_enabled            = false,
      current_object_retention_days = 30,
      soft_delete_days              = 0
    }

  }

  # Map of bucket names for easy reference
  bucket_names = {
    for k, m in module.gcs_buckets : k => m.gcs_bucket_output.name # read attribute from child module output
  }

  datalake_buckets = {
    raw     = local.bucket_names["raw"]
    curated = local.bucket_names["curated"]
  }

  airflow_logs_bucket = local.bucket_names["airflow-logs"]

}

# create GCS buckets
module "gcs_buckets" {
  source = "../../modules/gcs_bucket"

  for_each = local.dev_gcs_buckets

  bucket_name   = "${var.dev_project}-${each.key}"
  location      = var.region
  project       = var.dev_project
  storage_class = "STANDARD"

  labels = each.value.labels

  versioning_enabled               = each.value.versioning_enabled
  noncurrent_object_retention_days = try(each.value.noncurrent_object_retention_days, null)
  current_object_retention_days    = try(each.value.current_object_retention_days, null)
  soft_delete_days                 = try(each.value.soft_delete_days, 7)
}