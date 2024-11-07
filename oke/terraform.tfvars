tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaa5u2ejeyktfoyrq5guecsx2uvinwhyd6t4qfr47acfxbcjwivcvha"
region = "us-ashburn-1"
compartment_id = "ocid1.compartment.oc1..aaaaaaaao23h56uk5wko6dod2vvtbbt7zwhzs45hhd6cfltl6anmkvhdivqa"
cluster_name = "saturn-cluster-nvidia-oci"
saturn_bucket_name = "saturn-nvidia-oci"
# availability_domain = "us-ashburn-1-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

node_shape = "VM.Standard2.1"
# cpu_image_id = "ocid1.image.oc1.iad.aaaaaaaalenaaht4hjtzeeiamhpllbvt4prf4srltfonidzh27jw4ykmn3qa"

private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaamr3xkxigmu2r3m266zc4i4vqdboibt3pl5qjddm7qjxs2qsvx7tq",
  "ocid1.subnet.oc1.iad.aaaaaaaad4ahlkf5v6a4uyn2qpoumhacx7yklw7v4dapzhdclzjhcrgwft4a",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaa34gqhskv3cwndc2otn6sqaiexl4odlc7roihmggvslvfuq4kv4ma",
  "ocid1.subnet.oc1.iad.aaaaaaaa6t75puja2c44mogqlfytzlew52nujqttldekdrwnofhtxdesfnxq",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaatwha65qa5yhtoklhqvjszei4bjg562sadib47y6d3sx3wu2wudfq"

k8s_api_public_access = true
k8s_api_allowed_cidrs = ["0.0.0.0/0"]
