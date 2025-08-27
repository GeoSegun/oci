tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaaflkia2f6rcsodpmy2g6tyd2r34nswsmrgau2sd7us3mc23ghlj3a"
region = "us-ashburn-1"
compartment_id = "ocid1.compartment.oc1..aaaaaaaasrzioebowrqcxhj7fpuevyfl5ombchaswcpfuumovuo3k6thipna"
cluster_name = "saturn-cluster-nvidia-oci"
saturn_bucket_name = "saturn-nvidia-oci"
availability_domain = "rWUM:US-ASHBURN-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

cpu_image_id = "ocid1.image.oc1.iad.aaaaaaaaxucgrckf2cxjnnugpt6u5lmhtdya2nrvyaisd7dh3mczf5lunluq"
gpu_image_id = "ocid1.image.oc1.iad.aaaaaaaan6d2heqr4zbkuqfroqvphr2thrhzyielafhj5grvsysufcmsjsnq"
private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaayh4lbtk6vmeww62yr4ov2l2aiz3xayftfhtcmnur3kwzkrwdyzla",
  "ocid1.subnet.oc1.iad.aaaaaaaaln7pepmyeuw27gh2qg66y73luk5tetgleo2pqmhctbqmhco7d7da",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaa7ogmptvc2u5jjzyiozxhd6223u7gs2abjanmix3vqd2ydnpx537a",
  "ocid1.subnet.oc1.iad.aaaaaaaa53vupjp7n6ji5jmuneedu3m2gl3f7etxbxjsssr3y35k7hr5rjaq",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaad5i4peiar7ifc7rw7xhvxww7ctcdka2trv6tq455ssckq2sextpa"

k8s_api_public_access = true
k8s_api_allowed_cidrs = ["0.0.0.0/0"]
manage_saturn_iam_resources = false
pods_cidr = "192.168.0.0/16"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICLtp5d/TChrUBYowtivtRtHzIgqMcXgBBpipzfVahr0 ubuntu@saturn-cloud-bastion"
ssh_lb_allowed_cidrs = ["158.101.111.132/32"]