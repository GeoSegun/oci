
# IAM Terraform Setup for OCI

This Terraform configuration will use a user with privileges to create a Virtual Cloud Network (VCN) in Oracle Cloud Infrastructure (OCI).

## Prerequisites

- OCI account with necessary privileges to manage VCNs.
- Terraform installed on your local machine.

## Setup Instructions
0.  **Receive variables from the owner of the Tenancy**

    The owner of the OCI Tenancy in which you will be creating resources should provide you with the following variables:
    - `tenancy_ocid`
    - `user_ocid`
    - `fingerprint`
    - `region`
    - `worker_compartment_id`
    - `automation_group_id` (this one is not needed here)

1.  **Configure the required variables:**
    Copy the `terraform.tfvars.dev` as `terraform.tfvars` and update the required variables.
    
    -   `tenancy_ocid`: The OCID of your OCI tenancy.
    -   `user_ocid`: The OCID of the user running this Terraform script.
    -   `fingerprint`: The fingerprint of the API key.
    -   `private_key_path`: Path to the private key associated with the API key used when creating the user.
    -   `region`: The OCI region where resources will be created.
    -   `compartment_id`: The OCID of the compartment where the resources will be created.
    -   `vcn_cidr` (Optional. Default: "10.0.0.0/16"): The CIDR block for the Virtual Cloud Network (VCN). This defines the IP address range for the VCN.
    -   `public_subnet_cidrs` (Optional. Default: ["10.0.1.0/24", "10.0.2.0/24"]): A list of CIDR blocks for the public subnets within the VCN. Public subnets allow access to the internet.
    -   `private_subnet_cidrs` (Optional. Default: ["10.0.3.0/24", "10.0.4.0/24"]): A list of CIDR blocks for the private subnets within the VCN. Private subnets do not have direct internet access.
    -   `cluster_name` (Optional. Default: "my-cluster"): The name to assign to the Kubernetes cluster.
    -   `k8s_api_allowed_cidrs` (Optional. Default: ["0.0.0.0/0"]): A list of CIDR blocks allowed to access the Kubernetes API. Modify this based on the CIDRs needed for access.

2.  **Run Terraform:**
    
    Initialize Terraform:
    `terraform init` 
    
    Apply the configuration:
    `terraform apply` 

	You will be prompted to confirm the creation of resources. Type `yes` to proceed.
    
3.  **Outputs:**
    
    After successful execution, the following values will be displayed:

    - `vcn_id`: Outputs the OCID of the Virtual Cloud Network (VCN) created by the Terraform configuration.
    - `public_subnets`: Outputs the OCIDs of the public subnets created within the VCN. These subnets allow direct internet access.
    - `private_subnets`: Outputs the OCIDs of the private subnets created within the VCN. These subnets do not allow direct internet access.

## Cleanup

To delete the resources created by this Terraform configuration:
`terraform destroy` 

You will be prompted to confirm the destruction of resources. Type `yes` to proceed.