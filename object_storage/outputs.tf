# Output the Object Storage Namespace
output "object_storage_namespace" {
  description = "The Object Storage namespace of the tenancy"
  value       = data.oci_objectstorage_namespace.namespace.namespace
}

# Output the Bucket Name
output "bucket_name" {
  description = "The name of the Object Storage bucket"
  value       = oci_objectstorage_bucket.saturn_bucket.name
}

# Output the Bucket OCID
output "bucket_ocid" {
  description = "The OCID of the Object Storage bucket"
  value       = oci_objectstorage_bucket.saturn_bucket.id
}

# Output the Compartment ID where the bucket is created
output "bucket_compartment_id" {
  description = "The OCID of the compartment where the bucket is created"
  value       = oci_objectstorage_bucket.saturn_bucket.compartment_id
}