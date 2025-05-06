terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "5.46.0"
    }
  }
  backend "s3" {
    bucket                      = "saturn-nvidia-oci"
    region                      = "us-ashburn-1"
    key                         = "terraform-bastion/fss/terraform.tfstate"
    shared_credentials_files    = ["~/.oci/s3_compat_credentials"]
    profile                     = "default"
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    use_path_style              = true
    skip_s3_checksum            = true
    skip_metadata_api_check     = true
    endpoints = {
      s3 = "https://idz7fcfuaph9.compat.objectstorage.us-ashburn-1.oraclecloud.com"
    }
  }
}

provider "oci" {
  region           = var.region
  auth = "InstancePrincipal"
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# 1. Create an NSG for FSS
resource "oci_core_network_security_group" "fss_nsg" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "fss_nsg"
}

# 2. Create a security rule in the NSG to allow NFS traffic (TCP 2049)
resource "oci_core_network_security_group_security_rule" "fss_nsg_ingress_rule" {
  network_security_group_id = oci_core_network_security_group.fss_nsg.id
  direction                 = "INGRESS"
  protocol                  = "6"    # TCP
  description               = "Allow inbound NFS (TCP 2049) from specified CIDR"

  source      = "ocid1.networksecuritygroup.oc1.iad.aaaaaaaaw626cbql4ddwxk5yxpsgh3vcwiipzgmuk3sk3zlrksog7deqgl6a"
  source_type = "NETWORK_SECURITY_GROUP"

  tcp_options {
    destination_port_range {
      min = 111
      max = 2055
    }
  }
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
  nsg_ids = [
    oci_core_network_security_group.fss_nsg.id
  ]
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


resource "oci_file_storage_mount_target" "standard_mount_target2" {
  count = var.manage_fss ? 1 : 0
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  subnet_id           = length(var.worker_subnet_ids) > 0 ? var.worker_subnet_ids[0] : null
  display_name        = "saturn-nfs-standard-mount-target"
  freeform_tags = {
    app = "saturn"
  }
  nsg_ids = [
    oci_core_network_security_group.fss_nsg.id
  ]
}
