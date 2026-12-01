variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the events rule."
}

variable "bucket_name" {
  type        = string
  description = "Bucket whose object-create events trigger the auditor."
}

variable "function_id" {
  type        = string
  description = "OCID of the auditor function invoked by the rule."
}

variable "display_name" {
  type        = string
  default     = "object-create-to-auditor"
  description = "Events rule display name."
}

variable "is_enabled" {
  type        = bool
  default     = true
  description = "Whether the rule is enabled."
}
