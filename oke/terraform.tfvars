tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaa5u2ejeyktfoyrq5guecsx2uvinwhyd6t4qfr47acfxbcjwivcvha"
region = "us-ashburn-1"
compartment_id = "ocid1.compartment.oc1..aaaaaaaao23h56uk5wko6dod2vvtbbt7zwhzs45hhd6cfltl6anmkvhdivqa"
cluster_name = "saturn-cluster-nvidia-oci"
saturn_bucket_name = "saturn-nvidia-oci"
availability_domain = "ZuLf:US-ASHBURN-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

# cpu_image_id = "ocid1.image.oc1.iad.aaaaaaaalenaaht4hjtzeeiamhpllbvt4prf4srltfonidzh27jw4ykmn3qa"

private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaaozqo34jvfwcduvokqmmx6gsaf3tpgvequcvht7ljthzxaqwiapoq",
  "ocid1.subnet.oc1.iad.aaaaaaaa6zgarspt2mbq77fqcku3ll4cpto3cptjmorz5sk354urp3lsyttq",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaa5hnrxjjtjipq4hmgn62cv75ehxv2sffu6kypgwpcj5f5altwh7ja",
  "ocid1.subnet.oc1.iad.aaaaaaaabd5nqc6jthfejrfh4unswd372tz23a27e763nebn6gnbmgsynltq",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaatwha65qavp33z5teomcuw4as7d27qm54j2qm7dhczevppmaj7azq"

k8s_api_public_access = true
k8s_api_allowed_cidrs = ["0.0.0.0/0"]
manage_saturn_iam_resources = false