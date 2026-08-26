#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

import os
import sys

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


lib_fixups: lib_fixups_user_type = {
    'libformatter': lib_fixup_formatter,
    **lib_fixups,
}

_proprietary_root = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    '..', '..', '..', 'vendor', 'bluefox', 'NX1', 'proprietary',
)
_fixup_roots = [_proprietary_root]
for _arg in sys.argv[1:]:
    if os.path.isdir(_arg):
        _fixup_roots.append(_arg)
for _fixup_root in _fixup_roots:
    for _dirpath, _dirnames, _filenames in os.walk(_fixup_root):
        for _filename in _filenames:
            if _filename.startswith('android.') and _filename.endswith('-ndk.so'):
                lib_fixups[_filename[:-3]] = lib_fixup_drop_aidl_ndk


blob_fixups: blob_fixups_user_type = {
    'system_ext/priv-app/ImsService/ImsService.apk': blob_fixup()
        .apktool_patch('blob-patches/ImsService/0001-ImsService-Export-receivers-that-aren-t-exclusively-.patch'),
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

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
