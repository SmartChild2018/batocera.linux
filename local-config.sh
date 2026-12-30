#!/bin/bash
set -euo pipefail

ROOT="${1:-${BATOCERA_ROOT:-$(cd "$(dirname "$0")" && pwd)}}"
cd "$ROOT"

BOARD="$ROOT/configs/batocera-rk3399.board"

MARK='BR2_LINUX_KERNEL_INTREE_DTS_NAME="rockchip/rk3399-leez-p710"'
if ! grep -qxF "$MARK" "$BOARD"; then
    for key in \
        BR2_LINUX_KERNEL_INTREE_DTS_NAME \
        BR2_LINUX_KERNEL_CUSTOM_DTS_PATH \
        BR2_PACKAGE_UBOOT_ORANGEPI_800 \
        BR2_PACKAGE_UBOOT_ORANGEPI_4_LTS \
        BR2_PACKAGE_UBOOT_HUGSUN_X99 \
        BR2_PACKAGE_UBOOT_EVB_RK3399 \
        BR2_PACKAGE_ROCKPRO64_BLOBS; do
        sed -i "s/^${key}=/# ${key}=/" "$BOARD"
    done
    cat >> "$BOARD" <<'EOF'

BR2_TARGET_BATOCERA_IMAGES="rockchip/rk3399/leez-p710"
BR2_PACKAGE_UBOOT_MULTIBOARD_CONFIGS="leez-rk3399"
BR2_LINUX_KERNEL_INTREE_DTS_NAME="rockchip/rk3399-leez-p710"
EOF
fi

echo "OK"
