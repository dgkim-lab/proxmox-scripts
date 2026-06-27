[ -f "env.sh" ] && source env.sh

VMID=132
VOLUME_STORAGE=sda-zfs
VOLUME_SIZE=${VOLUME_SIZE:-10G}
VOLUME_SLOT=${VOLUME_SLOT:-scsi1}

case "$VOLUME_SIZE" in
  *[Gg]) VOLUME_SIZE_GIB=${VOLUME_SIZE%[Gg]} ;;
  *[0-9]) VOLUME_SIZE_GIB=$VOLUME_SIZE ;;
  *)
    echo "VOLUME_SIZE must be an integer GiB value like 40 or 40G" >&2
    exit 1
    ;;
esac

qm set $VMID --$VOLUME_SLOT $VOLUME_STORAGE:$VOLUME_SIZE_GIB
