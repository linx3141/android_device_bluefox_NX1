#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'hardware/mediatek',
    'hardware/mediatek/libmtkperf_client',
]


def lib_fixup_drop_aidl_ndk(lib: str, partition: str, *args, **kwargs):
    # The stock vendor blobs link several AOSP AIDL NDK interface libraries
    # (e.g. android.hardware.camera.common-V2-ndk). Modeling these as
    # dependencies of the prebuilt modules pulls in conflicting AIDL versions
    # (V1+V2, frozen vs development), so they are dropped here and installed
    # explicitly through the platform .vendor variants instead.
    return '' if lib.startswith('android.') and lib.endswith('-ndk') else lib


def lib_fixup_formatter(lib: str, partition: str, *args, **kwargs):
    # PixelOS/AOSP 17 ships a host-only Rust library named libformatter, which
    # would shadow the stock MTK codec2 dependency. Route the stock blobs to
    # the renamed libformatter_mtk prebuilt instead.
    return 'libformatter_mtk' if lib == 'libformatter' else lib


# Every android.*-ndk library NEEDED by the stock blobs (extracted with
# `readelf -d <blob> | grep 'Shared library: \[android\..*-ndk\.so\]'` over
# vendor/bluefox/NX1/proprietary). Kept as an explicit list - the generated
# module dependency of those blobs would otherwise pull in platform AIDL
# interfaces with conflicting versions (e.g. camera.common V1 + V2).
NX1_AIDL_NDK_DEPS = {
    'android.frameworks.sensorservice-V1-ndk',
    'android.hardware.audio.common-V3-ndk',
    'android.hardware.audio.core-V2-ndk',
    'android.hardware.audio.core.sounddose-V2-ndk',
    'android.hardware.audio.effect-V2-ndk',
    'android.hardware.bluetooth-V1-ndk',
    'android.hardware.bluetooth.audio-V4-ndk',
    'android.hardware.camera.common-V2-ndk',
    'android.hardware.camera.device-V3-ndk',
    'android.hardware.camera.provider-V3-ndk',
    'android.hardware.common-V2-ndk',
    'android.hardware.common.fmq-V1-ndk',
    'android.hardware.gatekeeper-V1-ndk',
    'android.hardware.gnss-V4-ndk',
    'android.hardware.graphics.allocator-V2-ndk',
    'android.hardware.graphics.common-V4-ndk',
    'android.hardware.graphics.common-V5-ndk',
    'android.hardware.graphics.common-V7-ndk',
    'android.hardware.graphics.composer3-V3-ndk',
    'android.hardware.light-V2-ndk',
    'android.hardware.media.bufferpool2-V2-ndk',
    'android.hardware.media.c2-V1-ndk',
    'android.hardware.power-V4-ndk',
    'android.hardware.power-V5-ndk',
    'android.hardware.radio-V3-ndk',
    'android.hardware.radio.config-V3-ndk',
    'android.hardware.radio.data-V3-ndk',
    'android.hardware.radio.ims-V2-ndk',
    'android.hardware.radio.messaging-V3-ndk',
    'android.hardware.radio.modem-V3-ndk',
    'android.hardware.radio.network-V3-ndk',
    'android.hardware.radio.sap-V1-ndk',
    'android.hardware.radio.sim-V3-ndk',
    'android.hardware.radio.voice-V3-ndk',
    'android.hardware.security.keymint-V3-ndk',
    'android.hardware.security.rkp-V3-ndk',
    'android.hardware.security.secureclock-V1-ndk',
    'android.hardware.security.sharedsecret-V1-ndk',
    'android.hardware.sensors-V2-ndk',
    'android.hardware.sensors-V3-ndk',
    'android.hardware.soundtrigger3-V2-ndk',
    'android.media.audio.common.types-V3-ndk',
}

lib_fixups: lib_fixups_user_type = {
    'libformatter': lib_fixup_formatter,
    **{lib: lib_fixup_drop_aidl_ndk for lib in NX1_AIDL_NDK_DEPS},
    **lib_fixups,
}

# All patching of stock blobs goes through the standard blob_fixup helpers
# (add_needed / replace_needed / regex_replace / binary_regex_replace /
# sig_replace / add_line_if_missing / apktool_patch). Extra shared libraries
# (audio/vtservice/aee/mnld shims) are injected through init rc files via
# `setenv LD_PRELOAD` (see the *.rc entries below) instead of patching the
# ELF DT_NEEDED, which would require patchelf (relocates the program header
# table and breaks AT_PHDR on these MTK binaries).
blob_fixups: blob_fixups_user_type = {
    'system_ext/priv-app/ImsService/ImsService.apk': blob_fixup()
        .apktool_patch('blob-patches/ImsService/0001-ImsService-Export-receivers-that-aren-t-exclusively-.patch'),
    'system_ext/etc/init/init.vtservice.rc': blob_fixup()
        .regex_replace(
            '    ioprio rt 4\n',
            '    ioprio rt 4\n'
            '    setenv LD_PRELOAD /system_ext/lib64/libsink_mtk_audio_shim.so\n',
        ),
    # aee_aedv is a 32-bit binary, aee_aedv64 a 64-bit one, so the preload
    # paths point into /vendor/lib and /vendor/lib64 respectively.
    'vendor/etc/init/aee_aedv.rc': blob_fixup()
        .regex_replace(
            'service aee_aedv /vendor/bin/aee_aedv\n',
            'service aee_aedv /vendor/bin/aee_aedv\n'
            '    setenv LD_PRELOAD /vendor/lib/libaee_crypto_shim.so\n',
        ),
    'vendor/etc/init/aee_aedv64.rc': blob_fixup()
        .regex_replace(
            'service aee_aedv64 /vendor/bin/aee_aedv64\n',
            'service aee_aedv64 /vendor/bin/aee_aedv64\n'
            '    setenv LD_PRELOAD /vendor/lib64/libaee_crypto_shim.so\n',
        ),
    'system_ext/lib64/libsink-mtk.so': blob_fixup()
        .add_needed('libsink_mtk_audio_shim.so'),
    'system_ext/lib64/libimsma.so': blob_fixup()
        .replace_needed('libsink.so', 'libsink-mtk.so'),
    (
        'vendor/bin/hw/android.hardware.audio.service-aidl.mediatek',
        'vendor/lib64/hw/android.hardware.soundtrigger3-impl.so',
        'vendor/lib64/android.hardware.audio.core-impl-mediatek.so',
    ): blob_fixup()
        .replace_needed('libaudio_aidl_conversion_common_ndk.so', 'libaudio_aidl_conversion_common_ndk_prebuilt.so'),
    'vendor/lib64/android.hardware.audio.core-impl-mediatek.so': blob_fixup()
        .add_needed('libaudioutils_shim.so')
        .replace_needed('libaudio_aidl_conversion_common_ndk.so', 'libaudio_aidl_conversion_common_ndk_prebuilt.so'),
    (
        'vendor/lib/mediacas/libclearkeycasplugin.so',
        'vendor/lib64/mediacas/libclearkeycasplugin.so',
    ): blob_fixup()
        .replace_needed('libprotobuf-cpp-full-4.25.8-vendorcompat.so', 'libprotobuf-cpp-full-3.9.1-vendorcompat.so')
        .replace_needed('libprotobuf-cpp-lite-4.25.8-vendorcompat.so', 'libprotobuf-cpp-lite-3.9.1-vendorcompat.so'),
    (
        'vendor/bin/mnld',
        'vendor/lib64/libaalservice.so',
    ): blob_fixup()
        .replace_needed('android.hardware.sensors-V2-ndk.so', 'android.hardware.sensors-V3-ndk.so'),
    (
        'vendor/bin/hw/android.hardware.graphics.allocator-V2-service-mediatek',
        'vendor/lib64/egl/libGLES_mali.so',
        'vendor/lib64/hw/android.hardware.graphics.allocator-V2-mediatek.so',
        'vendor/lib64/hw/mapper.mediatek.so',
        'vendor/lib64/libcodec2_fsr.so',
        'vendor/lib64/libgpud.so',
        'vendor/lib64/vendor.mediatek.hardware.pq_aidl-V2-ndk.so',
        'vendor/lib64/vendor.mediatek.hardware.pq_aidl-V4-ndk.so',
    ): blob_fixup()
        .replace_needed('android.hardware.graphics.common-V5-ndk.so', 'android.hardware.graphics.common-V7-ndk.so'),
    'vendor/lib64/vendor.mediatek.hardware.pq_aidl-V7-ndk.so': blob_fixup()
        .replace_needed('android.hardware.graphics.common-V4-ndk.so', 'android.hardware.graphics.common-V7-ndk.so'),
    'vendor/lib64/hw/audio.primary.mt6768.so': blob_fixup()
        .replace_needed('libalsautils.so', 'libalsautils_stock.so')
        .replace_needed('libtinyalsa.so', 'libtinyalsa_stock.so')
        .replace_needed('libtinyxml2.so', 'libtinyxml2_stock.so'),
    (
        'vendor/lib64/hw/android.hardware.audio.effect.aidl-impl-mediatek.so',
        'vendor/lib64/hw/hwcomposer.mt6768.so',
        'vendor/lib64/hw/vendor.mediatek.hardware.pq_aidl-impl.so',
        'vendor/lib64/libpqxmlparser.so',
        'vendor/lib64/libsilkybrightnesscore.so',
    ): blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2_stock.so'),
    'vendor/lib64/librt_extamp_intf.so': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2_stock.so')
        .replace_needed('libtinyalsa.so', 'libtinyalsa_stock.so'),
    'vendor/bin/factory': blob_fixup()
        .replace_needed('libalsautils.so', 'libalsautils_stock.so')
        .replace_needed('libtinyalsa.so', 'libtinyalsa_stock.so'),
    'vendor/lib64/hw/audio.usb.default.so': blob_fixup()
        .replace_needed('libalsautils.so', 'libalsautils_stock.so')
        .replace_needed('libtinyalsa.so', 'libtinyalsa_stock.so'),
    'vendor/lib64/lib_power_applist.so': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2_stock.so'),
    'vendor/lib64/libnxp_extamp_intf.so': blob_fixup()
        .replace_needed('libtinyalsa.so', 'libtinyalsa_stock.so'),
    'vendor/lib64/libpowerhal.so': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2_stock.so'),
    'vendor/lib64/libutinterface_custom_md.so': blob_fixup()
        .add_needed('libutinterface_md.so'),
}  # fmt: skip


module = ExtractUtilsModule(
    'NX1',
    'bluefox',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)
# proprietary-files.txt is maintained by hand: extraction only pulls what is
# listed there, and files provided by other sources (AOSP audio configs,
# wlan_assistant built from hardware/mediatek, ...) are simply never listed.
# Do not use --kang or a Generated proprietary file, which would re-add every
# stock file and resurrect those duplicates.

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
