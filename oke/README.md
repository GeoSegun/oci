# OKE Terraform Setup for OCI

This Terraform configuration will create an Oracle Kubernetes Engine (OKE) cluster in Oracle Cloud Infrastructure (OCI).

## Prerequisites

- OCI account with necessary privileges to manage Kubernetes clusters.
- Already created VCN with private and public subnets
- Terraform installed on your local machine.
- `kubectl` installed on your local machine to manage Kubernetes clusters.
- OCI CLI installed and configured on your local machine.

## Setup Instructions

0. **Receive variables from the owner of the Tenancy**

   The owner of the OCI Tenancy in which you will be creating resources should provide you with the following variables:
   - `tenancy_ocid`
   - `user_ocid`
   - `fingerprint`
   - `region`
   - `compartment_id`

   You should also have the values from the VCN:
   - `public_subnet_ids`: A list of OCIDs for public subnets to be used by the OKE cluster.
   - `private_subnet_ids`: A list of OCIDs for private subnets to be used for node pools.

1. **Configure the required variables:**

   Copy the `terraform.tfvars.dev` as `terraform.tfvars` and update the required variables.
   
   - `tenancy_ocid`: The OCID of your OCI tenancy.
   - `user_ocid`: The OCID of the user running this Terraform script.
   - `fingerprint`: The fingerprint of the API key.
   - `private_key_path`: Path to the private key associated with the API key used when creating the user.
   - `region`: The OCI region where resources will be created.
   - `compartment_id`: The OCID of the compartment where the resources will be created.
   - `public_subnet_ids`: A list of OCIDs for the public subnets to be used for the cluster endpoint.
   - `private_subnet_ids`: A list of OCIDs for the private subnets for the node pool.
   - `availability_domain`: The availability domain for the compute nodes.
   - `node_shape`: The shape of the compute instances for the nodes.
   - `node_pool_size` (Optional. Default: 1): The number of nodes to create in the node pool.
   - `cluster_name` (Optional. Default: "saturn-cluster"): The name to assign to the Kubernetes cluster.
   - `kubernetes_version` (Optional. Default: "v1.20.7"): The version of Kubernetes to use for the cluster.

2. **Run Terraform:**
   
   Initialize Terraform:
   `terraform init`
   
   Apply the configuration:
   `terraform apply`

   You will be prompted to confirm the creation of resources. Type `yes` to proceed.
    
3. **Outputs:**
    
   After successful execution, the following values will be displayed:
   
   - `oke_cluster_id`: Outputs the OCID of the OKE cluster created by the Terraform configuration.
   - `oke_cluster_endpoint`: Outputs the endpoint of the OKE cluster.
   - `oke_cluster_kubeconfig`: Outputs the kubeconfig for accessing the OKE cluster.

4. **Connecting to the Kubernetes Cluster:**

   After the OKE cluster is created, use the kubeconfig provided in the outputs to configure `kubectl` to connect to it:

   - Save the kubeconfig output to a file:
     `echo "<YOUR_KUBECONFIG_OUTPUT>" > kubeconfig`
     Replace `<YOUR_KUBECONFIG_OUTPUT>` with the actual output from `oke_cluster_kubeconfig`.

   - Set the `KUBECONFIG` environment variable to point to the kubeconfig file:
     `export KUBECONFIG=path/to/kubeconfig`

   - Retrieve the authentication token using OCI CLI:
     `oci iam auth-token create --user-id <YOUR_USER_OCID>`
     Replace `<YOUR_USER_OCID>` with your actual user OCID. This command will output a token that you need to use in the kubeconfig file.

   - Edit the kubeconfig file to replace `<YOUR_TOKEN_HERE>` with the retrieved token.

   - Verify your connection to the Kubernetes cluster:
     `kubectl get nodes`

   This command should list the nodes in your cluster if the connection is successful.

## Cleanup

To delete the resources created by this Terraform configuration:
`terraform destroy`

You will be prompted to confirm the destruction of resources. Type `yes` to proceed.
