locals {
  worker_subnet_id = var.public_subnet_ids[0]
  availability_domain = var.availability_domain != null ? var.availability_domain : data.oci_identity_availability_domains.ADs.availability_domains[0].name
}

data "oci_identity_availability_domains" "ADs" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_vcn" "vcn" {
  vcn_id = var.vcn_id
}

resource "oci_containerengine_cluster" "oke_cluster" {
  name                = var.cluster_name
  compartment_id      = var.compartment_id
  vcn_id              = var.vcn_id
  kubernetes_version  = var.kubernetes_version

  endpoint_config {
    is_public_ip_enabled = var.k8s_api_public_access
    subnet_id            = local.worker_subnet_id
    nsg_ids              = [oci_core_network_security_group.k8s_api.id]
  }

  options {
    add_ons {
      # TODO: Disable -> requires replacement
      is_kubernetes_dashboard_enabled = true
      is_tiller_enabled               = false
    }
    admission_controller_options {
      is_pod_security_policy_enabled = false
    }
  }
}

resource "oci_containerengine_node_pool" "oke_node_pool" {
  name           = "test-node-pool"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = var.node_shape
  ssh_public_key = var.ssh_public_key

  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = local.cpu_image_id
  }

  node_config_details {
    # Specify multiple placement configs for private subnets
    placement_configs {
      availability_domain = local.availability_domain
      subnet_id           = local.worker_subnet_id
    }

    node_pool_pod_network_option_details {
      cni_type = "FLANNEL_OVERLAY"
    }

    # Size is required; specify the number of nodes
    size = 0

    # Network security groups
    nsg_ids = [
      oci_core_network_security_group.nodes.id
    ]
  }

  lifecycle {
    ignore_changes = [ node_config_details[0].placement_configs, node_config_details[0].size ]
  }
}
