output "tenancy_ocid" {
  value = var.tenancy_ocid
}

output "user_ocid" {
  value = oci_identity_user.automation_user.id
}

output "fingerprint" {
  value = oci_identity_api_key.automation_api_key.fingerprint
}

output "region" {
  value = var.region
}

output "worker_compartment_id" {
  value = oci_identity_compartment.worker_compartment.id
}

output "automation_group_id" {
  value = oci_identity_group.automation_group.id
}