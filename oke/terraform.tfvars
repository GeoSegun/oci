tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaa5u2ejeyktfoyrq5guecsx2uvinwhyd6t4qfr47acfxbcjwivcvha"
region = "us-ashburn-1"
compartment_id = "ocid1.compartment.oc1..aaaaaaaao23h56uk5wko6dod2vvtbbt7zwhzs45hhd6cfltl6anmkvhdivqa"
cluster_name     = "satur-cluster-nvidia-oci"
# availability_domain = "us-ashburn-1-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

node_shape = "VM.Standard2.1"
# cpu_image_id = "ocid1.image.oc1.iad.aaaaaaaalenaaht4hjtzeeiamhpllbvt4prf4srltfonidzh27jw4ykmn3qa"

private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaaeo4yxstedll3ia5ok47xqroejvlspiy2f7mvb2tp7htcb46kk5ja",
  "ocid1.subnet.oc1.iad.aaaaaaaala4njyfw6k3k37omec4ctmbrh45ynb2hjdogps6qffbrsc5svuza",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaadqiw6rvu5mmmsopyuvsjik5tall4lqicfaugecwufexv4gxpboja",
  "ocid1.subnet.oc1.iad.aaaaaaaa2ld3aclmwkca3mnruw7zjur32alkm7zvsk5tcfhif75tki7larwa",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaatwha65qa2q6tpvucsmnpkeanfffl3es7b26w6gevuuezzita35kq"

k8s_api_public_access = true
k8s_api_allowed_cidrs = ["0.0.0.0/0"]
