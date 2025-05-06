terraform {
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "5.46.0"
    }
  }
}
resource "oci_containerengine_cluster" "oke_cluster" {
  name                = var.cluster_name
  compartment_id      = var.compartment_id
  vcn_id              = var.vcn_id
  kubernetes_version  = var.kubernetes_version
  type                = "ENHANCED_CLUSTER"
  endpoint_config {
    is_public_ip_enabled = var.k8s_api_public_access
    subnet_id            = local.control_plane_subnet_id
    nsg_ids              = [oci_core_network_security_group.k8s_api.id]
  }

  cluster_pod_network_options {
    cni_type = "FLANNEL_OVERLAY"
  }

  options {
    add_ons {
      is_kubernetes_dashboard_enabled = false
      is_tiller_enabled               = false
    }
    admission_controller_options {
      is_pod_security_policy_enabled = false
    }
    service_lb_subnet_ids  = [local.control_plane_subnet_id]
    kubernetes_network_config {
      pods_cidr = var.pods_cidr
    }
  }
}

resource "oci_containerengine_node_pool" "system_node_pool" {
  name           = "system_node_pool"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = "VM.Standard3.Flex"
  ssh_public_key = var.ssh_public_key
  initial_node_labels {
    key = "node.saturncloud.io/role"
    value = "system"
  }
  node_shape_config {
    memory_in_gbs = 16
    ocpus = 2
  }
  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = local.cpu_image_id
    boot_volume_size_in_gbs = 100
  }

  node_metadata = {
    "user_data" = base64encode(
      templatefile(
        "${path.module}/templates/cloud-init.sh",
        {
          kubelet_extra_args = "",
          pre_userdata = "",
          post_userdata = "",
        }
      )
    )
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
      oci_core_network_security_group.nodes.id,
      oci_core_network_security_group.system.id,
    ]
  }

  lifecycle {
    ignore_changes = [ node_config_details[0].size ]
  }
}


resource "oci_containerengine_node_pool" "large" {
  name           = "large_node_pool"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = "VM.Standard3.Flex"
  ssh_public_key = var.ssh_public_key
  initial_node_labels {
    key = "node.saturncloud.io/role"
    value = "large"
  }
  node_shape_config {
    memory_in_gbs = 16
    ocpus = 2
  }
  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = local.cpu_image_id
    boot_volume_size_in_gbs = 100
  }

  node_metadata = {
    "user_data" = base64encode(
      templatefile(
        "${path.module}/templates/cloud-init.sh",
        {
          kubelet_extra_args = "",
          pre_userdata = "",
          post_userdata = "",
        }
      )
    )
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
    ignore_changes = [ node_config_details[0].size ]
  }
}


resource "oci_containerengine_node_pool" "large2" {
  name           = "large_node_pool2"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = "VM.Standard3.Flex"
  ssh_public_key = var.ssh_public_key
  initial_node_labels {
    key = "node.saturncloud.io/role"
    value = "large"
  }
  node_shape_config {
    memory_in_gbs = 16
    ocpus = 2
  }
  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = local.cpu_image_id
    boot_volume_size_in_gbs = 100
  }

  node_metadata = {
    "user_data" = base64encode(
      templatefile(
        "${path.module}/templates/cloud-init.sh",
        {
          kubelet_extra_args = "",
          pre_userdata = "",
          post_userdata = "",
        }
      )
    )
  }

  node_config_details {
    # Specify multiple placement configs for private subnets
    placement_configs {
      availability_domain = "rWUM:US-ASHBURN-AD-3"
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
    ignore_changes = [ node_config_details[0].size ]
  }
}


resource "oci_containerengine_node_pool" "gpu" {
  name           = "bmgpua100_node_pool"
  compartment_id = var.compartment_id
  cluster_id     = oci_containerengine_cluster.oke_cluster.id
  node_shape     = "BM.GPU.A100-v2.8"
  ssh_public_key = var.ssh_public_key
  initial_node_labels {
    key = "node.saturncloud.io/role"
    value = "bmgpua100"
  }
  node_shape_config {
    memory_in_gbs = 2048
    ocpus = 128
  }
  initial_node_labels {
    key   = "nvidia.com/gpu"
    value = "present"
  }
  kubernetes_version  = var.kubernetes_version
  node_source_details {
    source_type = "IMAGE"
    image_id    = local.gpu_image_id
  }
  node_metadata = {
    "user_data" = base64encode(
      templatefile(
        "${path.module}/templates/cloud-init.sh",
        {
          kubelet_extra_args = "",
          pre_userdata = "",
          post_userdata = "",
        }
      )
    )
  }

  node_config_details {
    # Specify multiple placement configs for private subnets
    placement_configs {
      availability_domain = local.availability_domain
      subnet_id           = local.worker_subnet_id
      capacity_reservation_id = null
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
    ignore_changes = [ node_config_details[0].size ]
  }
}

resource "oci_core_instance_configuration" "gpu" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100"
  instance_details {
    instance_type = "compute"
    launch_details {
      availability_domain     = local.availability_domain
      compartment_id          = var.compartment_id
      capacity_reservation_id = "ocid1.capacityreservation.oc1.iad.anuwcljsd5i4peichdxomw3i3g7kmmoj5c336docziz3nich5irf5a44mjmq"
      create_vnic_details {
        assign_public_ip = false
        subnet_id        = local.worker_subnet_id
        nsg_ids = [oci_core_network_security_group.nodes.id]
      }
      metadata = {
        apiserver_host = split(":", oci_containerengine_cluster.oke_cluster.endpoints[0].private_endpoint)[0]
        cluster_ca_cert = local.kubeconfig_ca_cert
        oke-k8sversion = oci_containerengine_cluster.oke_cluster.kubernetes_version
        oke-kubeproxy-proxy-mode = "iptables"
        oke-tenancy-id           = var.tenancy_ocid
	ssh_authorized_keys      = var.ssh_public_key
	oke-initial-node-labels  = "node.saturncloud.io/role=bmgpua100"
        user_data = base64encode(
          templatefile(
            "${path.module}/templates/cloud-init-hpc.sh",
            {
              kubelet_extra_args = "",
              pre_userdata = "",
              post_userdata = "",
            }
          )
        )
      }
      shape = "BM.GPU.A100-v2.8"
      source_details {
        source_type = "image"
        image_id = local.gpu_image_id
	boot_volume_size_in_gbs = "300"
      }
    }
  }
  lifecycle {
    # TODO Instance Configuration replacement without delete when supported:
    # https://github.com/hashicorp/terraform/issues/15485
    create_before_destroy = true
    ignore_changes = [
      defined_tags, freeform_tags, display_name,
      instance_details[0].launch_details[0].defined_tags,
      instance_details[0].launch_details[0].freeform_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].defined_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].freeform_tags,
      instance_details[0].secondary_vnics,
    ]
  }  
}

resource "oci_core_cluster_network" "gpu" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100"
  instance_pools {
    instance_configuration_id = oci_core_instance_configuration.gpu.id
    size                      = 33
  }
  placement_configuration {
    availability_domain = local.availability_domain
    primary_subnet_id = local.worker_subnet_id
  }
  lifecycle {
    create_before_destroy=true
    ignore_changes=[
      instance_pools[0].size
    ]
  }
}

resource "oci_core_instance_configuration" "gpu2" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-1"
  instance_details {
    instance_type = "compute"
    launch_details {
      availability_domain     = "rWUM:US-ASHBURN-AD-3"
      compartment_id          = var.compartment_id
      capacity_reservation_id = "ocid1.capacityreservation.oc1.iad.anuwcljtd5i4peicn6z5om2wyjbdrwpivrdjbjlayibok54zcjwxeya6di6q"
      create_vnic_details {
        assign_public_ip = false
        subnet_id        = local.worker_subnet_id
        nsg_ids = [oci_core_network_security_group.nodes.id]
      }
      metadata = {
        apiserver_host = split(":", oci_containerengine_cluster.oke_cluster.endpoints[0].private_endpoint)[0]
        cluster_ca_cert = local.kubeconfig_ca_cert
        oke-k8sversion = oci_containerengine_cluster.oke_cluster.kubernetes_version
        oke-kubeproxy-proxy-mode = "iptables"
        oke-tenancy-id           = var.tenancy_ocid
	ssh_authorized_keys      = var.ssh_public_key
	oke-initial-node-labels  = "node.saturncloud.io/role=bmgpua100"
        user_data = base64encode(
          templatefile(
            "${path.module}/templates/cloud-init-hpc.sh",
            {
              kubelet_extra_args = "",
              pre_userdata = "",
              post_userdata = "",
            }
          )
        )
      }
      shape = "BM.GPU.A100-v2.8"
      source_details {
        source_type = "image"
        image_id = local.gpu_image_id
	boot_volume_size_in_gbs = "300"
      }
    }
  }
  lifecycle {
    # TODO Instance Configuration replacement without delete when supported:
    # https://github.com/hashicorp/terraform/issues/15485
    create_before_destroy = true
    ignore_changes = [
      defined_tags, freeform_tags, display_name,
      instance_details[0].launch_details[0].defined_tags,
      instance_details[0].launch_details[0].freeform_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].defined_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].freeform_tags,
      instance_details[0].secondary_vnics,
    ]
  }  
}

resource "oci_core_cluster_network" "gpu2" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-1"
  instance_pools {
    instance_configuration_id = oci_core_instance_configuration.gpu2.id
    size                      = 16
  }
  placement_configuration {
    availability_domain = "rWUM:US-ASHBURN-AD-3"
    primary_subnet_id = local.worker_subnet_id
  }
  lifecycle {
    create_before_destroy=true
    ignore_changes=[
      instance_pools[0].size
    ]
  }
}

resource "oci_core_instance_configuration" "gpu3" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-3"
  instance_details {
    instance_type = "compute"
    launch_details {
      availability_domain     = "rWUM:US-ASHBURN-AD-3"
      compartment_id          = var.compartment_id
      capacity_reservation_id = "ocid1.capacityreservation.oc1.iad.anuwcljtd5i4peicqwcqiqqi32tpo4v2ih2hzvghqgtmwcbnxcc4soummpla"
      create_vnic_details {
        assign_public_ip = false
        subnet_id        = local.worker_subnet_id
        nsg_ids = [oci_core_network_security_group.nodes.id]
      }
      metadata = {
        apiserver_host = split(":", oci_containerengine_cluster.oke_cluster.endpoints[0].private_endpoint)[0]
        cluster_ca_cert = local.kubeconfig_ca_cert
        oke-k8sversion = oci_containerengine_cluster.oke_cluster.kubernetes_version
        oke-kubeproxy-proxy-mode = "iptables"
        oke-tenancy-id           = var.tenancy_ocid
	ssh_authorized_keys      = var.ssh_public_key
	oke-initial-node-labels  = "node.saturncloud.io/role=bmgpua100"
        user_data = base64encode(
          templatefile(
            "${path.module}/templates/cloud-init-hpc.sh",
            {
              kubelet_extra_args = "",
              pre_userdata = "",
              post_userdata = "",
            }
          )
        )
      }
      shape = "BM.GPU.A100-v2.8"
      source_details {
        source_type = "image"
        image_id = local.gpu_image_id
	boot_volume_size_in_gbs = "300"
      }
    }
  }
  lifecycle {
    # TODO Instance Configuration replacement without delete when supported:
    # https://github.com/hashicorp/terraform/issues/15485
    create_before_destroy = true
    ignore_changes = [
      defined_tags, freeform_tags, display_name,
      instance_details[0].launch_details[0].defined_tags,
      instance_details[0].launch_details[0].freeform_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].defined_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].freeform_tags,
      instance_details[0].secondary_vnics,
    ]
  }  
}

resource "oci_core_cluster_network" "gpu3" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-3"
  instance_pools {
    instance_configuration_id = oci_core_instance_configuration.gpu3.id
    size                      = 12
  }
  placement_configuration {
    availability_domain = "rWUM:US-ASHBURN-AD-3"
    primary_subnet_id = local.worker_subnet_id
  }
  lifecycle {
    create_before_destroy=true
    ignore_changes=[
      instance_pools[0].size
    ]
  }
}



resource "oci_core_instance_configuration" "gpu4" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-4"
  instance_details {
    instance_type = "compute"
    launch_details {
      availability_domain     = "rWUM:US-ASHBURN-AD-3"
      compartment_id          = var.compartment_id
      capacity_reservation_id = "ocid1.capacityreservation.oc1.iad.anuwcljtd5i4peicrc4izsbsjebch7jk5pitr45py5rx2qpqzljosd4tvpkq"
      create_vnic_details {
        assign_public_ip = false
        subnet_id        = local.worker_subnet_id
        nsg_ids = [oci_core_network_security_group.nodes.id]
      }
      metadata = {
        apiserver_host = split(":", oci_containerengine_cluster.oke_cluster.endpoints[0].private_endpoint)[0]
        cluster_ca_cert = local.kubeconfig_ca_cert
        oke-k8sversion = oci_containerengine_cluster.oke_cluster.kubernetes_version
        oke-kubeproxy-proxy-mode = "iptables"
        oke-tenancy-id           = var.tenancy_ocid
	ssh_authorized_keys      = var.ssh_public_key
	oke-initial-node-labels  = "node.saturncloud.io/role=bmgpua100"
        user_data = base64encode(
          templatefile(
            "${path.module}/templates/cloud-init-hpc2.sh",
            {
              kubelet_extra_args = "",
              pre_userdata = "",
              post_userdata = "",
            }
          )
        )
      }
      shape = "BM.GPU.A100-v2.8"
      source_details {
        source_type = "image"
        image_id = local.gpu_image_id
	boot_volume_size_in_gbs = "300"
      }
    }
  }
  lifecycle {
    # TODO Instance Configuration replacement without delete when supported:
    # https://github.com/hashicorp/terraform/issues/15485
    create_before_destroy = true
    ignore_changes = [
      defined_tags, freeform_tags, display_name,
      instance_details[0].launch_details[0].defined_tags,
      instance_details[0].launch_details[0].freeform_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].defined_tags,
      instance_details[0].launch_details[0].create_vnic_details[0].freeform_tags,
      instance_details[0].secondary_vnics,
    ]
  }  
}

resource "oci_core_cluster_network" "gpu4" {
  compartment_id = var.compartment_id
  display_name   = "bm-gpu-a100-4"
  instance_pools {
    instance_configuration_id = oci_core_instance_configuration.gpu4.id
    size                      = 15
  }
  placement_configuration {
    availability_domain = "rWUM:US-ASHBURN-AD-3"
    primary_subnet_id = local.worker_subnet_id
  }
  lifecycle {
    create_before_destroy=true
    ignore_changes=[
      instance_pools[0].size
    ]
  }
}
