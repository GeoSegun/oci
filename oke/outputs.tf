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

output "ingress_lb_nsg_id" {
  description = "Ingress Load Balancer NSG ID"
  value = oci_core_network_security_group.ingress_lb.id
}

output "ssh_lb_nsg_id" {
  description = "SSH Load Balancer NSG ID"
  value = oci_core_network_security_group.ssh_lb.id
}

output "worker_nodes_nsg_id" {
  description = "NSG id of worker nodes"
  value = oci_core_network_security_group.nodes.id
}