# Goal: Boot Linux 4.14 (SM7125 / RMX2170 / 206B1) on Stock Realme UI 3.0 (Android 12)
- Base Branch: `rui3-port` (from `realme-atoll/android_kernel_realme_sm7125` `android/17`)
- Toolchain: Neutron Clang (`PATH="$HOME/toolchains/neutron-clang/bin:$PATH"`) + `LD=ld.lld`

## Milestones
- [x] M1: Baseline `atoll_defconfig` compiles `Image.gz-dtb` cleanly
- [ ] M2: Enable required RUI 3.0 hardware/FS configs in `arch/arm64/configs/atoll_defconfig`:
  - Touch & FW: `CONFIG_TOUCHPANEL_OPLUS=y`, `CONFIG_OPLUS_FW_UPDATE=y`
  - Optical FP & Secure: `CONFIG_OPLUS_FINGERPRINT=y`, `CONFIG_OPLUS_FINGERPRINT_QCOM=y`, `CONFIG_OPLUS_FINGERPRINT_GOODIX_OPTICAL=y`, `CONFIG_OPLUS_FINGERPRINT_JIIOV_OPTICAL=y`, `CONFIG_OPLUS_SECURE=y`, `CONFIG_OPLUS_SECURE_COMMON=y`, `CONFIG_OPLUS_SECURE_QCOM=y`
  - EROFS & Wi-Fi/MM: `CONFIG_OPLUS_FEATURE_EROFS=y`, `CONFIG_EROFS_FS_CLUSTER_PAGE_LIMIT=1`, `CONFIG_OPLUS_FEATURE_WIFI_SLA=y`, `CONFIG_OPLUS_FEATURE_WIFI_CAPCENTER=y`, `CONFIG_OPLUS_FEATURE_WIFI_OPLUSWFD=y`, `CONFIG_OPLUS_MULTI_KSWAPD=y`, `CONFIG_OPLUS_ZRAM_OPT=y`
- [ ] M3: Fix any C/Kconfig compile errors triggered by M2 flags
- [ ] M4: Verify `RTIC_BSS` / QHEE segment layout in `arch/arm64/kernel/vmlinux.lds.S` matches stock `boot.img`
- [ ] M5: Pack boot image with stock RUI 3.0 header/cmdline/DTBO & boot-test on RMX2170
