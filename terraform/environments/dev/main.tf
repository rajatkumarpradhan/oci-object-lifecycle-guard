module "storage" {
  source = "../../modules/storage"

  compartment_ocid   = var.compartment_ocid
  namespace          = var.namespace
  archive_after_days = var.archive_after_days
  freeform_tags = {
    project = "oci-object-lifecycle-guard"
    track   = "ootb"
  }
}

module "events" {
  source = "../../modules/events"

  compartment_ocid = var.compartment_ocid
  bucket_name      = module.storage.bucket_name
  function_id      = var.auditor_function_ocid
}

module "notifications" {
  source = "../../modules/notifications"

  compartment_ocid      = var.compartment_ocid
  subscription_endpoint = var.alert_email
}
