/*
    Kubernetes API Network Security Group
*/
resource "oci_core_network_security_group" "k8s_api" {
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s API"
    freeform_tags = {}
}

resource "oci_core_network_security_group_security_rule" "k8s_api_remote_access" {
    for_each = toset(var.k8s_api_allowed_cidrs)

    network_security_group_id = oci_core_network_security_group.k8s_api.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "Kubernetes API remote access from ${each.value}"

    source = each.value
    source_type = "CIDR_BLOCK"

    tcp_options {
        destination_port_range {
            max = 6443
            min = 6443
        }
    }
}

resource "oci_core_network_security_group_security_rule" "k8s_api_worker_access" {
    for_each = { "6443": 6443, "12250": 12250 }

    network_security_group_id = oci_core_network_security_group.k8s_api.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "Kubernetes node to API ${each.key}"

    source = oci_core_network_security_group.nodes.id
    source_type = "NETWORK_SECURITY_GROUP"

    tcp_options {
        destination_port_range {
            max = each.value
            min = each.value
        }
    }
}

resource "oci_core_network_security_group_security_rule" "k8s_api_icmp" {
    network_security_group_id = oci_core_network_security_group.k8s_api.id
    direction = "INGRESS"
    protocol = "1"  # ICMP
    description = "Kubernetes api path discovery"

    source = oci_core_network_security_group.nodes.id
    source_type = "NETWORK_SECURITY_GROUP"

    icmp_options {
      type = 3
      code = 4
    }
}

/*
    Kubernetes Node Network Security Group
*/
resource "oci_core_network_security_group" "nodes" {
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s Nodes"
    freeform_tags = {}
}

resource "oci_core_network_security_group_security_rule" "k8s_node_to_node" {
    network_security_group_id = oci_core_network_security_group.nodes.id
    direction = "INGRESS"
    protocol = "all"
    description = "Kubernetes node to node access"

    source = oci_core_network_security_group.nodes.id
    source_type = "NETWORK_SECURITY_GROUP"
}

resource "oci_core_network_security_group_security_rule" "k8s_api_to_node" {
    network_security_group_id = oci_core_network_security_group.nodes.id
    direction = "INGRESS"
    protocol = "all"
    description = "Kubernetes API to node access"

    source = oci_core_network_security_group.k8s_api.id
    source_type = "NETWORK_SECURITY_GROUP"
}

resource "oci_core_network_security_group_security_rule" "k8s_node_icmp" {
    network_security_group_id = oci_core_network_security_group.nodes.id
    direction = "INGRESS"
    protocol = "1"  # ICMP
    description = "Kubernetes node path discovery"

    # Open source required specifically in oracle spec
    # https://docs.oracle.com/en-us/iaas/Content/ContEng/Concepts/contengnetworkconfig.htm
    source = "0.0.0.0/0"
    source_type = "CIDR_BLOCK"
    icmp_options {
      type = 3
      code = 4
    }
}

/*
    Kubernetes System Node Network Security Group
*/
resource "oci_core_network_security_group" "system" {
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s System Nodes"
    freeform_tags = {}
}

resource "oci_core_network_security_group_security_rule" "ingress_lb_to_node" {
    network_security_group_id = oci_core_network_security_group.system.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "Ingress Load Balancer to node access"

    source = oci_core_network_security_group.ingress_lb.id
    source_type = "NETWORK_SECURITY_GROUP"
}

resource "oci_core_network_security_group_security_rule" "ssh_lb_to_node" {
    network_security_group_id = oci_core_network_security_group.system.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "SSH Load Balancer to node access"

    source = oci_core_network_security_group.ssh_lb.id
    source_type = "NETWORK_SECURITY_GROUP"
}

/*
    Kubernetes Ingress Load Balancer Network Security Group
*/
resource "oci_core_network_security_group" "ingress_lb" {
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s Ingress LB"
    freeform_tags = {}
}

resource "oci_core_network_security_group_security_rule" "ingress_lb_port_80" {
    for_each = toset(var.ingress_lb_allowed_cidrs)

    network_security_group_id = oci_core_network_security_group.ingress_lb.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "Ingress remote access from ${each.value} to port 80"

    source = each.value
    source_type = "CIDR_BLOCK"

    tcp_options {
        destination_port_range {
            max = 80
            min = 80
        }
    }
}

resource "oci_core_network_security_group_security_rule" "ingress_lb_port_443" {
    for_each = toset(var.ingress_lb_allowed_cidrs)

    network_security_group_id = oci_core_network_security_group.ingress_lb.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "Ingress remote access from ${each.value} to port 443"

    source = each.value
    source_type = "CIDR_BLOCK"

    tcp_options {
        destination_port_range {
            max = 443
            min = 443
        }
    }
}

/*
    Kubernetes SSH Load Balancer Network Security Group
*/
resource "oci_core_network_security_group" "ssh_lb" {
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s SSH LB"
    freeform_tags = {}
}

resource "oci_core_network_security_group_security_rule" "ssh_lb_port_22" {
    for_each = toset(var.ssh_lb_allowed_cidrs)

    network_security_group_id = oci_core_network_security_group.ssh_lb.id
    direction = "INGRESS"
    protocol = "6"  # TCP
    description = "SSH remote access from ${each.value} to port 22"

    source = each.value
    source_type = "CIDR_BLOCK"

    tcp_options {
        destination_port_range {
            max = 22
            min = 22
        }
    }
}


resource "oci_core_network_security_group" "bastion_nsg" {
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "bastion_nsg"
}


resource "oci_core_network_security_group_security_rule" "bastion_ssh" {
  network_security_group_id = oci_core_network_security_group.bastion_nsg.id
  direction                 = "INGRESS"
  protocol                 = "6" # TCP

  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
  # source = "0.0.0.0/0"  # Or your specific IP range
  # source = "216.228.127.128/30"
  source = "3.139.188.227/32"
}

resource "oci_core_instance" "bastion" {
  availability_domain = local.availability_domain
  compartment_id = var.compartment_id
  shape = "VM.Standard3.Flex"
  create_vnic_details {
    assign_public_ip = true
    subnet_id = "ocid1.subnet.oc1.iad.aaaaaaaa7ogmptvc2u5jjzyiozxhd6223u7gs2abjanmix3vqd2ydnpx537a"
    nsg_ids = [oci_core_network_security_group.bastion_nsg.id]
  }
  shape_config {
    memory_in_gbs = 16
    ocpus = 2
  }
  source_details {
    source_type = "image"
    source_id = local.cpu_image_id
  }
  metadata = {
    ssh_authorized_keys      = var.ssh_public_key
  }
}

resource "oci_core_network_security_group_security_rule" "bastion_to_nodes" {
  network_security_group_id = oci_core_network_security_group.nodes.id
  direction                 = "INGRESS"
  protocol                 = "all"  # Allows all protocols

  source_type = "NETWORK_SECURITY_GROUP"
  source      = oci_core_network_security_group.bastion_nsg.id
}



# resource "oci_core_instance" "bastion2" {
#   availability_domain = local.availability_domain
#   compartment_id      = var.compartment_id
#   shape              = "BM.GPU.A100-v2.8"
  
#   create_vnic_details {
#     assign_public_ip = true
#     subnet_id        = "ocid1.subnet.oc1.iad.aaaaaaaa7ogmptvc2u5jjzyiozxhd6223u7gs2abjanmix3vqd2ydnpx537a"
#     nsg_ids          = [oci_core_network_security_group.bastion_nsg.id]
#   }

#   source_details {
#     source_type = "image"
#     source_id   = local.gpu_image_id
#   }
  
#   metadata = {
#     ssh_authorized_keys = var.ssh_public_key
#   }
# }


resource "oci_core_volume" "bastion_volume" {
  availability_domain = local.availability_domain
  compartment_id      = var.compartment_id
  display_name        = "bastion-volume"
  size_in_gbs        = 50
}

# Volume attachment
# resource "oci_core_volume_attachment" "bastion_volume_attachment" {
#   attachment_type = "paravirtualized"
#   instance_id     = oci_core_instance.bastion.id
#   volume_id       = oci_core_volume.bastion_volume.id
# }