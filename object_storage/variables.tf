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

variable "saturn_bucket_name" {
  description = "The name of the OCI Object Storage bucket"
  type        = string
}

variable "object_storage_enabled" {
  description = "Flag to enable or disable object storage lifecycle"
  type        = bool
  default     = true
}

variable "object_storage_upload_expiration_days" {
  description = "Number of days after which incomplete uploads should expire"
  type        = number
  default     = 1
}