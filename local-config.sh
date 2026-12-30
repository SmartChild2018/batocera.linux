#!/bin/bash
set -euo pipefail

ROOT="${1:-${BATOCERA_ROOT:-$(cd "$(dirname "$0")" && pwd)}}"
cd "$ROOT"

BOARD="$ROOT/configs/batocera-rk3399.board"
KDEF="$ROOT/board/batocera/rockchip/rk3399/linux-defconfig.config"
IMK="$ROOT/package/batocera/boot/batocera-initramfs/batocera-initramfs.mk"

sed -i 's/^# CONFIG_SND_SOC_BT_SCO is not set$/CONFIG_SND_SOC_BT_SCO=y/' "$KDEF"
grep -q '^CONFIG_IOT3399M_MCU=y$' "$KDEF" || printf 'CONFIG_IOT3399M_MCU=y\n' >> "$KDEF"

sed -i -e 's/^# \(BR2_TARGET_ARM_TRUSTED_FIRMWARE_CUSTOM_VERSION=.*\)$/\1/' \
       -e 's/^# \(BR2_TARGET_ARM_TRUSTED_FIRMWARE_CUSTOM_VERSION_VALUE=.*\)$/\1/' "$BOARD"
sed -i '/^BR2_TARGET_ARM_TRUSTED_FIRMWARE_LATEST_VERSION=y$/d' "$BOARD"
sed -i 's/^BR2_PACKAGE_UBOOT_EVB_RK3399=y$/# BR2_PACKAGE_UBOOT_EVB_RK3399=y/' "$BOARD"

MARK='BR2_LINUX_KERNEL_CUSTOM_DTS_PATH="$(BR2_EXTERNAL_BATOCERA_PATH)/board/batocera/rockchip/rk3399/dts/rk3399-iot-3399m.dts"'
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

BR2_TARGET_BATOCERA_IMAGES="rockchip/rk3399/iot-3399m"
BR2_PACKAGE_UBOOT_MULTIBOARD_CONFIGS="iot-3399m-rk3399"
BR2_LINUX_KERNEL_CUSTOM_DTS_PATH="$(BR2_EXTERNAL_BATOCERA_PATH)/board/batocera/rockchip/rk3399/dts/rk3399-iot-3399m.dts"
EOF
fi

if ! grep -q 'BATOCERA_INITRAMFS_RK3399_EARLY_FIRMWARE' "$IMK"; then
    ANCHOR='define BATOCERA_INITRAMFS_INSTALL_IMAGES_CMDS'
    LINE=$(grep -n "^${ANCHOR}$" "$IMK" | head -n1 | cut -d: -f1)
    [ -n "$LINE" ] || { echo "ERROR" >&2; exit 1; }
    BLOCK=$(cat <<'EOF'
ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_RK3399),y)
BATOCERA_INITRAMFS_DEPENDENCIES += extralinuxfirmwares
define BATOCERA_INITRAMFS_RK3399_EARLY_FIRMWARE
	mkdir -p $(INITRAMFS_DIR)/lib/firmware/brcm
	cp $(EXTRALINUXFIRMWARES_DIR)/brcm/BCM4345C5.hcd $(INITRAMFS_DIR)/lib/firmware/brcm/
	cp $(EXTRALINUXFIRMWARES_DIR)/brcm/BCM4345C0.hcd $(INITRAMFS_DIR)/lib/firmware/brcm/
endef
BATOCERA_INITRAMFS_PRE_INSTALL_IMAGES_HOOKS += BATOCERA_INITRAMFS_RK3399_EARLY_FIRMWARE
endif
EOF
)
    {
        head -n "$((LINE - 1))" "$IMK"
        printf '%s\n\n' "$BLOCK"
        tail -n "+$LINE" "$IMK"
    } > "$IMK.new"
    mv "$IMK.new" "$IMK"
fi

echo "OK"
