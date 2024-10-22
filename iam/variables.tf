variable "tenancy_ocid" {
  description = "The OCID of your tenancy"
  type        = string
}

variable "user_ocid" {
  description = "The OCID of the user running this Terraform"
  type        = string
}

variable "fingerprint" {
  description = "The fingerprint for the API key"
  type        = string
}

variable "private_key_path" {
  description = "The path to the private key associated with the API key"
  type        = string
}

variable "region" {
  description = "The OCI region"
  type        = string
}

variable "service_account_public_key_path" {
  description = "Path to the public key file for the service account"
  type        = string
}

variable "service_account_email" {
  description = "Email address for the service account"
  type        = string
}
