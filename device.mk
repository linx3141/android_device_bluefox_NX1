#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Build-time source patches, applied idempotently: `git apply --check` fails
# once a patch is already applied, so repeated builds are no-ops and a clean
# repo sync is sufficient - no manual edits required.
#
# - 0001 Aperture: default video stabilization to off. The IMX230 + MTK EIS
#   combo produces corrupted (split/flashing) frames when stabilization is
#   enabled; users can still enable it manually.
$(shell \
  for spec in \
    "packages/apps/Aperture:0001-Aperture-video-stabilization-default-off.patch" \
  ; do \
    repo=$${spec%%:*}; f=$${spec##*:}; \
    (cd $$repo && git apply --check $(CURDIR)/device/bluefox/NX1/patches/$$f 2>/dev/null && git apply $(CURDIR)/device/bluefox/NX1/patches/$$f 2>/dev/null) || true; \
  done)

# uwuAOSP
UWU_DEVICE_TYPE := phone
UWU_SUPPORTS_TELEPHONY := true
UWU_MAINTAINER := Linx3141

# Display. Must be set here (product stage), NOT only in BoardConfig.mk:
# vendor/custom/config/common.mk reads TARGET_SCREEN_WIDTH during lunch to
# pick the bootanimation resolution, before BoardConfig.mk is evaluated.
TARGET_SCREEN_WIDTH := 540
TARGET_SCREEN_HEIGHT := 1168
TARGET_SCREEN_DENSITY := 240

# The stock kernel and vendor blobs are 4K page aligned.
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 4096

# Match the stock release: the device shipped with Android 15 (API 35) and a
# vendor API surface of 202404. Without this, ro.vendor.api_level defaults to
# the current release (202504), which changes framework behavior (e.g. the
# UiccController physical-slot adjustment) and crashes com.android.phone.
PRODUCT_SHIPPING_API_LEVEL := 35

# Inherit generic_ramdisk product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Setup dalvik vm configs
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)

# A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=erofs \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_PACKAGES += \
    checkpoint_gc \
    otapreopt_script

PRODUCT_PACKAGES += \
    create_pl_dev \
    create_pl_dev.recovery

# Audio
PRODUCT_PACKAGES += \
    audio.primary.default \
    audio.bluetooth.default \
    audio_policy.stub \
    audio.r_submix.default \
    audio.usb.default

PRODUCT_PACKAGES += \
    libaecsw \
    libagc1sw \
    libagc2sw \
    libbassboostsw \
    libbundleaidl \
    libdownmixaidl \
    libdynamicsprocessingaidl \
    libequalizersw \
    libhapticgeneratoraidl \
    libloudnessenhanceraidl \
    libnssw \
    libpreprocessingaidl \
    libpresetreverbsw \
    libreverbaidl \
    libspatializersw \
    libvirtualizersw \
    libvisualizeraidl \
    libvolumesw \
    libextensioneffect

PRODUCT_PACKAGES += \
    MtkInCallService

# MTK IMS service (VoLTE). Extracted from the stock system_ext partition.
PRODUCT_PACKAGES += \
    ImsService \
    MtkGbaService \
    MtkTelephonyAssist \
    mediatek-ims-extension-plugin \
    TelephonyImsOverlay

PRODUCT_COPY_FILES += \
    vendor/bluefox/NX1/prebuilts/framework/OPCommonTelephony.jar:$(TARGET_COPY_OUT_SYSTEM_EXT)/framework/OPCommonTelephony.jar

PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/audio/,$(TARGET_COPY_OUT_VENDOR)/etc)

PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/a2dp_in_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_in_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.software.midi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.midi.xml

$(call soong_config_set_bool,android_hardware_audio,skip_speaker_layout_channel_mask_field,true)

# Bluetooth
PRODUCT_PACKAGES += \
    android.hardware.bluetooth-service-mediatek

PRODUCT_PACKAGES += \
    android.hardware.bluetooth_le.prebuilt.xml \
    android.hardware.bluetooth.prebuilt.xml

# Boot
PRODUCT_PACKAGES += \
    android.hardware.boot-service.mediatek \
    android.hardware.boot-service.mediatek_recovery

# Camera
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.camera.full.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.full.xml

# Chipinfo
PRODUCT_PACKAGES += \
    chipinfo

# Display
PRODUCT_PACKAGES += \
    android.hardware.memtrack-service.mediatek

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml

PRODUCT_PACKAGES += \
    android.hardware.vulkan.compute-0.prebuilt.xml \
    android.hardware.vulkan.level-1.prebuilt.xml \
    android.hardware.vulkan.version-1_3.prebuilt.xml \
    android.software.opengles.deqp.level-2024-03-01.prebuilt.xml \
    android.software.vulkan.deqp.level-2024-03-01.prebuilt.xml

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

PRODUCT_VENDOR_LINKER_CONFIG_FRAGMENTS += \
    $(LOCAL_PATH)/configs/linker/linker.config.json

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

PRODUCT_PACKAGES += \
    fastbootd

# Fingerprint: not present on NX1.

# GNSS
PRODUCT_PACKAGES += \
    android.hardware.location.gps.prebuilt.xml

# Health
PRODUCT_PACKAGES += \
    android.hardware.health-service.mediatek \
    android.hardware.health-service.mediatek-recovery

# Keymint
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.keystore.app_attest_key.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.keystore.app_attest_key.xml \
    frameworks/native/data/etc/android.software.device_id_attestation.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.device_id_attestation.xml

PRODUCT_PACKAGES += \
    android.hardware.hardware_keystore_V3.xml

# Overlay
$(call inherit-product, hardware/mediatek/overlay/mssi.mk)

DEVICE_PACKAGE_OVERLAYS += \
    $(LOCAL_PATH)/overlay-lineage

PRODUCT_PACKAGES += \
    FrameworksResCutoutOverlay \
    FrameworksResOverlayCommon \
    FrameworksResStatusBarOverlay \
    CarrierConfigCommon \
    LineageSettingsOverlayCommon \
    LineageSystemUIOverlayCommon \
    NcmTetheringOverlay \
    PixelLauncherResTarget \
    SystemUIPaddingOverlayNX1

# Infrared
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.consumerir.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.consumerir.xml

# Face unlock
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.biometrics.face.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.biometrics.face.xml

# Media
PRODUCT_PACKAGES += \
    android.hardware.media.c2-mediatek-64b.rc

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/media/media_codecs_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    $(LOCAL_PATH)/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    $(LOCAL_PATH)/configs/media/mtk_platform_codecs_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mtk_platform_codecs_config.xml

# Platform
TARGET_BOARD_PLATFORM := mt6768

# Power
PRODUCT_PACKAGES += \
    android.hardware.power-service.lineage-libperfmgr \
    libaee_crypto_shim \
    libmtkperf_client \
    libmtkperf_client_vendor \
    libperfctl_vendor \
    libpowerhalwrap \
    libpowerhalwrap_vendor \
    libsink_mtk_audio_shim

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/power/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

PRODUCT_PACKAGES += \
    vendor.mediatek.hardware.mtkpower@1.0.vendor

# Properties
include hardware/mediatek/configs/properties/vendor_logtag.mk

# Radio
ENABLE_VENDOR_RIL_SERVICE := true

$(call inherit-product, hardware/lineage/compat/frameworks/compat.mk)
$(call inherit-product, hardware/mediatek/frameworks/mediatek-frameworks.mk)

# MTK telephony/IMS framework jars required on the boot classpath (prebuilts
# from the reference LineageOS 23.2 build).
#
# mediatek-common / mediatek-telecom-common / mediatek-telephony-common are NOT
# listed here: hardware/mediatek/frameworks/mediatek-frameworks.mk (inherited
# above) already declares them, with the system_ext: prefix. Adding them a
# second time without the prefix makes Soong emit two identical install rules
# for the same boot artifact (e.g. .../system/framework/arm64/
# boot-mediatek-telecom-common.art), and Kati runs with
# -werror_overriding_commands, so the build dies with "overriding commands for
# target". Only the jars that no other makefile provides are added here.
PRODUCT_BOOT_JARS += \
    mediatek-ims-base \
    mediatek-ims-common \
    mediatek-telephony-base

# The prebuilt MTK telephony/IMS jars were built against the Android 15/16
# framework. Android 17 (PixelOS) changed several telephony/UICC internals
# (GsmMmiCode, UsimFileHandler, ...), so hard boot-image verification fails.
# Keep the jars for IMS/VoLTE and downgrade hard verifier errors instead of
# aborting the build; the affected classes fall back to runtime verification.
PRODUCT_DEX_PREOPT_BOOT_FLAGS += --no-abort-on-hard-verifier-error

# dex_import modules do not get their jar installed by the bootclasspath
# handling alone; explicitly install them so the jars land in
# /system/framework (the runtime needs them to resolve the MTK IMS classes).
# Same rule as above applies: telecom-common / telephony-common come from
# mediatek-frameworks.mk already, so listing them again here would duplicate
# the install rules.
PRODUCT_PACKAGES += \
    mediatek-ims-base \
    mediatek-ims-common \
    mediatek-telephony-base

PRODUCT_PACKAGES += \
    mdota_symlink

PRODUCT_PACKAGES += \
    android.software.ipsec_tunnels.prebuilt.xml

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.telephony.ims.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/android.hardware.telephony.ims.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-com.mediatek.ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-com.mediatek.ims.xml \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-com.mediatek.telephony.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-com.mediatek.telephony.xml

# Ramdisk / vendor init files: installed to /vendor/etc/init/hw (imported
# via ro.vendor.rc) and the first-stage ramdisk fstab. init.mt6768.usb.rc is
# provided by hardware/mediatek (target_board_platform prebuilt template),
# not from a file in this tree.
#
# fstab.mt6768.vendor_ramdisk is NOT a dead entry: referencing the
# vendor_ramdisk variant of the fstab.mt6768 prebuilt_etc is what installs
# the fstab into the vendor ramdisk (first_stage_ramdisk/system/etc), which
# first-stage init needs to mount the dynamic partitions. Dropping it makes
# every build unbootable (init panics early with no fstab to mount).
PRODUCT_PACKAGES += \
    fstab.enableswap \
    fstab.mt6768 \
    fstab.mt6768.vendor_ramdisk \
    init.cgroup.rc \
    init.connectivity.common.rc \
    init.connectivity.rc \
    init.insmod.sh \
    init.insmod.mt6768.cfg \
    init.modem.rc \
    init.mt6768.rc \
    init.mt6768.usb.rc \
    init.mtkgki.rc \
    init.project.rc \
    init.recovery.mt6768.rc \
    init.sensor_1_0.rc \
    init_connectivity.rc \
    ueventd.mt6768.rc

# Recovery
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/init.recovery.mt6768.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6768.rc

# Sensors
PRODUCT_PACKAGES += \
    android.hardware.sensors-service.multihal \
    android.hardware.sensors@2.0-subhal-impl-1.0

PRODUCT_PACKAGES += \
    sensors.dynamic_sensor_hal

PRODUCT_PACKAGES += \
    android.hardware.sensor.accelerometer.prebuilt.xml \
    android.hardware.sensor.dynamic.head_tracker.prebuilt.xml \
    android.hardware.sensor.light.prebuilt.xml \
    android.hardware.sensor.proximity.prebuilt.xml \
    android.hardware.sensor.stepcounter.prebuilt.xml \
    android.hardware.sensor.stepdetector.prebuilt.xml

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/google/interfaces \
    hardware/google/pixel \
    hardware/google/pixel/pixelstats \
    hardware/google/pixel/power-libperfmgr \
    hardware/lineage/interfaces/power-libperfmgr \
    hardware/mediatek \
    hardware/mediatek/libmtkperf_client

# Thermal
PRODUCT_PACKAGES += \
    android.hardware.thermal-service.mediatek

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/thermal/thermal_info_config.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal_info_config.json

# Touch
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.distinct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.distinct.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.xml

# Touch panel (JADARD JD9365 TDDI) firmware; the ramdisk copies are needed by
# first-stage init so the touch driver can probe in recovery.
PRODUCT_COPY_FILES += \
    vendor/bluefox/NX1/proprietary/vendor/firmware/Jadardtg_firmware.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/Jadardtg_firmware.bin \
    vendor/bluefox/NX1/proprietary/vendor/firmware/Jadardtn_firmware.bin:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/vendor/firmware/Jadardtn_firmware.bin

PRODUCT_PACKAGES += \
    android.hardware.faketouch.prebuilt.xml

# USB
PRODUCT_PACKAGES += \
    android.hardware.usb-service.mediatek \
    android.hardware.usb.gadget-service.mediatek

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml

$(call soong_config_set_bool,android_hardware_mediatek_usb,audio_accessory_supported,true)

# Verified Boot
PRODUCT_PACKAGES += \
    android.software.verified_boot.prebuilt.xml

# Vibrator
PRODUCT_PACKAGES += \
    android.hardware.vibrator-service.mediatek

# VNDK
PRODUCT_PACKAGES += \
    vndservicemanager

# Wi-Fi
$(call soong_config_set_bool,mediatek_wifi_hal,use_pre_baklava_qpr0_struct,true)

PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal-wrapper \
    wlan_assistant \
    wpa_supplicant

PRODUCT_PACKAGES += \
    android.hardware.wifi.direct.prebuilt.xml \
    android.hardware.wifi.passpoint.prebuilt.xml \
    android.hardware.wifi.prebuilt.xml

# TrustKernel Keymint/Gatekeeper HAL. The prebuilt modules exist in
# vendor/bluefox/NX1/Android.bp but were never referenced by PRODUCT_PACKAGES,
# so the HALs were missing from vendor. Without keymint, keystore2 cannot start
# and boot deadlocks (vold waits for keystore2, mount_all waits for vold).
PRODUCT_PACKAGES += \
    android.hardware.security.keymint@3.0-service.trustkernel \
    android.hardware.gatekeeper-service.trustkernel \
    android.hardware.security.keymint@3.0-service.trustkernel.xml \
    android.hardware.gatekeeper-service.trustkernel.xml \
    android.hardware.security.secureclock-service.trustkernel.xml \
    android.hardware.security.sharedsecret-service.trustkernel.xml \
    teed \
    tee_check_keybox \
    android.hardware.bluetooth.audio@2.0-impl

# Lindroid: run a Wayland session (kwin_wayland / KDE Plasma) with Mali
# acceleration inside a container at the panel's native 540x1168. The three
# userspace repositories (vendor/lindroid, external/libhybris, external/lxc)
# are YAAP forks and are pulled as a set, see
# .repo/local_manifests/lindroid.xml and lindroid-patches/PORTING.md.
$(call inherit-product, vendor/lindroid/lindroid.mk)

# Lindroid needs CONFIG_SYSVIPC=y in the kernel. Our kernel is a stock prebuilt
# whose config diverges from the mandatory kernel config, so the VINTF kernel
# requirement check would fail the build (PORTING.md section 2).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Keep init from walking the container rootfs on every boot. Works together
# with libselinux/0001-restorecon-exclude-large-trees.patch.
PRODUCT_SYSTEM_PROPERTIES += ro.restorecon.exclude=/data/lindroid

# Inherit the proprietary files
$(call inherit-product, vendor/bluefox/NX1/NX1-vendor.mk)
$(call inherit-product, vendor/bluefox/NX1/NX1-vendor-extra.mk)
