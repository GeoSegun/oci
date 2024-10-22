variable "tenancy_ocid" {
  description = "The OCID of the tenancy."
}

variable "user_ocid" {
  description = "The OCID of the user."
}

variable "fingerprint" {
  description = "The fingerprint for the user."
}

variable "private_key_path" {
  description = "The path to the private key for authentication."
}

variable "region" {
  description = "The region for the resources."
}

variable "cluster_name" {
  description = "The name of the OKE cluster."
  default = "saturn-cluster"
}

variable "compartment_id" {
  description = "The OCID of the compartment where the OKE cluster will be created."
}

variable "vcn_id" {
  description = "The OCID of the VCN where the OKE cluster will be created."
}

variable "kubernetes_version" {
  description = "The Kubernetes version for the OKE cluster."
  default = "v1.20.7"
}
#
# variable "node_shape" {
#   description = "The shape of the nodes in the node pool."
# }
#
variable "availability_domain" {
  description = "The availability domain where the nodes will be created."
}

# variable "node_pool_size" {
#   description = "The number of nodes in the node pool."
#   default     = 1  # Optional default value
# }

variable "public_subnet_ids" {
  description = "A list of OCIDs for the public subnets."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "A list of OCIDs for the private subnets."
  type        = list(string)
}
