# oci-object-lifecycle-guard

Out-of-the-box data lifecycle guardrails on Oracle Cloud Infrastructure using
only built-in services: an **Object Storage** bucket with lifecycle rules
(archive stale objects, expire ancient versions), an
**Events** rule matching object-create events, a **Notifications (ONS)** topic
with an email subscription, and a small Python **auditor Function**. All
expressed as tested Terraform modules plus unit-tested function code.

## Deployment status (read this first)

**Nothing in this repo has been applied to a live OCI tenancy.** What has
actually run, in CI and locally:

- `terraform fmt -check`, `terraform init -backend=false`, `terraform validate` against the real OCI provider schema
- `terraform test` with a **mocked** OCI provider (5 runs, offline, no cloud calls)
- Python unit tests for the auditor (offline, no cloud calls)

It has **not** been deployed, and no screenshots here show a live OCI console
session. The Terraform is written to be apply-ready for a real tenancy
(variables, no hard-coded OCIDs), but applying it would create real resources
and needs the owner's approval and credentials first.

## Architecture (all built-in OCI services)

```
Object Storage bucket ── lifecycle rules (ARCHIVE after N days, DELETE versions after M days)
        │ object-create events
        ▼
OCI Events rule ──► OCI Functions auditor (Python) ──► ONS topic ──► email subscription
```

- `terraform/modules/storage` - bucket, lifecycle policy
- `terraform/modules/events` - Events rule matching object-create in the bucket
- `terraform/modules/notifications` - ONS topic + email subscription
- `terraform/environments/dev` - composition root wiring the three modules
- `fn/audit/auditor.py` - dependency-free auditor: validates an object event,
  classifies the object against lifecycle policy bounds, formats the finding

## What is real vs simulated

| Piece | Status |
| --- | --- |
| Terraform modules, environment, CI workflow | Real code, validated and tested offline |
| `terraform test` results | Real runs against a mocked provider |
| Python auditor + tests | Real code, real executed tests |
| Any live bucket, lifecycle policy, rule or function | **Not created** - requires tenancy + approval |

## Local checks

```
terraform -chdir=terraform/environments/dev init -backend=false
terraform -chdir=terraform/environments/dev validate
terraform -chdir=terraform/environments/dev test
python -m unittest discover -s tests -v
```

CI runs the same four commands on every push (see `.github/workflows/ci.yml`).
