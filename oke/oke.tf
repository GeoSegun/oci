provider "oci" {
  region           = var.region
}

resource "oci_containerengine_cluster" "oke_cluster" {
  name                = var.cluster_name
  compartment_id      = var.compartment_id
  vcn_id              = var.vcn_id
  kubernetes_version  = var.kubernetes_version

  endpoint_config {
    is_public_ip_enabled = true
    subnet_id            = local.worker_subnet_id
  }

  options {
    add_ons {
      is_kubernetes_dashboard_enabled = true
      is_tiller_enabled               = false
    }
    admission_controller_options {
      is_pod_security_policy_enabled = false
    }
  }
}

data "oci_identity_availability_domains" "ADs" {
  compartment_id = var.tenancy_ocid
}

resource "oci_containerengine_node_pool" "oke_node_pool" {
  name           = "${var.cluster_name}-node-pool"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = var.node_shape

  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = "ocid1.image.oc1.iad.aaaaaaaal5ocygrbx2lfvrnugr6yqlskpomeww6d7pqb3zes2pzho3td4gcq"
  }

  node_config_details {
    # Specify multiple placement configs for private subnets
    dynamic "placement_configs" {
      for_each = var.public_subnet_ids
      content {
        availability_domain = data.oci_identity_availability_domains.ADs.availability_domains[0].name
        subnet_id          = placement_configs.value
      }
    }

    # Size is required; specify the number of nodes
    size = var.node_pool_size
  }
}
