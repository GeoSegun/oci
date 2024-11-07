resource "oci_core_network_security_group" "k8s_api" {
    #Required
    compartment_id = var.compartment_id
    vcn_id = var.vcn_id

    display_name = "${var.cluster_name} K8s API"
    freeform_tags = {}
}

# resource "oci_core_network_security_group_security_rule" "k8s_api_remote_access" {
#     for_each = toset(var.k8s_api_allowed_cidrs)

#     network_security_group_id = oci_core_network_security_group.k8s_api.id
#     direction = "INGRESS"
#     protocol = "6"  # TCP
#     description = "Kubernetes API remote access from ${each.value}"

#     source = each.value
#     source_type = "CIDR"

#     tcp_options {
#         destination_port_range {
#             max = 6443
#             min = 6443
#         }
#     }
# }

# resource "oci_core_network_security_group_security_rule" "k8s_api_worker_access" {
#     for_each = { "6443": 6443, "12250": 12250 }

#     network_security_group_id = oci_core_network_security_group.k8s_api.id
#     direction = "INGRESS"
#     protocol = "6"  # TCP
#     description = "Kubernetes node to API ${each.key}"

#     source = data.oci_core_vcn.vcn.cidr_block
#     source_type = "CIDR"

#     tcp_options {
#         destination_port_range {
#             max = each.value
#             min = each.value
#         }
#     }
# }

# resource "oci_core_network_security_group_security_rule" "k8s_api_worker_icmp" {
#     network_security_group_id = oci_core_network_security_group.k8s_api.id
#     direction = "INGRESS"
#     protocol = "1"  # ICMP
#     description = "Kubernetes node path discovery"

#     source = data.oci_core_vcn.vcn.cidr_block
#     source_type = "CIDR"
#     icmp_options {
#       type = 3
#       code = 4
#     }
# }
