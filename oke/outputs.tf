output "oke_cluster_id" {
  description = "The OCID of the OKE cluster."
  value       = oci_containerengine_cluster.oke_cluster.id
}

output "oke_cluster_endpoint" {
  description = "The endpoint of the OKE cluster."
  value       = oci_containerengine_cluster.oke_cluster.endpoints[0].kubernetes
}

output "oke_cluster_kubeconfig" {
  description = "Kubeconfig for accessing the OKE cluster."
  value       = <<EOT
apiVersion: v1
clusters:
- cluster:
    server: ${oci_containerengine_cluster.oke_cluster.endpoints[0].kubernetes}
    insecure-skip-tls-verify: true
  name: oci-cluster
contexts:
- context:
    cluster: oci-cluster
    user: oci-user
  name: oci-context
current-context: oci-context
kind: Config
preferences: {}
users:
- name: oci-user
  user:
    token: "<YOUR_TOKEN_HERE>"  # You will need to retrieve a token through OCI CLI or API
EOT
}

output "cpu_image_id" {
  description = "VM image ID for CPU nodes"
  value = local.cpu_image_id
}

output "gpu_image_id" {
  description = "VM image ID for GPU nodes"
  value = local.gpu_image_id
}

# output "AD" {
#   description = "availability domain"
#   value       = data.oci_identity_availability_domains.ADs.availability_domains[0].name
# }