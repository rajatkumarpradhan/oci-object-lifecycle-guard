variable "region" {
  type        = string
  default     = "ap-hyderabad-1"
  description = "OCI region for the provider."
}

variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns every resource in this stack. Pass via TF_VAR_compartment_ocid; never commit."
}

variable "namespace" {
  type        = string
  description = "Object Storage namespace of the tenancy. Pass via TF_VAR_namespace; never commit."
}

variable "alert_email" {
  type        = string
  sensitive   = true
  description = "Email endpoint for lifecycle findings. Sensitive; pass via environment, never commit."
}

variable "auditor_function_ocid" {
  type        = string
  description = "OCID of a pre-deployed auditor function. Pass via TF_VAR_auditor_function_ocid; never commit."
}

variable "archive_after_days" {
  type        = number
  default     = 30
  description = "Archive objects not modified in this many days."
}
