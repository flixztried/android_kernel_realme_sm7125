# Goal: Boot Linux 4.14 (SM7125 / RMX2170 / 206B1) on Stock Realme UI 3.0 (Android 12)
- Repo: `flixztried/android_kernel_realme_sm7125` (branch: `rui3-port`)
- Toolchain: Neutron Clang (`~/toolchains/neutron-clang/bin`) + `LD=ld.lld`
- Stock Reference: `~/firmware/ofp_out/boot.img` (Header v2, Page 4096, Base 0x8000, Stock `image_size`: 42.96 MiB)
- RUI 1.0 Reference: `~/kernel_work/rui1_ref`

## Completed & Current Status
- [x] M1: OpenSSL 3.0 fix in `scripts/extract-cert.c` + baseline build passing
- [x] M2: Added `RTIC_BSS` & `__rticdata` (`arch/arm64/kernel/vmlinux.lds.S`, `include/linux/init.h`) for QHEE hypervisor
- [x] M3: Verified all `CONFIG_TOUCHPANEL_OPPO`, `CONFIG_OPPO_FINGERPRINT_*`, `CONFIG_OPLUS_CHARGER`, and `CONFIG_EROFS_FS` flags are enabled in `atoll_defconfig`
- [ ] M4: Trim uncompressed `Image` `image_size` strictly below `42.96 MiB` (disabled LTO/CFI, in-tree `QCA_CLD_WLAN`, `INIT_STACK_ALL_ZERO`, `RELOCATABLE`, `KALLSYMS_ALL`, `UNICODE`, `KFENCE`, `LRU_GEN`, `WIREGUARD`, `SCHED_BORE`, `IMQ`; switched to `-Os` and `LOG_BUF_SHIFT=17`)
- [ ] M5: Repack with `~/toolchains/magisk/magiskboot` & boot-test on RMX2170
