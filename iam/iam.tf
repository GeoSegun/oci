provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

# Create a compartment for resources
resource "oci_identity_compartment" "worker_compartment" {
  compartment_id = var.tenancy_ocid
  name           = "worker_compartment"
  description    = "Compartment for managing resources"
}

# Create a user (service account) for automation
resource "oci_identity_user" "automation_user" {
  compartment_id = var.tenancy_ocid
  name           = "automation_user"
  description    = "Service account for automation"
  email          = var.service_account_email  # Ensure this email is valid
}

# Create an API key for the user using the public key
resource "oci_identity_api_key" "automation_api_key" {
  user_id    = oci_identity_user.automation_user.id
  key_value  = file(var.service_account_public_key_path)  # Read the public key from file
}

# Create a group for automation users
resource "oci_identity_group" "automation_group" {
  compartment_id = var.tenancy_ocid  # Root tenancy compartment
  name           = "automation-group"
  description    = "Group for automation users"

  depends_on = [oci_identity_compartment.worker_compartment]
}

# Add the user to the group
resource "oci_identity_user_group_membership" "automation_user_group_membership" {
  user_id = oci_identity_user.automation_user.id
  group_id = oci_identity_group.automation_group.id

  depends_on = [
    oci_identity_user.automation_user,
    oci_identity_group.automation_group
  ]
}

# Create a policy for the group to manage resources in the compartment
resource "oci_identity_policy" "automation_policy" {
  compartment_id = oci_identity_compartment.worker_compartment.id
  name           = "automation-policy"
  description    = "Policy to allow the automation group to manage resources"
  statements     = [
    "Allow group ${oci_identity_group.automation_group.name} to manage all-resources in compartment ${oci_identity_compartment.worker_compartment.name}"
  ]

  depends_on = [
    oci_identity_compartment.worker_compartment,
    oci_identity_group.automation_group
  ]
}

# Policy for Object Storage lifecycle management
resource "oci_identity_policy" "object_storage_lifecycle_policy" {
  compartment_id = oci_identity_compartment.worker_compartment.id
  name           = "object-storage-lifecycle-policy"
  description    = "Policy to allow Object Storage service to manage lifecycle rules"
  statements     = [
    "Allow service objectstorage-${var.region} to manage object-family in compartment ${oci_identity_compartment.worker_compartment.name}"
  ]

  depends_on = [
    oci_identity_compartment.worker_compartment
  ]
}

# Policy for managing networking resources (VCNs, subnets, etc.)
resource "oci_identity_policy" "networking_policy" {
  compartment_id = oci_identity_compartment.worker_compartment.id
  name           = "networking-policy"
  description    = "Policy to allow the automation group to manage networking resources"
  statements     = [
    "Allow group ${oci_identity_group.automation_group.name} to manage virtual-network-family in compartment ${oci_identity_compartment.worker_compartment.name}"
  ]

  depends_on = [
    oci_identity_compartment.worker_compartment
  ]
}

resource "oci_identity_policy" "vcns_nat_management" {
  compartment_id = var.tenancy_ocid  # Or the specific compartment where the VCN is being created
  name           = "vcn-nat-management-policy"
  description    = "Allow group to manage VCNs, subnets, gateways, and NAT gateways"
  statements     = [
    "Allow group ${oci_identity_group.automation_group.name} to manage virtual-network-family in compartment ${oci_identity_compartment.worker_compartment.name}"
  ]
}

resource "oci_identity_policy" "subnets_route_tables_policy" {
  compartment_id = oci_identity_compartment.worker_compartment.id
  name           = "subnets-route-tables-policy"
  description    = "Allow group to manage subnets, route tables, and security lists"
  statements     = [
    "Allow group ${oci_identity_group.automation_group.name} to manage virtual-network-family in compartment ${oci_identity_compartment.worker_compartment.name}"
  ]
}

resource "oci_identity_policy" "tenancy_networking_policy" {
  compartment_id = var.tenancy_ocid  # Apply to the root compartment
  name           = "tenancy-networking-policy"
  description    = "Allow automation group to manage networking resources in the entire tenancy"
  statements     = [
    "Allow group ${oci_identity_group.automation_group.name} to manage virtual-network-family in tenancy"
  ]
}