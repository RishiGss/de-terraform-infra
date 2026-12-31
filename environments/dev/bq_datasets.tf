# create BQ datasets
module "bq_datasets" {
  source = "../../modules/bq_dataset"

  for_each = toset([
    "bronze",
    "silver",
    "gold"
  ])

  dataset_id    = each.value
  description   = "${each.value} dataset in ${var.dev_project}"
  friendly_name = each.value
  region        = var.region
  project       = var.dev_project
}