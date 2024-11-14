tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaa5u2ejeyktfoyrq5guecsx2uvinwhyd6t4qfr47acfxbcjwivcvha"
region = "us-ashburn-1"
compartment_id = "ocid1.compartment.oc1..aaaaaaaao23h56uk5wko6dod2vvtbbt7zwhzs45hhd6cfltl6anmkvhdivqa"
cluster_name = "saturn-cluster-nvidia-oci"
saturn_bucket_name = "saturn-nvidia-oci"
availability_domain = "ZuLf:US-ASHBURN-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

# cpu_image_id = "ocid1.image.oc1.iad.aaaaaaaalenaaht4hjtzeeiamhpllbvt4prf4srltfonidzh27jw4ykmn3qa"

private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaadxmf6xmf4wuoscxkmzch6g6sigqe6li7n3p4bt6y7ded546dgtoa",
  "ocid1.subnet.oc1.iad.aaaaaaaasc7brkw5mle3yxlcorvs2rwfyu2mhaa33mgjfi5gek3tc4fgqo3q",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaakubajgxbcndthumzavv6o5yklf5yz52zczehzcvdybwyrq47c24q",
  "ocid1.subnet.oc1.iad.aaaaaaaamuent6sh5qe4qh3aziemottxjtkcu26injnou3o5qe6l26rlepeq",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaatwha65qazyedckih52ndm7hdidbz56rvo4n3x5lfkn4ai3xxpixq"

k8s_api_public_access = true
k8s_api_allowed_cidrs = ["0.0.0.0/0"]
manage_saturn_iam_resources = true
pods_cidr = "192.168.0.0/16"