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
