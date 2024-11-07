variable "tenancy_ocid" {
  description = "The OCID of the tenancy."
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

variable "node_shape" {
  description = "The shape of the nodes in the node pool."
}

variable "availability_domain" {
  description = "The availability domain where the nodes will be created."
  nullable    = true
  default     = null
}

variable "node_pool_size" {
  description = "The number of nodes in the node pool."
  default     = 1  # Optional default value
}

variable "public_subnet_ids" {
  description = "A list of OCIDs for the public subnets."
  type        = list(string)
}

variable "private_subnet_ids" {
  description = "A list of OCIDs for the private subnets."
  type        = list(string)
}

variable "k8s_api_public_access" {
  description = "Allow public access to the kubernetes API"
  type        = bool
  default     = true
}

variable "k8s_api_allowed_cidrs" {
  description = "A list of CIDRs allowed to access the Kubernetes API"
  type        = list(string)
  default     = []
}

variable "ssh_public_key" {
  description = "SSH public key for node pools"
  type        = string
  nullable    = true
  default     = null
}
