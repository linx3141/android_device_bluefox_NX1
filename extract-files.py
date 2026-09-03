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
from extract_utils.module import ProprietaryFile

namespace_imports = [
    'hardware/mediatek',
    'hardware/mediatek/libmtkperf_client',
]

# wlan_assistant is provided by the hardware/mediatek source module (binary +
# /vendor/etc/init/wlan_assistant.rc). The stock prebuilt must never be
# extracted/shipped: it shadows the source module by name and leaves an
# orphaned rc install rule that conflicts with the device tree.
#
# The vendor/etc audio policy files and AOSP hardware feature XMLs below are
# installed from AOSP/device-tree sources instead of the stock blobs
# (device.mk: configs/audio/ + frameworks/av + frameworks/native), so the
# stock copies must not be extracted either - otherwise the same destination
# file is installed twice from two sources.
NX1_SKIPPED_FILES = {
    'vendor/bin/wlan_assistant',
    # audio policy files (device.mk configs/audio/ + frameworks/av copies)
    'vendor/etc/a2dp_in_audio_policy_configuration.xml',
    'vendor/etc/audio_device.xml',
    'vendor/etc/audio_effects_config.xml',
    'vendor/etc/audio_policy_configuration.xml',
    'vendor/etc/audio_policy_configuration_bluetooth_legacy_hal.xml',
    'vendor/etc/audio_policy_volumes.xml',
    'vendor/etc/default_volume_tables.xml',
    'vendor/etc/bluetooth_audio_policy_configuration.xml',
    'vendor/etc/bluetooth_offload_audio_policy_configuration.xml',
    'vendor/etc/usb_audio_accessory_only_policy_configuration.xml',
    'vendor/etc/r_submix_audio_policy_configuration.xml',
    # AOSP feature XMLs (frameworks/native/data/etc copies)
    'vendor/etc/permissions/android.hardware.audio.low_latency.xml',
    'vendor/etc/permissions/android.hardware.consumerir.xml',
    'vendor/etc/permissions/android.hardware.touchscreen.multitouch.distinct.xml',
    'vendor/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml',
    'vendor/etc/permissions/android.hardware.touchscreen.multitouch.xml',
    'vendor/etc/permissions/android.hardware.usb.accessory.xml',
    'vendor/etc/permissions/android.hardware.usb.host.xml',
    'vendor/etc/permissions/android.software.midi.xml',
}


def _filter_skipped_files(file_list):
    """Drop NX1_SKIPPED_FILES from every FileList container."""
    for attr in (
        'files',
        'pinned_files',
        'package_symlinks',
        'filegroup_files',
        'copy_files',
        'all_files',
        'package_files',
        'boot_jars',
        'dummy_shared_libs',
    ):
        old = getattr(file_list, attr)
        new = type(old)()
        for f in old:
            if f.dst not in NX1_SKIPPED_FILES:
                new.add(f)
        setattr(file_list, attr, new)


class NX1ProprietaryFile(ProprietaryFile):
    """Proprietary-files parser that never extracts the skipped blobs."""

    def parse(self):
        super().parse()
        _filter_skipped_files(self.file_list)

    def write_to_file(self):
        # Keep the skipped entries out of the regenerated list as well.
        try:
            lines = self.file_list._FileList__lines_or_files
            self.file_list._FileList__lines_or_files = [
                line for line in lines
                if getattr(line, 'dst', None) not in NX1_SKIPPED_FILES
            ]
        except Exception:
            pass
        super().write_to_file()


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


def postprocess_nx1(ctx):
    """Re-apply the custom ELF/rc patches after stock files are extracted."""
    import os as _os
    import sys as _sys

    _sys.path.insert(
        0,
        _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), 'patches'),
    )
    import elf_patch

    root = _proprietary_root

    # Belt and braces: never keep the stock wlan_assistant prebuilt around.
    for rel in NX1_SKIPPED_FILES:
        skipped = _os.path.join(root, rel)
        if _os.path.exists(skipped):
            _os.remove(skipped)
            print(f'[NX1] removed skipped blob {rel}')

    elf_patches = [
        ('vendor/bin/aee_aedv', 'libaee_crypto_shim.so'),
        ('vendor/bin/aee_aedv64', 'libaee_crypto_shim.so'),
        ('vendor/bin/mnld', 'libmnl_mtk.so'),
        ('system_ext/lib64/libsink-mtk.so', 'libsink_mtk_audio_shim.so'),
    ]
    for rel, needed in elf_patches:
        target = _os.path.join(root, rel)
        if not _os.path.exists(target):
            continue
        try:
            elf_patch.add_needed(target, needed)
        except Exception as exc:  # keep extraction going; report loudly
            print(f'[NX1] ERROR patching {rel}: {exc}', file=_sys.stderr)

    # libmnl_mtk is the stock MTK GPS ML library under a distinct name; if a
    # re-extract happened to restore libmnl.so, refresh the renamed copy too.
    libmnl = _os.path.join(root, 'vendor/lib64/libmnl.so')
    libmnl_mtk = _os.path.join(root, 'vendor/lib64/libmnl_mtk.so')
    if _os.path.exists(libmnl) and not _os.path.exists(libmnl_mtk):
        import shutil
        shutil.copy2(libmnl, libmnl_mtk)

    rc_rel = 'system_ext/etc/init/init.vtservice.rc'
    rc = _os.path.join(root, rc_rel)
    preload = '    setenv LD_PRELOAD /system_ext/lib64/libsink_mtk_audio_shim.so'
    if _os.path.exists(rc):
        with open(rc, 'r', encoding='utf-8') as f:
            content = f.read()
        if preload not in content:
            content = content.replace(
                '    ioprio rt 4\n',
                '    ioprio rt 4\n' + preload + '\n',
                1,
            )
            with open(rc, 'w', encoding='utf-8') as f:
                f.write(content)


module = ExtractUtilsModule(
    'NX1',
    'bluefox',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)
# Use the skipping parser for the main proprietary-files.txt list.
module.proprietary_files = [
    NX1ProprietaryFile(module.proprietary_file_path('proprietary-files.txt')),
]
module.add_postprocess_fn(postprocess_nx1)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
