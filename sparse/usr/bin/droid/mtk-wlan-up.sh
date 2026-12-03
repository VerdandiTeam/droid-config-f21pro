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

# Hand the NVRAM (MAC, calibration) to the driver before power-on: probe reads
# it once, and without it gen4m makes up an F0:D7:AA:<timetick> MAC every boot.
# wlan_assistant does this on Android too, but it polls /dev/wmtWifi and loses
# the race against the power-on below. Header + data must be one write().
NVRAM=/mnt/vendor/nvdata/APCFG/APRDEB/WIFI
n=0
until [ -r $NVRAM ]; do
    n=$((n+1)); [ $n -ge 30 ] && break
    sleep 1
done
if [ -r $NVRAM ]; then
    # like wlan_assistant: drop the 2-byte NVRAM checksum at the end
    size=$(($(stat -c %s $NVRAM) - 2))
    { printf 'WR-BUF:NVRAM'; head -c $size $NVRAM; } > /run/wifi-nvram.buf
    dd if=/run/wifi-nvram.buf of=/dev/wmtWifi bs=16k 2>/dev/null ||
        echo "NVRAM write to driver failed" >&2
    rm -f /run/wifi-nvram.buf
else
    echo "$NVRAM missing, Wi-Fi MAC will be random" >&2
fi

# power on Wi-Fi (done by the Wi-Fi HAL on Android); creates wlan0
echo 1 > /dev/wmtWifi
