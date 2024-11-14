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

variable "saturn_bucket_name" {
  description = "Object Storage bucket name"
  type        = string
}

variable "saturn_repo_name" {
  description = "Container Registry repo name"
  type        = string
  default     = "saturn"
}

variable "kubernetes_version" {
  description = "The Kubernetes version for the OKE cluster."
  default = "v1.29.1"
}

variable "availability_domain" {
  description = "The availability domain where the nodes will be created."
  nullable    = true
  default     = null
}

variable cpu_image_id {
  description = "The VM image to use for standard nodes"
  nullable    = true
  default     = null
}

variable gpu_image_id {
  description = "The VM image to use for GPU nodes"
  nullable    = true
  default     = null
}

variable image_search_params {
  description = "Parameters to use when searching for a VM image ID if not provided explicitly"
  type = object({
    os = string
    os_version = string
    arch = string
    image_type = string
  })
  default = {
    os         = "Oracle Linux"
    os_version = "8.10"
    arch       = "x86_64"
    image_type = "oke"
  }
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

variable "ingress_lb_allowed_cidrs" {
  description = "A list of CIDRs allowed to access the ingress load balancer"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_lb_allowed_cidrs" {
  description = "A list of CIDRs allowed to access the SSH load balancer"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_public_key" {
  description = "SSH public key for node pools"
  type        = string
  nullable    = true
  default     = null
}

variable "manage_saturn_iam_resources" {
  description = "Manage IAM policy for Atlas workload identity permissions"
  type        = bool
  default     = true
}

variable "pods_cidr" {
  description = "CIDR block for pod ip address. Must match calico configuration"
  type        = string
  default     = "192.168.0.0/16"
}
