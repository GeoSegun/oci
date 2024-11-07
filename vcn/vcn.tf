# VCN with 2 public and 2 private subnets in specified ADs with NAT gateway in OCI

locals {
  vcn_name = "${var.cluster_name}-vcn"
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
  display_name   = "${local.vcn_name}-public"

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

# Security List for private subnets
resource "oci_core_security_list" "private_security_list" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.vcn.id
  display_name   = "${local.vcn_name}-private"

  # Allow all egress traffic
  egress_security_rules {
    protocol = "all"
    destination = "0.0.0.0/0"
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
  ]

  freeform_tags = {
    "custom_cluster_name" = var.cluster_name
    "custom_role"          = "internal-elb"
  }
}
