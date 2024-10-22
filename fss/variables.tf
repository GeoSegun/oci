# General Variables
variable "tenancy_ocid" {
  description = "The OCID of the tenancy"
  type        = string
}

variable "user_ocid" {
  description = "The OCID of the user"
  type        = string
}

variable "fingerprint" {
  description = "The fingerprint for the API key"
  type        = string
}

variable "private_key_path" {
  description = "Path to the private key file for API access"
  type        = string
}

variable "region" {
  description = "OCI region"
  type        = string
}

variable "compartment_id" {
  description = "The OCID of the compartment"
  type        = string
}

variable "vcn_id" {
  description = "The OCID of the Virtual Cloud Network (VCN)"
  type        = string
}

variable "vcn_cidr" {
  description = "CIDR block for the VCN"
  type        = string
}

# Manage FSS and Subnets
variable "manage_fss" {
  description = "Boolean to determine if the File Storage Service should be managed"
  type        = bool
  default     = true
}

variable "worker_subnet_ids" {
  description = "List of subnet OCIDs where FSS mount targets will be deployed"
  type        = list(string)
}

variable "use_high_performance_mount_targets" {
  type    = bool
  default = false
}

# Tags
variable "tags" {
  description = "Tags for the resources"
  type        = map(string)
  default     = {}
}
