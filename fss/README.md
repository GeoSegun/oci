# IAM Terraform Setup for OCI

This Terraform configuration will use a user with privileges to create a File Storage Service (FSS) in Oracle Cloud Infrastructure (OCI).

## Prerequisites

- OCI account with necessary privileges to manage FSS.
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

    You should also have some values from the creation of the **VCN**:
    - `vcn_id`
    - `vcn_cidr`
    - `worker_subnet_ids`

1.  **Configure the required variables:**
    Copy the `terraform.tfvars.dev` as `terraform.tfvars` and update the required variables.
    
    -   `tenancy_ocid`: The OCID of your OCI tenancy.
    -   `user_ocid`: The OCID of the user running this Terraform script.
    -   `fingerprint`: The fingerprint of the API key.
    -   `private_key_path`: Path to the private key associated with the API key used when creating the user.
    -   `region`: The OCI region where resources will be created.
    -   `compartment_id`: The OCID of the compartment where the resources will be created.
    -   `vcn_id`: The OCID of your Virtual Cloud Network.
    -   `vcn_cidr`: The CIDR block for the VCN.
    -   `worker_subnet_ids`: The OCIDs of the subnets for worker nodes. (list)

2.  **Run Terraform:**
    
    Initialize Terraform:
    `terraform init` 
    
    Apply the configuration:
    `terraform apply` 

	You will be prompted to confirm the creation of resources. Type `yes` to proceed.
    
3.  **Outputs:**
    
    After successful execution, the following values will be displayed:

    - `saturn_nfs_fss_id`: The OCID of the created File Storage Service.
    - `saturn_nfs_fss_security_list_id`: The OCID of the created security list.

## Cleanup

To delete the resources created by this Terraform configuration:
`terraform destroy` 

You will be prompted to confirm the destruction of resources. Type `yes` to proceed.