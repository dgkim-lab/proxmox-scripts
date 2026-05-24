# run following's inside VM after boot the vm
```bash
sudo apt update
sudo apt install qemu-guest-agent -y
sudo systemctl enable qemu-guest-agent
```

```bash
# enable this server to be discoverable using shorthostname.local
sudo apt install avahi-daemon
sudo systemctl enable --now avahi-daemon
```

```bash
qm set 9000 --agent enabled=1
```

