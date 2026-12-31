resource "google_storage_bucket" "gcs_buckets" {
  name          = var.bucket_name
  location      = var.location
  project       = var.project
  storage_class = var.storage_class
  labels        = var.labels

  # Same for every bucket: IAM only, never public
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  # Versioning configuration for the GCS bucket.
  versioning {
    enabled = var.versioning_enabled
  }

  # Soft delete configuration for the GCS bucket.
  soft_delete_policy {
    retention_duration_seconds = var.soft_delete_days * 86400 # days to seconds
  }

  # Set the deletion policy based on the prevent_destroy variable.
  # If prevent_destroy is true, the bucket will have a deletion policy of "PREVENT", which means it cannot be destroyed.
  # If prevent_destroy is false, the bucket will have a deletion policy of "DELETE", allowing it to be destroyed.
  deletion_policy = var.prevent_destroy ? "PREVENT" : "DELETE"

  # GCS Object Lifecycle Management rule - Implemented using dynamic blocks separately for noncurrent and current objects.
  # 'content' defines the actual nested block that Terraform should generate for every iteration of for_each.

  # Dynamic block for versioned objects (noncurrent versions)
  # This block will only be created if noncurrent_object_retention_days is not null.
  # Delete noncurrent versions of objects after the specified number of days.
  dynamic "lifecycle_rule" {
    for_each = var.noncurrent_object_retention_days == null ? [] : [var.noncurrent_object_retention_days]

    content {
      condition {
        days_since_noncurrent_time = lifecycle_rule.value
        with_state                 = "ARCHIVED"
      }

      action {
        type = "Delete"
      }
    }
  }

  # Dynamic block for current objects
  # This block will only be created if current_object_retention_days is not null.
  # Delete current versions of objects after the specified number of days.
  dynamic "lifecycle_rule" {
    for_each = var.current_object_retention_days == null ? [] : [var.current_object_retention_days]

    content {
      condition {
        age        = lifecycle_rule.value
        with_state = "LIVE"
      }

      action {
        type = "Delete"
      }
    }
  }

}