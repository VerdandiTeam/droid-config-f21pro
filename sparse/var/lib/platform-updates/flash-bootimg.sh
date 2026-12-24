#!/bin/sh

IMG=/boot/hybris-boot.img
BOOT=/dev/mmcblk0p22
PARA=/dev/mmcblk0p2
MARKER=/var/lib/platform-updates/recovery-requested

is_flashed() {
    cmp -n "$(stat -c %s $IMG)" $IMG $BOOT
}

request_recovery() {
    printf 'boot-recovery\0' | dd of=$PARA conv=notrunc,fsync
}

clear_recovery() {
    dd if=/dev/zero of=$PARA bs=32 count=1 conv=notrunc,fsync
}

[ -s $IMG ] && [ -r /proc/cmdline ] || exit 1

# LK write-protects boot unless booted to recovery mode
if grep -q androidboot.force_normal_boot=1 /proc/cmdline; then
    if is_flashed; then
        rm -f $MARKER
        exit 0
    fi
    if [ -e $MARKER ]; then
        rm -f $MARKER
        clear_recovery
        exit 1
    fi
    touch $MARKER && request_recovery || exit 1
else
    clear_recovery || exit 1
    dd if=$IMG of=$BOOT bs=1M conv=notrunc,fsync || exit 1
    echo 3 > /proc/sys/vm/drop_caches
    is_flashed || exit 1
fi

sync
reboot -f
exit 1
