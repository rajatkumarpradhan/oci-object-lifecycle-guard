resource "oci_objectstorage_bucket" "guarded" {
  compartment_id = var.compartment_ocid
  namespace      = var.namespace
  name           = var.bucket_name
  access_type    = "NoPublicAccess"
  storage_tier   = "Standard"
  versioning     = "Enabled"
  freeform_tags  = var.freeform_tags
}

resource "oci_objectstorage_object_lifecycle_policy" "guard" {
  bucket    = oci_objectstorage_bucket.guarded.name
  namespace = var.namespace

  rules {
    name        = "archive-stale-objects"
    action      = "ARCHIVE"
    is_enabled  = true
    time_amount = var.archive_after_days
    time_unit   = "DAYS"
    target      = "objects"
  }

  rules {
    name        = "expire-ancient-versions"
    action      = "DELETE"
    is_enabled  = true
    time_amount = var.expire_versions_after_days
    time_unit   = "DAYS"
    target      = "previous-versions"
  }
}
