# Auth comes from the standard OCI provider chain (config file, instance
# principal, or environment variables). No credentials live in this repo.
provider "oci" {
  region = var.region
}
