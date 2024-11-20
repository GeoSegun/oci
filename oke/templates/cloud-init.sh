#!/bin/bash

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

# OKE node startup
curl --fail -H "Authorization: Bearer Oracle" -L0 http://169.254.169.254/opc/v2/instance/metadata/oke_init_script | base64 --decode >/var/run/oke-init.sh
bash /var/run/oke-init.sh --kubelet-extra-args "${kubelet_extra_args}"

# Allow user supplied userdata code
${post_userdata}
