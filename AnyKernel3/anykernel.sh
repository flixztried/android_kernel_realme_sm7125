### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

properties() { '
kernel.string=SM7125 RUI3 Unified Kernel (BakaSU + SUSFS v2.4.0 + NoMount)
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=RMX2061
device.name2=RMX2061L1
device.name3=RMX2063
device.name4=RMX2063L1
device.name5=RMX2170
device.name6=RMX2170L1
device.name7=RMX3081
device.name8=RMX3081L1
device.name9=atoll
device.name10=ossi
supported.versions=11 - 13
supported.patchlevels=
'; }

BLOCK=auto;
IS_SLOT_DEVICE=0;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

dump_boot;

# Preserve 16-byte Qualcomm DTB footer on Image if present in original kernel
if [ -f "$home/Image" ] && [ -f "$split_img/kernel" ]; then
  orig_sz=$(wc -c < "$split_img/kernel")
  if [ "$orig_sz" -ge 16 ]; then
    tail -c 16 "$split_img/kernel" > "$home/qcom_footer.bin"
    img_sz=$(wc -c < "$home/Image")
    pad=$(( (16 - (img_sz % 16)) % 16 ))
    if [ "$pad" -gt 0 ]; then
      dd if=/dev/zero bs=1 count="$pad" >> "$home/Image" 2>/dev/null
    fi
    cat "$home/qcom_footer.bin" >> "$home/Image"
  fi
fi

write_boot;

# Install matching signed qca_cld3_wlan.ko in init's mount namespace (in-OS flashers)
# or stage on /data/local/tmp, /cache, or /metadata (encrypted recovery)
if [ -f "$home/modules/qca_cld3_wlan.ko" ]; then
  run_in_init_ns() {
    if command -v nsenter >/dev/null 2>&1 && nsenter -t 1 -m true >/dev/null 2>&1; then
      nsenter -t 1 -m sh -c "$1"
    elif command -v su >/dev/null 2>&1 && su -mm -c true >/dev/null 2>&1; then
      su -mm -c "$1"
    else
      sh -c "$1"
    fi
  }

  if run_in_init_ns "test -d /data/adb/modules"; then
    MODDIR="/data/adb/modules/sm7125_ko"
    run_in_init_ns "rm -rf '$MODDIR/system/vendor/lib/modules' && mkdir -p '$MODDIR/system/vendor/lib/modules'"
    cat "$home/modules/qca_cld3_wlan.ko" | run_in_init_ns "cat > '$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko' && chown -R root:root '$MODDIR' && chmod 0755 '$MODDIR' '$MODDIR/system' '$MODDIR/system/vendor' '$MODDIR/system/vendor/lib' '$MODDIR/system/vendor/lib/modules' && chmod 0644 '$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko' && chcon -R u:object_r:vendor_file:s0 '$MODDIR/system/vendor/lib/modules' 2>/dev/null || true"
    run_in_init_ns "cat << 'MODPROP' > '$MODDIR/module.prop'
id=sm7125_ko
name=SM7125 RUI3 Kernel Modules
version=v1.0
versionCode=1
author=flixztried
description=Signed qca_cld3_wlan.ko matched to RUI3 4.14 kernel
MODPROP
cat << 'PFS' > '$MODDIR/post-fs-data.sh'
#!/system/bin/sh
MODDIR=\${0%/*}
for STAGED in /data/local/tmp/sm7125_ko/qca_cld3_wlan.ko /cache/sm7125_ko/qca_cld3_wlan.ko /metadata/sm7125_ko/qca_cld3_wlan.ko; do
  if [ -f \"\$STAGED\" ]; then
    rm -rf \"\$MODDIR/system/vendor/lib/modules\"
    mkdir -p \"\$MODDIR/system/vendor/lib/modules\"
    mv -f \"\$STAGED\" \"\$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko\"
    rmdir \"\${STAGED%/*}\" 2>/dev/null
  fi
done
if [ -f \"\$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko\" ]; then
  chown -R root:root \"\$MODDIR/system\"
  chmod 0644 \"\$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko\"
  chcon -R u:object_r:vendor_file:s0 \"\$MODDIR/system/vendor/lib/modules\" 2>/dev/null
fi
PFS
cat << 'SVC' > '$MODDIR/service.sh'
#!/system/bin/sh
MODDIR=\${0%/*}
KO=\"\$MODDIR/system/vendor/lib/modules/qca_cld3_wlan.ko\"
if [ -f \"\$KO\" ] && ! lsmod | grep -q '^wlan '; then
  insmod \"\$KO\" 2>/dev/null
fi
SVC
chmod 0755 '$MODDIR/post-fs-data.sh' '$MODDIR/service.sh'
rm -f '$MODDIR/disable' '$MODDIR/remove'"
    ui_print "- Updated signed qca_cld3_wlan.ko in $MODDIR";
  else
    for STAGE_BASE in /data/local/tmp /cache /metadata; do
      if [ -d "$STAGE_BASE" ] && mkdir -p "$STAGE_BASE/sm7125_ko" 2>/dev/null; then
        cp -f "$home/modules/qca_cld3_wlan.ko" "$STAGE_BASE/sm7125_ko/qca_cld3_wlan.ko"
        chmod 0644 "$STAGE_BASE/sm7125_ko/qca_cld3_wlan.ko"
        ui_print "- Staged signed qca_cld3_wlan.ko in $STAGE_BASE/sm7125_ko (will auto-install at boot)";
        break
      fi
    done
  fi
fi
