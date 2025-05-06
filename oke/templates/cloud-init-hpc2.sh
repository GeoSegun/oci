#!/bin/bash

# Get the API server endpoint & the CA cert from IMDS
APISERVER_ENDPOINT=$(curl -sH "Authorization: Bearer Oracle" -L http://169.254.169.254/opc/v2/instance/ | jq -r '.metadata."apiserver_host" | select(. != null)')
KUBELET_CA_CERT=$(curl -sH "Authorization: Bearer Oracle" -L http://169.254.169.254/opc/v2/instance/ | jq -r '.metadata."cluster_ca_cert" | select(. != null)')
NODE_LABELS=$(curl -sH "Authorization: Bearer Oracle" -L http://169.254.169.254/opc/v2/instance/ | jq -r '.metadata."oke-initial-node-labels" | select(. != null)')
KUBELET_EXTRA_ARGS="--node-labels=$NODE_LABELS --register-with-taints=node-role.kubernetes.io/special:NoSchedule"

# Adjust boot volume size        
sudo dd iflag=direct if=/dev/oracleoci/oraclevda of=/dev/null count=1
echo "1" | sudo tee /sys/class/block/`readlink /dev/oracleoci/oraclevda | cut -d'/' -f 2`/device/rescan
sudo /usr/libexec/oci-growfs -y

bash /etc/oke/oke-install.sh \
  --apiserver-endpoint $APISERVER_ENDPOINT \
  --kubelet-ca-cert $KUBELET_CA_CERT \
  --kubelet-extra-args $KUBELET_EXTRA_ARGS

# Configure NetworkManager to ignore calico interfaces
mkdir -p /etc/NetworkManager/conf.d
cat > /etc/NetworkManager/conf.d/calico.conf << EOF
[keyfile]
unmanaged-devices=interface-name:cali*;interface-name:tunl*;interface-name:vxlan.calico;interface-name:vxlan-v6.calico;interface-name:wireguard.cali;interface-name:wg-v6.cali
EOF
systemctl restart NetworkManager

# Required for dind
modprobe ip_tables
modprobe iptable_filter

# Allow user supplied pre userdata code
${pre_userdata}

# Allow user supplied userdata code
${post_userdata}

