output "topic_id" {
  value       = oci_ons_notification_topic.findings.id
  description = "OCID of the findings topic."
}

output "test_surface" {
  value = {
    topic_name          = oci_ons_notification_topic.findings.name
    protocol            = oci_ons_subscription.email.protocol
    endpoint            = oci_ons_subscription.email.endpoint
    subscription_target = oci_ons_subscription.email.topic_id
    topic_id            = oci_ons_notification_topic.findings.id
  }
  description = "Literal settings exposed for offline architecture tests."
  sensitive   = true
}
