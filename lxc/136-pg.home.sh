#!/usr/bin/env bash
set -euo pipefail

[ -f "../env.sh" ] && source ../env.sh

CTID=136
CT_IP=192.168.1.136
HOSTNAME="pg.home.dgkim.net"
#DEFAULT_PASSWORD=changeme

TEMPLATE_STORAGE="local"
ROOTFS_STORAGE="local-lvm"
TEMPLATE="ubuntu-26.04-standard_26.04-1_amd64.tar.zst"

DISK="16"
CPU="2"
MEMORY="2048"
SWAP="1024"
BRIDGE="vmbr0"

# 템플릿 없으면 다운로드
if ! pveam list "$TEMPLATE_STORAGE" | grep -q "$TEMPLATE"; then
  pveam update
  pveam download "$TEMPLATE_STORAGE" "$TEMPLATE"
fi

# LXC 생성
pct create "$CTID" "$TEMPLATE_STORAGE:vztmpl/$TEMPLATE" \
  --hostname "$HOSTNAME" \
  --password "$DEFAULT_PASSWORD" \
  --rootfs "$ROOTFS_STORAGE:$DISK" \
  --cores "$CPU" \
  --memory "$MEMORY" \
  --swap "$SWAP" \
  --net0 "name=eth0,bridge=$BRIDGE,ip=dhcp" \
  --ostype ubuntu \
  --unprivileged 1 \
  --features nesting=1 \
  --onboot 1 \
  --start 1

pct exec "$CTID" -- bash -c "$(cat <<EOF
id -u ubuntu >/dev/null 2>&1 || useradd -m -s /bin/bash ubuntu
echo "ubuntu:${DEFAULT_PASSWORD}" | chpasswd
usermod -aG sudo ubuntu
EOF
)"

MAC=$(pct config "$CTID" | \
  grep '^net0:' | \
  sed -E 's/.*hwaddr=([^,]+).*/\1/')

ssh "$ROUTER_USERNAME@$ROUTER_IP" \
"/ip dhcp-server lease add address=$CT_IP mac-address=$MAC comment=$HOSTNAME"

ssh $ROUTER_USERNAME@$ROUTER_IP \
"/ip dns static add name=$HOSTNAME address=$CT_IP type=A comment=$HOSTNAME"

pct reboot $CTID

echo "LXC 생성 완료: CTID=$CTID, HOSTNAME=$HOSTNAME"
