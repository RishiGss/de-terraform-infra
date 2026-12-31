# create BQ datasets
module "bq_datasets" {
  source = "../../modules/bq_dataset"

  for_each = toset([
    "bronze",
    "silver",
    "gold",
    "data_quality"
  ])

  dataset_id      = each.value
  description     = "${each.value} dataset in ${var.dev_project}"
  friendly_name   = each.value
  region          = var.region
  project         = var.dev_project
  prevent_destroy = false # dev can be torn down
}