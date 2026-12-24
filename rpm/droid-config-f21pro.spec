# These and other macros are documented in ../droid-configs-device/droid-configs.inc
# Feel free to cleanup this file by removing comments, once you have memorised them ;)

%define device f21pro
%define vendor duoqin

%define vendor_pretty Qin
%define device_pretty F21 Pro

# Community HW adaptations need this
%define community_adaptation 1

Provides: usb-moded-configs
Obsoletes: usb-moded-defaults

Provides: ofono-configs
Obsoletes: ofono-configs-mer
Obsoletes: ofono-configs-binder

%define ofono_enable_plugins bluez5,hfp_ag_bluez5

# Pixel ratio 1.0 was originally jolla phone with 245ppi, and the devices
# should roughly have their ppi compared to that. Large displays can use
# bigger ratio if seen fit. Values are with 0.25 increments.
%define pixel_ratio 0.75

%define android_version_major 11

%global __requires_exclude_from ^/usr/libexec/droid-hybris/vendor/.*$
%global __provides_exclude_from ^/usr/libexec/droid-hybris/vendor/.*$

# /odm/lib*/*.so are empty mount points for bind mounts of read-only /system
# libs. They are %%ghost (extra-files.files) so upgrades don't write through
# the active bind mounts; create the missing ones here instead.
%define additional_post_scripts \
for u in /usr/lib/systemd/system/odm-lib*.mount; do \
  f=$(sed -n 's/^Where=//p' "$u"); \
  [ -n "$f" ] || continue; \
  [ -e "$f" ] || { mkdir -p "${f%%/*}" && touch "$f"; } || : ; \
done

%include droid-configs-device/droid-configs.inc
%include patterns/patterns-sailfish-device-adaptation-f21pro.inc
%include patterns/patterns-sailfish-device-configuration-f21pro.inc

# IMPORTANT if you want to comment out any macros in your .spec, delete the %
# sign, otherwise they will remain defined! E.g.:
#define some_macro "I'll not be defined because I don't have % in front"

