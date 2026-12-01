variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the bucket."
}

variable "namespace" {
  type        = string
  description = "Object Storage namespace of the tenancy. Pass via variable; never commit."
}

variable "bucket_name" {
  type        = string
  default     = "lifecycle-guard-data"
  description = "Name of the guarded bucket."
}

variable "archive_after_days" {
  type        = number
  default     = 30
  description = "Archive objects not modified in this many days."

  validation {
    condition     = var.archive_after_days >= 1 && var.archive_after_days <= 3650
    error_message = "archive_after_days must be in [1, 3650]."
  }
}

variable "expire_versions_after_days" {
  type        = number
  default     = 90
  description = "Permanently delete previous versions after this many days."

  validation {
    condition     = var.expire_versions_after_days >= 1 && var.expire_versions_after_days <= 7300
    error_message = "expire_versions_after_days must be in [1, 7300]."
  }
}


variable "freeform_tags" {
  type        = map(string)
  default     = {}
  description = "Freeform tags applied to created resources."
}
