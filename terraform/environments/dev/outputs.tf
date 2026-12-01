output "bucket_name" {
  value       = module.storage.bucket_name
  description = "Name of the guarded bucket."
}

output "events_rule_id" {
  value       = module.events.rule_id
  description = "OCID of the object-create rule."
}

output "topic_id" {
  value       = module.notifications.topic_id
  description = "OCID of the findings topic."
}
