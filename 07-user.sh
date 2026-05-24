[ -f env.sh ] && source env.sh

qm set 9000 --ciuser ubuntu
qm set 9000 --sshkey $SSH_PUBLIC_KEY
qm set 9000 --ipconfig0 ip=dhcp
qm set 9000 --cipassword "$DEFAULT_PASSWORD"

