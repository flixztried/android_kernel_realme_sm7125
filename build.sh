#!/usr/bin/env bash
set -euo pipefail

export PATH="$HOME/toolchains/neutron-clang/bin:$PATH"
MAKE_ARGS=(
  -j"$(nproc)"
  O=out
  ARCH=arm64
  CC=clang
  LD=ld.lld
  AR=llvm-ar
  NM=llvm-nm
  OBJCOPY=llvm-objcopy
  OBJDUMP=llvm-objdump
  STRIP=llvm-strip
  CROSS_COMPILE=aarch64-linux-gnu-
  CROSS_COMPILE_ARM32=arm-linux-gnueabi-
)

sh scripts/prepare_bakasu.sh --check
make "${MAKE_ARGS[@]}" atoll_defconfig
make "${MAKE_ARGS[@]}" headers_install INSTALL_HDR_PATH="$PWD/out/usr"
make "${MAKE_ARGS[@]}" Image modules

python3 - << 'PY'
import struct
b = open("out/arch/arm64/boot/Image", "rb").read()
sz = struct.unpack_from("<Q", b, 16)[0]
limit = 45047808
print(f"VERIFIED Image: {sz:,} B ({sz/1048576:.2f} MiB <= {limit/1048576:.2f} MiB) | FREE: {(limit-sz)/1048576:.2f} MiB")
assert sz <= limit, "Image exceeds bootloader 42.96 MiB limit!"
PY

mkdir -p out/dist
llvm-strip --strip-debug out/drivers/staging/qcacld-3.0/wlan.ko -o out/dist/qca_cld3_wlan.ko
./out/scripts/sign-file sha512 out/certs/signing_key.pem out/certs/signing_key.x509 out/dist/qca_cld3_wlan.ko
echo "Signed Wi-Fi module ready: out/dist/qca_cld3_wlan.ko"

if [ -d "AnyKernel3" ]; then
  AK3_STAGE="out/ak3_stage"
  rm -rf "$AK3_STAGE"
  cp -a AnyKernel3 "$AK3_STAGE"
  mkdir -p "$AK3_STAGE/modules"
  cp -f out/arch/arm64/boot/Image "$AK3_STAGE/Image"
  cp -f out/dist/qca_cld3_wlan.ko "$AK3_STAGE/modules/qca_cld3_wlan.ko"
  ZIP_NAME="AnyKernel3-SM7125-RUI3-$(date +%Y%m%d-%H%M).zip"
  rm -f out/dist/AnyKernel3-SM7125-RUI3-*.zip
  (cd "$AK3_STAGE" && zip -r9 "../dist/$ZIP_NAME" . -x '*.git*' > /dev/null)
  echo "AnyKernel3 flashable zip ready: out/dist/$ZIP_NAME"
fi
