terraform {
  backend "s3" {
    bucket                      = "saturn-nvidia-oci"
    region                      = "us-ashburn-1"
    key                         = "terraform-bastion/vcn/terraform.tfstate"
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
