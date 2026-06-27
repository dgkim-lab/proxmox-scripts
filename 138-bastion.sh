[ -f "env.sh" ] && source env.sh

VMID=138
VM_IP=192.168.1.138
VM_NAME=bastion.dgkim.net
VM_DNS_NAME=${VM_DNS_NAME:-$VM_NAME}
VM_ROOT_SIZE=+12G
VM_MEMORY=2048

DOMAIN_NAME=bastion.dgkim.net

qm clone 9000 $VMID --name $VM_NAME
qm resize $VMID scsi0 $VM_ROOT_SIZE
qm set $VMID --memory $VM_MEMORY
qm set $VMID --agent enabled=1

MAC=$(qm config $VMID | \
  grep net0 | \
  sed -E 's/.*virtio=([^,]+).*/\1/')

ssh $ROUTER_USERNAME@$ROUTER_IP \
"/ip dhcp-server lease add address=$VM_IP mac-address=$MAC comment=$VM_NAME"

#ssh $ROUTER_USERNAME@$ROUTER_IP \
#"/ip dns static add name=$VM_DNS_NAME address=$VM_IP type=A comment=$VM_NAME"

aws route53 change-resource-record-sets \
    --hosted-zone-id $ROUTE53_HOSTED_ZONE_ID \
    --change-batch \
"$(cat <<EOF
{
  "Changes": [
    {
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "${DOMAIN_NAME}.",
        "Type": "A",
        "TTL": 60,
        "ResourceRecords": [
          {
            "Value": "$VM_IP"
          }
        ]
      }
    }
  ]
}
EOF
)"


#qm start $VMID
