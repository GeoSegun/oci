provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

resource "oci_core_security_list" "saturn_nfs_fss" {
  count = var.manage_fss ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "saturn-nfs-fss-security-list"

  ingress_security_rules {
    protocol = "6" # TCP
    source   = var.vcn_cidr
    tcp_options {
      min = 2049
      max = 2049
    }
    description = "Allow NFS traffic (port 2049)"
  }

  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
  }

  freeform_tags = merge(
    var.tags,
    {
      app = "saturn"
    }
  )
}

resource "oci_file_storage_file_system" "saturn_nfs_fss" {
  count = var.manage_fss ? 1 : 0
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  display_name        = "saturn-nfs-fss"
  freeform_tags = {
    app = "saturn"
  }
}

resource "oci_file_storage_mount_target" "standard_mount_target" {
  count = var.manage_fss ? 1 : 0
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  subnet_id           = length(var.worker_subnet_ids) > 0 ? var.worker_subnet_ids[0] : null
  display_name        = "saturn-nfs-standard-mount-target"
  freeform_tags = {
    app = "saturn"
  }
}

resource "oci_file_storage_export" "saturn_nfs_fss_export" {
  count = var.manage_fss && length(oci_file_storage_mount_target.standard_mount_target) > 0 ? 1 : 0
  export_set_id        = oci_file_storage_mount_target.standard_mount_target[0].export_set_id
  file_system_id       = oci_file_storage_file_system.saturn_nfs_fss[0].id
  path                 = "/saturn-nfs"

  export_options {
    source           = var.vcn_cidr
    access           = "READ_WRITE"
    identity_squash  = "NONE"
  }

  depends_on = [
    oci_file_storage_file_system.saturn_nfs_fss,
    oci_file_storage_mount_target.standard_mount_target
  ]
}
