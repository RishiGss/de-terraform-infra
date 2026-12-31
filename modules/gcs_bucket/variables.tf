variable "location" {
  description = "The default region to deploy resources in"
  type        = string
}

variable "project" {
  description = "The GCP project ID where the GCS bucket will be created"
  type        = string
}

variable "bucket_name" {
  description = "The name of the GCS bucket to be created"
  type        = string
}

variable "storage_class" {
  description = "The storage class of the GCS bucket to be created"
  type        = string
  default     = "STANDARD"
}

variable "prevent_destroy" {
  description = "Whether to prevent the GCS bucket from being destroyed"
  type        = bool
  default     = false
}

variable "labels" {
  description = "The labels to be applied to the GCS bucket"
  type        = map(string)
  default     = {}
}

variable "versioning_enabled" {
  description = "Whether to enable versioning for the GCS bucket"
  type        = bool
  default     = false
}

variable "soft_delete_days" {
  description = "The number of days to retain soft-deleted objects in the GCS bucket"
  type        = number
  default     = 7
}

variable "noncurrent_object_retention_days" {
  description = "The number of days after which noncurrent versions of objects will be deleted"
  type        = number
  default     = null
}

variable "current_object_retention_days" {
  description = "The number of days after which current versions of objects will be deleted"
  type        = number
  default     = null
}