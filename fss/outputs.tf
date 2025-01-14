output "saturn_nfs_fss_id" {
  value = oci_file_storage_file_system.saturn_nfs_fss[0].id
  description = "The OCID of the file system"
}

