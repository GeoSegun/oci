provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

data "oci_objectstorage_namespace" "namespace" {}

resource "oci_objectstorage_bucket" "saturn_bucket" {
  namespace      = data.oci_objectstorage_namespace.namespace.namespace
  name           = var.saturn_bucket_name
  compartment_id = var.compartment_id
}

resource "oci_objectstorage_object_lifecycle_policy" "saturn_bucket_lifecycle" {
  count     = var.object_storage_enabled ? 1 : 0
  namespace = data.oci_objectstorage_namespace.namespace.namespace
  bucket    = oci_objectstorage_bucket.saturn_bucket.name

  rules {
    name       = "saturnfs-expire-incomplete-uploads"
    action     = "DELETE"
    time_amount = var.object_storage_upload_expiration_days
    time_unit  = "DAYS"
    is_enabled = true
  }
}
