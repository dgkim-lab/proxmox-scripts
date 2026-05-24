# run following's inside VM after boot the vm
```bash
sudo apt update
sudo apt install qemu-guest-agent -y
sudo systemctl enable qemu-guest-agent
```

```bash
qm set 9000 --agent enabled=1
```

