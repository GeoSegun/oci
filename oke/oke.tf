provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

resource "oci_containerengine_cluster" "oke_cluster" {
  name                = var.cluster_name
  compartment_id      = var.compartment_id
  vcn_id              = var.vcn_id
  kubernetes_version  = var.kubernetes_version

  endpoint_config {
    # Use the first public subnet from the list for the cluster endpoint
    subnet_id = var.public_subnet_ids[0]
  }
}

# resource "oci_containerengine_node_pool" "oke_node_pool" {
#   name           = "${var.cluster_name}-node-pool"
#   compartment_id = var.compartment_id
#   cluster_id     = oci_containerengine_cluster.oke_cluster.id
#   node_shape     = var.node_shape
#
#   node_config_details {
#     # Specify multiple placement configs for private subnets
#     dynamic "placement_configs" {
#       for_each = var.private_subnet_ids
#       content {
#         availability_domain = var.availability_domain
#         subnet_id          = placement_configs.value
#       }
#     }
#
#     # Size is required; specify the number of nodes
#     size = var.node_pool_size
#   }
# }
