
# IAM Terraform Setup for OCI

This Terraform configuration will use a user with privileges to create an Object Storage Bucket in Oracle Cloud Infrastructure (OCI).

## Prerequisites

- OCI account with necessary privileges to manage Object Storage.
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
    -   `saturn_bucket_name` : The name that will be applied to the Bucket.
    -   `object_storage_enabled` (optional): Boolean value. Default is `true`.
    -   `object_storage_upload_expiration_days` (optional): Integer value. Default is `1`.

2.  **Run Terraform:**
    
    Initialize Terraform:
    `terraform init` 
    
    Apply the configuration:
    `terraform apply` 

	You will be prompted to confirm the creation of resources. Type `yes` to proceed.
    
3.  **Outputs:**
    
    After successful execution, the following values will be displayed:
    -   `object_storage_namespace`: The namespace associated with your bucket (and your Tenancy).
    -   `bucket_name`: The name of the newly generated bucket.
    -   `bucket_ocid`: The Oracle ID of the newly generated bucket.
    -   `bucket_compartment_id`: The Oracle Compartment where the bucket has been generated in.
    

## Cleanup

To delete the resources created by this Terraform configuration:
`terraform destroy` 

You will be prompted to confirm the destruction of resources. Type `yes` to proceed.