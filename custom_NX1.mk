#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Kati runs inside the Soong nsjail sandbox with the source tree mounted
# read-only. The build-time $(shell) patches below (Aperture, SystemUI) need
# to write source files, so keep the source tree writable inside the sandbox.
BUILD_BROKEN_SRC_DIR_IS_WRITABLE := true

# Inherit from the common 64-bit product configuration. The MTK VoLTE stack
# ships 32-bit daemons, so we need the 32-bit secondary ABI (zygote64_32).
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)

# Inherit from the generic phone product configuration.
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit the device makefile.
$(call inherit-product, device/bluefox/NX1/device.mk)

# Inherit the lineage full phone configuration.
$(call inherit-product, vendor/custom/config/common_full_phone.mk)

# Re-assert after common_full_phone.mk: LineageOS sets
# PRODUCT_NOT_DEBUGGABLE_IN_USERDEBUG := true for userdebug unless
# WITH_ADB_INSECURE is defined (see vendor/lineage/config/common.mk).
# WITH_ADB_INSECURE is set in device.mk; this clears the variable anyway
# so recovery/fastbootd USB stays enabled in userdebug builds. It must be
# an EMPTY assignment: build/make/common/json.mk's add_json_bool maps any
# non-empty value (including the string "false") to JSON true, which would
# force ro.debuggable=0 in the generated build props.
PRODUCT_NOT_DEBUGGABLE_IN_USERDEBUG :=

# These platform packages are not present in this LineageOS 24 tree.
PRODUCT_PACKAGES := $(filter-out com.android.ranging vendor_tracing_descriptors,$(PRODUCT_PACKAGES))

PRODUCT_NAME := custom_NX1
PRODUCT_DEVICE := NX1
PRODUCT_MANUFACTURER := BLUEFOX
PRODUCT_BRAND := BLUEFOX
PRODUCT_MODEL := NX1

PRODUCT_GMS_CLIENTID_BASE := android-bluefox

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="sys_mssi_64_ww_armv82-user 15 AP3A.240905.015.A2 mp1rck6991v164P4 release-keys" \
    BuildFingerprint=BLUEFOX/BF001/BLUEFOX:15/AP3A.240905.015.A2/2025_20260427:user/release-keys \
    DeviceProduct=BLUEFOX \
    SystemName=BF001
