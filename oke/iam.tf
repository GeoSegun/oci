locals {
    atlas_svc_account = "request.principal.type='workload', request.principal.namespace ='saturn', request.principal.service_account = 'saturnadmin', request.principal.cluster_id = '${oci_containerengine_cluster.oke_cluster.id}'"
}

resource "oci_identity_policy" "atlas" {
    count = var.manage_saturn_iam_resources ? 1 : 0

    compartment_id = var.compartment_id
    description = "Atlas service account permissions for ${var.cluster_name}"
    name = "${var.cluster_name}-atlas"
    statements = [
        # Object storage
        "Allow any-user to read buckets in compartment ${local.compartment_name} where ALL {target.bucket.name = '${var.saturn_bucket_name}', ${local.atlas_svc_account}}",
        "Allow any-user to manage objects in compartment ${local.compartment_name} where ALL {target.bucket.name = '${var.saturn_bucket_name}', ${local.atlas_svc_account}}",
        # Instances
        "Allow any-user to use instances in compartment ${local.compartment_name} where ALL {${local.atlas_svc_account}}",
        # Node-pools
        "Allow any-user to manage cluster-node-pools in compartment ${local.compartment_name} where ALL {target.cluster.id = '${oci_containerengine_cluster.oke_cluster.id}', ${local.atlas_svc_account}}",
        # Volumes
        "Allow any-user to manage volumes in compartment ${local.compartment_name} where ALL {${local.atlas_svc_account}}",
        "Allow any-user to manage volume-backups in compartment ${local.compartment_name} where ALL {${local.atlas_svc_account}}",
        # Container Registry
        "Allow any-user to manage repos in compartment ${local.compartment_name} where ALL {target.repo.name = '${var.saturn_repo_name}', ${local.atlas_svc_account}}",
    ]
}
