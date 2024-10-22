# Output the VCN ID and subnets
output "vcn_id" {
  value = oci_core_vcn.vcn.id
}

output "public_subnets" {
  value = oci_core_subnet.public_subnets[*].id
}

output "private_subnets" {
  value = oci_core_subnet.private_subnets[*].id
}