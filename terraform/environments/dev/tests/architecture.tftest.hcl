# Architecture tests. The OCI provider is MOCKED: no tenancy, no credentials,
# no live resources. Plan runs verify literal settings via module test
# surfaces; an apply run against the mock verifies cross-resource wiring.

mock_provider "oci" {}

variables {
  compartment_ocid      = "ocid1.compartment.oc1..tftest"
  namespace             = "tftestns"
  alert_email           = "alerts@example.com"
  auditor_function_ocid = "ocid1.fnfunc.oc1..tftest"
  archive_after_days    = 30
}

run "bucket_is_private_and_versioned" {
  command = plan

  assert {
    condition     = module.storage.test_surface.no_public_access == true
    error_message = "bucket must block public access"
  }

  assert {
    condition     = module.storage.test_surface.versioning == "Enabled"
    error_message = "bucket must have versioning enabled"
  }
}

run "lifecycle_rules_bounds" {
  command = plan

  assert {
    condition     = tonumber(module.storage.test_surface.archive_days) == 30
    error_message = "stale objects must archive after 30 days by default"
  }

  assert {
    condition     = tonumber(module.storage.test_surface.expire_days) > tonumber(module.storage.test_surface.archive_days)
    error_message = "version expiry must be later than archival"
  }

  assert {
    condition     = module.storage.test_surface.rule_count == 2
    error_message = "exactly two lifecycle rules (archive, expire)"
  }

}

run "events_rule_matches_object_create" {
  command = plan

  assert {
    condition     = module.events.test_surface.enabled == true
    error_message = "events rule must be enabled by default"
  }

  assert {
    condition     = strcontains(module.events.test_surface.condition, "createobject")
    error_message = "rule condition must match object-create events"
  }

  assert {
    condition     = strcontains(module.events.test_surface.condition, "lifecycle-guard-data")
    error_message = "rule condition must scope to the guarded bucket"
  }

  assert {
    condition     = module.events.test_surface.action_type == "FAAS"
    error_message = "rule action must invoke a function (FAAS)"
  }
}

run "topic_and_email_subscription" {
  command = plan

  assert {
    condition     = module.notifications.test_surface.topic_name == "lifecycle-guard-alerts"
    error_message = "topic name must be the findings topic"
  }

  assert {
    condition     = module.notifications.test_surface.protocol == "EMAIL"
    error_message = "subscription protocol must be EMAIL"
  }

  assert {
    condition     = module.notifications.test_surface.endpoint == "alerts@example.com"
    error_message = "subscription endpoint must be the configured email"
  }
}

run "wiring_apply" {
  command = apply

  assert {
    condition     = module.events.test_surface.function_target == "ocid1.fnfunc.oc1..tftest"
    error_message = "events rule must target the configured auditor function"
  }

  assert {
    condition     = module.notifications.test_surface.subscription_target == module.notifications.test_surface.topic_id
    error_message = "subscription must attach to the findings topic"
  }
}
