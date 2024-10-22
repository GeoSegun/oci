
# IAM Terraform Setup for OCI

This Terraform configuration will create a group, user and policies in Oracle Cloud Infrastructure (OCI) to allow management of resources within a Tenancy.

## Prerequisites

- OCI account with necessary privileges to create IAM resources.
- Terraform installed on your local machine.

## Setup Instructions
0.  **Receive a public key from the future holder of the service account**

    The future holder of the service account should provice you with a public key:
    ```
    openssl genpkey -algorithm RSA -out private_service_account_key.pem -aes256
    openssl rsa -pubout -in private_service_account_key.pem -out public_service_account_key.pub
    ```

1.  **Configure the required variables:**
    Copy the `terraform.tfvars.dev` as `terraform.tfvars` and update the required variables.
    
    -   `tenancy_ocid`: The OCID of your OCI tenancy.
    -   `user_ocid`: The OCID of the user running this Terraform script.
    -   `fingerprint`: The fingerprint of the API key.
    -   `private_key_path`: Path to the private key associated with the API key.
    -   `region`: The OCI region where resources will be created.
    -   `service_account_public_key_path` : Path to the public key that will be associated with the new service account
    -   `service_account_email`: Email that will be associated to the new service account

2.  **Run Terraform:**
    
    Initialize Terraform:
    `terraform init` 
    
    Apply the configuration:
    `terraform apply` 

	You will be prompted to confirm the creation of resources. Type `yes` to proceed.
    
3.  **Outputs:**
    
    After successful execution, the following values will be displayed:
    -   `tenancy_ocid`: The OCID of your OCI tenancy.
    -   `user_ocid`: The OCID of the newly created user (service account).
    -   `fingerprint`: The fingerprint of the API key.
    -   `region`: The OCI region where resources were created.
    -   `worker_compartment_id`: The OCID of the created compartment.
    -   `automation_group_id`: The Oracle ID of the group where the User has been created in.
    

## Cleanup

To delete the resources created by this Terraform configuration:
`terraform destroy` 

You will be prompted to confirm the destruction of resources. Type `yes` to proceed.