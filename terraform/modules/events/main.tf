resource "oci_events_rule" "object_create" {
  compartment_id = var.compartment_ocid
  display_name   = var.display_name
  description    = "Route object-create events to the lifecycle auditor function"
  is_enabled     = var.is_enabled

  condition = jsonencode({
    eventType = ["com.oraclecloud.objectstorage.createobject"]
    data = {
      additionalDetails = {
        bucketName = [var.bucket_name]
      }
    }
  })

  actions {
    action {
      action_type = "FAAS"
      is_enabled  = true
      function_id = var.function_id
    }
  }
}
