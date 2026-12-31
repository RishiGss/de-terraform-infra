resource "google_bigquery_dataset" "bq_datasets" {
  dataset_id = var.dataset_id

  # Configures time travel to 7 days (168 hours)
  # can be from 48 to 168 hours (2 to 7 days)
  max_time_travel_hours = 168

  description   = var.description
  friendly_name = var.friendly_name
  labels        = var.labels
  location      = var.region
  project       = var.project

  # Deletion policy for the dataset.access
  # PREVENT: Blocks dataset deletion regardless of contents.
  # DELETE + true: Deletes the dataset along with its tables and views.
  # DELETE + false: Deletes only if the dataset is empty.
  deletion_policy            = var.prevent_destroy ? "PREVENT" : "DELETE"
  delete_contents_on_destroy = !var.prevent_destroy # bool
}