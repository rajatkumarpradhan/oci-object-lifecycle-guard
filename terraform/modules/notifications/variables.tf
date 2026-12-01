variable "compartment_ocid" {
  type        = string
  description = "Compartment that owns the notification topic."
}

variable "topic_name" {
  type        = string
  default     = "lifecycle-guard-alerts"
  description = "Name of the ONS topic for lifecycle findings."
}

variable "subscription_endpoint" {
  type        = string
  sensitive   = true
  description = "Email endpoint for findings. Sensitive; pass via environment, never commit."

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.subscription_endpoint))
    error_message = "subscription_endpoint must look like an email address."
  }
}
