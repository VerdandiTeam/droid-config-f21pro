#!/bin/sh
# Bring up MTK Wi-Fi once wmt_loader has finished connsys init.

# wait for wmt_loader (gen4m reads the consys EMI base at module load)
n=0
until [ "$(getprop vendor.connsys.driver.ready)" = yes ]; do
    n=$((n+1)); [ $n -ge 60 ] && { echo "connsys not ready" >&2; exit 1; }
    sleep 1
done

# Bluetooth char dev (/dev/stpbt) for the BT HAL; independent of Wi-Fi
modprobe bt_drv || echo "bt_drv load failed" >&2

modprobe -a wmt_chrdev_wifi wlan_drv_gen4m || exit 1

n=0
until [ -e /dev/wmtWifi ]; do
    n=$((n+1)); [ $n -ge 10 ] && { echo "/dev/wmtWifi missing" >&2; exit 1; }
    sleep 1
done

# power on Wi-Fi (done by the Wi-Fi HAL on Android); creates wlan0
echo 1 > /dev/wmtWifi
