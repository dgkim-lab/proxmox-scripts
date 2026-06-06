[ -f "env.sh" ] && source env.sh

VMID=130
VM_IP=192.168.1.30
VM_NAME=k3s2.dgkim.net
VM_DNS_NAME=${VM_DNS_NAME:-$VM_NAME}
VM_ROOT_SIZE=+16G
VM_MEMORY=2048

qm clone 9000 $VMID --name $VM_NAME
qm resize $VMID scsi0 $VM_ROOT_SIZE
qm set $VMID --memory $VM_MEMORY
qm set $VMID --agent enabled=1

MAC=$(qm config $VMID | \
  grep net0 | \
  sed -E 's/.*virtio=([^,]+).*/\1/')

ssh $ROUTER_USERNAME@$ROUTER_IP \
"/ip dhcp-server lease add address=$VM_IP mac-address=$MAC comment=$VM_NAME"

ssh $ROUTER_USERNAME@$ROUTER_IP \
"/ip dns static add name=$VM_DNS_NAME address=$VM_IP type=A comment=$VM_NAME"

#qm start $VMID
