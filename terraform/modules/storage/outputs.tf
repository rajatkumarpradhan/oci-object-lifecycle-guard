output "bucket_name" {
  value       = oci_objectstorage_bucket.guarded.name
  description = "Name of the guarded bucket."
}

output "bucket_id" {
  value       = oci_objectstorage_bucket.guarded.id
  description = "OCID of the guarded bucket."
}

output "test_surface" {
  value = {
    no_public_access = oci_objectstorage_bucket.guarded.access_type == "NoPublicAccess"
    versioning       = oci_objectstorage_bucket.guarded.versioning
    archive_days     = one([for r in oci_objectstorage_object_lifecycle_policy.guard.rules : r.time_amount if r.action == "ARCHIVE"])
    expire_days      = one([for r in oci_objectstorage_object_lifecycle_policy.guard.rules : r.time_amount if r.action == "DELETE"])
    rule_count       = length(oci_objectstorage_object_lifecycle_policy.guard.rules)
  }
  description = "Literal settings exposed for offline architecture tests."
}
