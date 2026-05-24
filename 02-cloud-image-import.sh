[ -f env.sh ] && source env.sh

qm importdisk 9000 $IMAGE_PATH/noble-server-cloudimg-amd64.img local-lvm

