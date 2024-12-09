data "oci_identity_availability_domains" "ADs" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_vcn" "vcn" {
  vcn_id = var.vcn_id
}

data "oci_identity_compartment" "saturn" {
    id = var.compartment_id
}

# Used to retrieve available worker node images, k8s versions, shapes...
data "oci_containerengine_node_pool_option" "oke" {
  node_pool_option_id = oci_containerengine_cluster.oke_cluster.id
  compartment_id      = var.compartment_id
}

locals {
  worker_subnet_id = var.private_subnet_ids[0]
  control_plane_subnet_id = var.k8s_api_public_access ? var.public_subnet_ids[0] : local.worker_subnet_id
  compartment_name = data.oci_identity_compartment.saturn.name

  availability_domain = var.availability_domain != null ? var.availability_domain : data.oci_identity_availability_domains.ADs.availability_domains[0].name

  k8s_version_num = trimprefix(lower(var.kubernetes_version), "v")

  # OKE managed node pool images
  node_pool_images = try(one(data.oci_containerengine_node_pool_option.oke[*].sources), [])

  # Parse platform/operating system information from node pool image names
  parsed_images = try({
    for k, v in local.node_pool_images : v.image_id => merge(
      try(element(regexall("OKE-(?P<k8s_version>[0-9\\.]+)-(?P<build>[0-9]+)", v.source_name), 0), { k8s_version = "none" }),
      {
        image_id    = v.image_id
        arch        = length(regexall("aarch64", v.source_name)) > 0 ? "aarch64" : "x86_64"
        image_type  = length(regexall("OKE", v.source_name)) > 0 ? "oke" : "platform"
        is_gpu      = length(regexall("GPU", v.source_name)) > 0
        os          = trimspace(replace(element(regexall("^[a-zA-Z-]+", v.source_name), 0), "-", " "))
        os_version  = element(regexall("[0-9\\.]+", v.source_name), 0)
        source_name = v.source_name
      },
    ) if v.source_type == "IMAGE"
  }, {})


  filtered_images = {
    for k, v in local.parsed_images : k => v
    if (
      v.image_type == var.image_search_params.image_type
      && v.os == var.image_search_params.os
      && v.os_version == var.image_search_params.os_version
      && v.arch == var.image_search_params.arch
      && local.k8s_version_num == v.k8s_version
    )
  }

  # Hack to sort list of objects by an attribute
  sorted_builds = reverse(distinct(sort([
    for k, v in local.filtered_images : tonumber(v.build)
  ])))
  sorted_images = flatten([
    for build in local.sorted_builds: [
      for k, v in local.filtered_images: v if v.build == tostring(build)
    ]
  ])

  cpu_image_ids = [for v in local.sorted_images : v.image_id if !v.is_gpu]
  gpu_image_ids = [for v in local.sorted_images : v.image_id if v.is_gpu]

  cpu_image_id = var.cpu_image_id != null ? var.cpu_image_id : local.cpu_image_ids[0]
  gpu_image_id = var.gpu_image_id != null ? var.gpu_image_id : local.gpu_image_ids[0]

  cluster-context = try(format("context-%s", substr(oci_containerengine_cluster.oke_cluster.id, -11, -1)), "")
  kubeconfig_private          = try(yamldecode(replace(lookup(one(data.oci_containerengine_cluster_kube_config.private), "content", ""), local.cluster-context, var.cluster_name)), tomap({}))
  kubeconfig_clusters = try(lookup(local.kubeconfig_private, "clusters", []), [])
  kubeconfig_ca_cert = try(lookup(lookup(local.kubeconfig_clusters[0], "cluster", {}), "certificate-authority-data", ""), "none")
}

data "oci_containerengine_cluster_kube_config" "private" {
  cluster_id = oci_containerengine_cluster.oke_cluster.id
  endpoint   = "PRIVATE_ENDPOINT"
}
