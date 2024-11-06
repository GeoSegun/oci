# VCN with 2 public and 2 private subnets in specified ADs with NAT gateway in OCI

locals {
  vcn_name = "${var.cluster_name}-vcn"
}

provider "oci" {
  region           = var.region
}

resource "oci_core_vcn" "vcn" {
  cidr_block     = var.vcn_cidr
  display_name   = local.vcn_name
  compartment_id = var.compartment_id

  dns_label      = "corevcn"
  freeform_tags = {
    Name = local.vcn_name
    "kubernetes_cluster_${var.cluster_name}" = "shared"
  }
}

# Internet Gateway for public subnets
resource "oci_core_internet_gateway" "internet_gateway" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-igw"
  enabled        = true
}

# NAT Gateway for private subnets
resource "oci_core_nat_gateway" "nat_gateway" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-natgw"
}

# Route Table for public subnets
resource "oci_core_route_table" "public_route_table" {
  vcn_id         = oci_core_vcn.vcn.id
  compartment_id = var.compartment_id
  display_name   = "${local.vcn_name}-public-rt"

  route_rules {
    destination = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.internet_gateway.id
  }
}

# Route Table for private subnets
resource "oci_core_route_table" "private_route_table" {
  vcn_id         = oci_core_vcn.vcn.id
  compartment_id = var.compartment_id
  display_name   = "${local.vcn_name}-private-rt"

  route_rules {
    destination = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_nat_gateway.nat_gateway.id
  }
}

# Security List for public subnets
resource "oci_core_security_list" "public_security_list" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-public-sg"

  # Allow all egress traffic
  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
  }

  # Allow ingress HTTP/HTTPS and SSH
  ingress_security_rules {
    protocol = "6"  # TCP
    source = "0.0.0.0/0"
    tcp_options {
      max = 80
      min = 80
    }
  }

  ingress_security_rules {
    protocol = "6"  # TCP
    source = "0.0.0.0/0"
    tcp_options {
      max = 443
      min = 443
    }
  }

  ingress_security_rules {
    protocol = "6"  # TCP
    source = "0.0.0.0/0"
    tcp_options {
      max = 22
      min = 22
    }
  }
}

# Security List for private subnets (deny all by default)
resource "oci_core_security_list" "private_security_list" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-private-sg"

  # Allow all egress traffic
  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
  }

  # No ingress rules by default, i.e., deny all inbound traffic
}

# Security List for System Nodes (similar to AWS system node security group)
resource "oci_core_security_list" "system_nodes" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-system-nodes"

  # Allow all egress traffic
  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
  }

  # Ingress rule for HTTPS (port 443) to allow traffic from specified CIDRs
  dynamic "ingress_security_rules" {
    for_each = var.k8s_api_allowed_cidrs
    content {
      protocol = "6"  # TCP
      source = ingress_security_rules.value
      tcp_options {
        min = 443
        max = 443
      }
    }
  }

  freeform_tags = {
    "custom_cluster_name" = var.cluster_name
    "custom_role"          = "system-nodes"
  }
}

# Security List for Kubernetes API
resource "oci_core_security_list" "k8s_api" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-k8s-api"

  # Allow all egress traffic
  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
  }

  ingress_security_rules {
    description = "Public Kubernetes API endpoint"
    protocol = "6"  # TCP
    source = "0.0.0.0/0"  # Replace with actual CIDRs for API access
    source_type = "CIDR_BLOCK"
    tcp_options {
      min = 6443
      max = 6443
    }
  }

  ingress_security_rules {
    description = "Kubernetes worker to Kubernetes API 6443"
    protocol = "6"  # TCP
    source = var.vcn_cidr
    source_type = "CIDR_BLOCK"
    tcp_options {
      min = 6443
      max = 6443
    }
  }

  ingress_security_rules {
    description = "Kubernetes worker to Kubernetes API 12250"
    protocol = "6"  # TCP
    source = var.vcn_cidr
    source_type = "CIDR_BLOCK"
    tcp_options {
      min = 12250
      max = 12250
    }
  }

  ingress_security_rules {
    description = "Path Discovery"
    protocol = "1"  # ICMP
    source = var.vcn_cidr
    source_type = "CIDR_BLOCK"
  }

  freeform_tags = {
    "custom_cluster_name" = var.cluster_name
    "custom_role"          = "k8s-api"
  }
}

data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

# Public Subnets
resource "oci_core_subnet" "public_subnets" {
  count = length(var.public_subnet_cidrs)

  compartment_id       = var.compartment_id
  vcn_id               = oci_core_vcn.vcn.id
  cidr_block           = element(var.public_subnet_cidrs, count.index)
  display_name         = "${local.vcn_name}-public-subnet-${count.index + 1}"
  route_table_id       = oci_core_route_table.public_route_table.id
  security_list_ids    = [
    oci_core_security_list.public_security_list.id,
    oci_core_security_list.system_nodes.id,  # Add system nodes security list to the public subnet
    oci_core_security_list.k8s_api.id        # Add Kubernetes API security list to the public subnet
  ]

  freeform_tags = {
    "custom_cluster_name" = var.cluster_name
    "custom_role"          = "elb"
  }
}

# Private Subnets
resource "oci_core_subnet" "private_subnets" {
  count = length(var.private_subnet_cidrs)

  compartment_id       = var.compartment_id
  vcn_id               = oci_core_vcn.vcn.id
  cidr_block           = element(var.private_subnet_cidrs, count.index)
  display_name         = "${local.vcn_name}-private-subnet-${count.index + 1}"
  route_table_id       = oci_core_route_table.private_route_table.id
  security_list_ids    = [
    oci_core_security_list.private_security_list.id,
    oci_core_security_list.system_nodes.id  # Add system nodes security list to the private subnet
  ]

  freeform_tags = {
    "custom_cluster_name" = var.cluster_name
    "custom_role"          = "internal-elb"
  }
}
