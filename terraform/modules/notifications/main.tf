resource "oci_ons_notification_topic" "findings" {
  compartment_id = var.compartment_ocid
  name           = var.topic_name
  description    = "Lifecycle guard findings"
}

resource "oci_ons_subscription" "email" {
  compartment_id = var.compartment_ocid
  topic_id       = oci_ons_notification_topic.findings.id
  protocol       = "EMAIL"
  endpoint       = var.subscription_endpoint
}
