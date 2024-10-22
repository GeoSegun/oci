output "saturn_nfs_fss_id" {
  value = oci_file_storage_file_system.saturn_nfs_fss[0].id
  description = "The OCID of the file system"
}

output "saturn_nfs_fss_security_list_id" {
  value = oci_core_security_list.saturn_nfs_fss[0].id
  description = "The OCID of the security list"
}
