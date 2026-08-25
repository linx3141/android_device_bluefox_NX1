#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/bluefox/NX1
KERNEL_PATH := $(DEVICE_PATH)-kernel

# Match the stock GRF board (ro.board.first_api_level=30, api_level=202404).
BOARD_SHIPPING_API_LEVEL := 30

# A/B
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS := \
    boot \
    dtbo \
    init_boot \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vbmeta \
    vbmeta_system \
    vbmeta_vendor \
    vendor \
    vendor_boot \
    vendor_dlkm

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a75

# The stock MTK VoLTE stack (volte_ua/volte_stack/volte_imcb/... under
# /vendor/bin) is built as 32-bit binaries and relies on the 32-bit bionic
# runtime, so the device must ship both ABIs (zygote64_32).
TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_SUPPORTS_32_BIT_APPS := true
TARGET_SUPPORTS_64_BIT_APPS := true
# Boot image
BOARD_KERNEL_BASE              := 0x00000000
BOARD_KERNEL_OFFSET            := 0x40080000
BOARD_KERNEL_PAGESIZE          := 4096
BOARD_RAMDISK_OFFSET           := 0x47c80000
BOARD_KERNEL_TAGS_OFFSET       := 0x4bc80000
BOARD_DTB_OFFSET               := 0x4bc80000
BOARD_BOOT_HEADER_VERSION      := 4
BOARD_INIT_BOOT_HEADER_VERSION := $(BOARD_BOOT_HEADER_VERSION)

BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_KERNEL_SEPARATED_DTBO := true
BOARD_INCLUDE_DTB_IN_BOOTIMG := true

BOARD_RAMDISK_USE_LZ4 := true
BOARD_USES_GENERIC_KERNEL_IMAGE := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT := true

BOARD_MKBOOTIMG_ARGS := --base $(BOARD_KERNEL_BASE)
BOARD_MKBOOTIMG_ARGS += --kernel_offset $(BOARD_KERNEL_OFFSET)
BOARD_MKBOOTIMG_ARGS += --pagesize $(BOARD_KERNEL_PAGESIZE)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)

BOARD_MKBOOTIMG_INIT_ARGS += --header_version $(BOARD_INIT_BOOT_HEADER_VERSION)

BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2 androidboot.serialconsole=0 loglevel=8
BOARD_BOOTCONFIG := androidboot.serialconsole=0

# Bootloader
BOARD_VENDOR := bluefox
TARGET_BOOTLOADER_BOARD_NAME := mt6768
TARGET_NO_BOOTLOADER := true

# Display
TARGET_SCREEN_WIDTH := 540
TARGET_SCREEN_HEIGHT := 1168
TARGET_SCREEN_DENSITY := 240
TARGET_USES_VULKAN := true

# Kernel
BOARD_PREBUILT_DTBIMAGE_DIR := $(KERNEL_PATH)/dtb
BOARD_PREBUILT_DTBOIMAGE := $(KERNEL_PATH)/dtbo.img
TARGET_PREBUILT_KERNEL := $(KERNEL_PATH)/$(BOARD_KERNEL_IMAGE_NAME)

# The GKI kernel builds the eMMC/UFS and other first-stage drivers as
# modules. Stock keeps them in the vendor ramdisk (see
# BLUEFOX-NX1/T69_S39_BLUEFOX_NX1_B1USA_20260112/vendor_boot.img), so mirror
# that set here, otherwise init cannot find any block device and recovery
# cannot start.
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := \
    $(KERNEL_PATH)/vendor_ramdisk_modules/bootprof.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mrdump.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/aee_aed.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_printk_ctrl.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/log_store.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/nvmem_mtk-devinfo.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-socinfo.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_wdt.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/timer-mediatek.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clk-common.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clk-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clk-mt6768-pg.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clkchk-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clkdbg-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clk-fmeter-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/device-apc-common-legacy.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/device-apc-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-scpsys.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-scpsys-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-scpsys-bringup.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pd-chk-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pinctrl-mtk-v2.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pinctrl-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pinctrl-mtk-common-v2_debug.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/i2c-mt65xx.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-pmic-wrap.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mt6397.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mt6358-regulator.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/cache-parity.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/memory-amms.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mt635x-auxadc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/clkbuf.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/teeperf.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mcDrvModule.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/isee.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tkcore.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tkcore_drv.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/dvfsrc-opp-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-dvfsrc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-dvfsrc-regulator.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_dramc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-emi.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/cqhci.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/blocktag.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pidmap.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmc-dbg.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-uart-apdma.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/emicen.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/emimpu.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/emiisu.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/emictrl.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/emi-dummy.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/8250_mtk.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/regulator-vibrator.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/rtc-mt6397.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/phy-generic.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/phy-mtk-tphy.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/musb_hdrc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/musb_main.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/usb_meta.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmc-wp.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/spi-mt65xx.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/irq-dbg.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/extdev_io_class.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pd_dbg_info.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tcpc_class.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tcpc_rt1711h.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pmic_lbat_service.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pmic_lvsys_notify.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/sgm41513d_charger.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-pmic-keys.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-kpd.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mmprofile.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mme.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_cpuhp.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_cpuidle.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-smi.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-smi-dbg.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-icc-core.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmdvfs-ftrace.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmdebug-vcp-stub.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmdvfs.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mmdvfs-debug.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mmqos-common.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mmqos-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_iommu_util.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_iommu.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/iommu_secure.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/iommu_debug.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/iommu_test.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/system_heap.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-cmdq-drv-ext.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/cmdq-platform-mt6768.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/cmdq_helper_inf.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mt6577_auxadc.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/adapter_class.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/charger_class.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_charger_algorithm_class.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_chg_type_det.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_charger_framework.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mt6358_battery.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_battery_manager.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/extcon-mtk-usb.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/rt_pd_manager.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/sc8960x_charger.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tcpci_late_sync.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/pwm-mtk-disp.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_bp_thl.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/leds-mtk.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/leds-mtk-disp.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/leds-mtk-pwm.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/lcm_gpio.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/leds_aw20036.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/spi_slave.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-mml.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_sync.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_panel_ext.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_disp_notify.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/drm_dma_helper.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/drm_display_helper.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/panel-hi8561e_dsi_vdo_yk6xx.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/panel-hi8561n_dsi_vdo_yk6xx.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mediatek-drm.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/aee_rs.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/ufs-mediatek-mod.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/ufs-mediatek-dbg.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/rpmb.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/rpmb-mtk.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/dbg_error_flag.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/sec-rng.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/tui-common.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/jd9365tg_i2c.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/jd9365tn_i2c.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/aee_hangdet.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/arm_dsu_pmu.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/load_track.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/monitor_hang.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk-cqdma.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_battery_oc_throttling.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_dynamic_loading_throttling.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_low_battery_throttling.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_mdpm_v1.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/mtk_pbm.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/reboot-mode.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/sec.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/syscon-reboot-mode.ko \
    $(KERNEL_PATH)/vendor_ramdisk_modules/uload_ind.ko \

BOARD_DO_NOT_STRIP_VENDOR_RAMDISK_MODULES := true

BOARD_SYSTEM_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PATH)/system_dlkm/lib/modules/modules.load))
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(strip $(shell cat $(KERNEL_PATH)/vendor_dlkm/lib/modules/modules.load))
BOARD_SYSTEM_KERNEL_MODULES := $(addprefix $(KERNEL_PATH)/system_dlkm/lib/modules/,$(BOARD_SYSTEM_KERNEL_MODULES_LOAD))
BOARD_VENDOR_KERNEL_MODULES := $(addprefix $(KERNEL_PATH)/vendor_dlkm/lib/modules/,$(BOARD_VENDOR_KERNEL_MODULES_LOAD))
# WMT/connsys modules are shipped in vendor_dlkm but not auto-loaded from
# modules.load (they are pulled in as dependencies of bt_drv_connac1x via
# modules.dep, and insmod'd by init.wmt_drv.rc / init.wlan_drv.rc). Install
# them so depmod records the dependency graph.
BOARD_VENDOR_KERNEL_MODULES += \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/wmt_drv.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/wmt_chrdev_wifi.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/gps_drv_stp.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/wlan_drv_gen4m_6768.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/fmradio_drv_mt6631.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/cmdq-test.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_backlight_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_emi_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_gpu_adv_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_gpu_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_ipi_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_mcupm_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_scmi_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_sspm_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/met_vcore_api.ko \
    $(KERNEL_PATH)/vendor_dlkm/lib/modules/tui-common.ko

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 67108864
BOARD_DTBOIMG_PARTITION_SIZE := 8388608
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE := 8388608
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 67108864

BOARD_SUPER_PARTITION_SIZE := 9663676416
BOARD_SUPER_PARTITION_GROUPS := bluefox_dynamic_partitions
BOARD_BLUEFOX_DYNAMIC_PARTITIONS_SIZE := 9661579264
BOARD_BLUEFOX_DYNAMIC_PARTITIONS_PARTITION_LIST := \
    odm_dlkm \
    product \
    system \
    system_dlkm \
    system_ext \
    vendor \
    vendor_dlkm

BOARD_ODM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_VENDOR_DLKMIMAGE_FILE_SYSTEM_TYPE := erofs

BOARD_ODM_DLKMIMAGE_PARTITION_SIZE := 348160
BOARD_PRODUCTIMAGE_PARTITION_SIZE := 3221225472
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648
BOARD_SYSTEM_DLKMIMAGE_PARTITION_SIZE := 7278592
BOARD_SYSTEM_EXTIMAGE_PARTITION_SIZE := 1073741824
BOARD_VENDORIMAGE_PARTITION_SIZE := 805306368
BOARD_VENDOR_DLKMIMAGE_PARTITION_SIZE := 12697600

TARGET_COPY_OUT_ODM := vendor/odm
TARGET_COPY_OUT_ODM_DLKM := odm_dlkm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_VENDOR_DLKM := vendor_dlkm

BOARD_USES_METADATA_PARTITION := true

# -include vendor/lineage/config/BoardConfigReservedSize.mk

# Recovery
BOARD_INCLUDE_RECOVERY_RAMDISK_IN_VENDOR_BOOT := true
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT := true
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/init/fstab.mt6768
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_USERIMAGES_USE_F2FS := true

# Properties
TARGET_PRODUCT_PROP += \
    $(DEVICE_PATH)/product-platform.prop \
    $(DEVICE_PATH)/product.prop
TARGET_SYSTEM_EXT_PROP += $(DEVICE_PATH)/system_ext.prop
TARGET_VENDOR_PROP += \
    $(DEVICE_PATH)/vendor-platform.prop \
    $(DEVICE_PATH)/vendor.prop

# SEPolicy
include device/mediatek/sepolicy_vndr/SEPolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor

# Verified boot
BOARD_AVB_ENABLE := true
BOARD_AVB_ALGORITHM := SHA256_RSA2048
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --set_hashtree_disabled_flag

BOARD_AVB_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA2048
BOARD_AVB_BOOT_ROLLBACK_INDEX := 1
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 1

BOARD_AVB_VBMETA_SYSTEM := product system system_ext
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := 1
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2

BOARD_AVB_VBMETA_VENDOR := vendor
BOARD_AVB_VBMETA_VENDOR_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_VENDOR_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX := 1
BOARD_AVB_VBMETA_VENDOR_ROLLBACK_INDEX_LOCATION := 3

BOARD_AVB_SYSTEM_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_SYSTEM_EXT_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_PRODUCT_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_VENDOR_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_ODM_DLKM_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_VENDOR_DLKM_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256
BOARD_AVB_SYSTEM_DLKM_ADD_HASHTREE_FOOTER_ARGS += --hash_algorithm sha256

# VINTF
DEVICE_MANIFEST_FILE := $(DEVICE_PATH)/manifest.xml
DEVICE_MATRIX_FILE := $(DEVICE_PATH)/compatibility_matrix.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += \
    hardware/mediatek/vintf/mediatek_framework_compatibility_matrix_aidl.xml \
    hardware/mediatek/vintf/mediatek_framework_compatibility_matrix.xml

ODM_MANIFEST_SKUS := \
    dsds \
    qsqs \
    ss \
    tsts

ODM_MANIFEST_DSDS_FILES := $(DEVICE_PATH)/odm/manifest_dsds.xml
ODM_MANIFEST_QSQS_FILES := $(DEVICE_PATH)/odm/manifest_qsqs.xml
ODM_MANIFEST_SS_FILES := $(DEVICE_PATH)/odm/manifest_ss.xml
ODM_MANIFEST_TSTS_FILES := $(DEVICE_PATH)/odm/manifest_tsts.xml

# Wi-Fi
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
BOARD_HOSTAPD_DRIVER := NL80211
WIFI_DRIVER_FW_PATH_STA := "STA"
WIFI_DRIVER_FW_PATH_AP := "AP"
WIFI_DRIVER_FW_PATH_P2P := "P2P"
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
WIFI_DRIVER_FW_PATH_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_STATE_CTRL_PARAM := "/dev/wmtWifi"
WIFI_DRIVER_STATE_ON := "1"
WIFI_DRIVER_STATE_OFF := "0"

# Inherit the proprietary files
include vendor/bluefox/NX1/BoardConfigVendor.mk
