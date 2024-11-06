tenancy_ocid = "ocid1.tenancy.oc1..aaaaaaaarcvsjl2ucwfgy2bx44kbnklqomhxdbagqr473szkfitfsenwqrsq"
region = "us-ashburn-1"
compartment_id          = "ocid1.compartment.oc1..aaaaaaaas7y57ij7opzgj3eiv7oqcyin4nqw66soub2jdj4iwc3wxtsaju6a"
cluster_name     = "satur-cluster-nvidia-oci"
availability_domain = "us-ashburn-1-AD-1"

kubernetes_version   = "v1.29.1"  # or whichever version you prefer

private_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaaqb2sz64hwmkh3oh2bcmlcdwovn6otyvgoeggxlwxjln34rhtdbwa",
  "ocid1.subnet.oc1.iad.aaaaaaaaiihcl4v5b2yfhijpnzzukuny33iq4yqx3f5fgdzzvbh42dxw342a",
]
public_subnet_ids = [
  "ocid1.subnet.oc1.iad.aaaaaaaa2lbqwvkve6vlrhuzvn3mbzhyoodke43a7lkv3irsadvvmq3sskra",
  "ocid1.subnet.oc1.iad.aaaaaaaafmdbljgxvmuh7rojxelifsbvv6ys5uf5ob2stpxlja4eg67mahca",
]
vcn_id = "ocid1.vcn.oc1.iad.amaaaaaapl65zfyaeq3fwmwtdq4szjrnaih5ryvavtxmjj3dfffqbakb27kq"
