#!/bin/sh
# Called by bluebinder_post.sh. MTK keeps the BD address in NVRAM
# (first 6 bytes of BT_Addr), not in a property.

NVRAM=/mnt/vendor/nvdata/APCFG/APRDEB/BT_Addr
OUT=/var/lib/bluetooth/board-address

[ -f $OUT ] && exit 0

n=0
until [ -r $NVRAM ]; do
    n=$((n+1)); [ $n -ge 30 ] && { echo "$NVRAM missing" >&2; exit 1; }
    sleep 1
done

addr=$(od -An -tx1 -N6 $NVRAM | tr -d '\n' | sed 's/^ *//; s/ /:/g' | tr a-f A-F)
case $addr in
    ??:??:??:??:??:??) ;;
    *) echo "Bad BD address in $NVRAM: '$addr'" >&2; exit 1 ;;
esac
[ "$addr" = 00:00:00:00:00:00 ] && { echo "Empty BD address in $NVRAM" >&2; exit 1; }

mkdir -p /var/lib/bluetooth
echo $addr > $OUT
