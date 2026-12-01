output "rule_id" {
  value       = oci_events_rule.object_create.id
  description = "OCID of the events rule."
}

output "test_surface" {
  value = {
    enabled         = oci_events_rule.object_create.is_enabled
    condition       = oci_events_rule.object_create.condition
    action_type     = one([for a in oci_events_rule.object_create.actions : one([for inner in a.action : inner.action_type])])
    function_target = one([for a in oci_events_rule.object_create.actions : one([for inner in a.action : inner.function_id])])
  }
  description = "Literal settings exposed for offline architecture tests."
}
