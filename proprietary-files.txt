#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Python port of the old bash extract-files.sh / setup-makefiles.sh
# (LineageOS 23.x extract-utils is python-only; extract_utils.sh no longer exists).

from extract_utils.fixups_blob import (
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixup_remove_arch_suffix,
    lib_fixup_vendorcompat,
    lib_fixups_user_type,
    libs_clang_rt_ubsan,
    libs_proto_3_9_1,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/motorola/burton',
    'hardware/motorola',
    'hardware/qcom-caf/sm8250',
    'hardware/qcom-caf/wlan',
    'vendor/qcom/opensource/commonsys/display',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/qcom/opensource/dataservices',
    'vendor/qcom/opensource/display',
]

libs_add_vendor_suffix = (
    'com.qualcomm.qti.dpm.api@1.0',
    'libmmosal',
    'vendor.qti.imsrtpservice@3.0',
)


def lib_fixup_vendor_suffix(lib: str, partition: str, *args, **kwargs):
    return f'{lib}-{partition}' if partition == 'vendor' else None


lib_fixups: lib_fixups_user_type = {
    libs_clang_rt_ubsan: lib_fixup_remove_arch_suffix,
    libs_proto_3_9_1: lib_fixup_vendorcompat,
    libs_add_vendor_suffix: lib_fixup_vendor_suffix,
}


def blob_fixup_atfwd_seccomp(ctx, file, file_path, *args, **kwargs):
    # old bash: ensure trailing newline and gettid/lseek entries
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.read().splitlines()
    for syscall in ('gettid', 'lseek'):
        if not any(line.startswith(f'{syscall}:') for line in lines):
            lines.append(f'{syscall}: 1')
    with open(file_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')


# GraphicBuffer outgrew the 0x100 bytes the old A11 blobs allocate for it
# (patterns copied 1:1 from the Neoteric extract-files.sh sigscan calls)
blob_fixups: blob_fixups_user_type = {
    'vendor/etc/seccomp_policy/atfwd@2.0.policy': blob_fixup()
        .call(blob_fixup_atfwd_seccomp),
    # TODO: compare output with the old sed ranges on a real dump; these are regex ports of
    # sed '/start/,/end/d' (whole-element deletion) and may need tuning.
    'vendor/etc/audio_effects.xml': blob_fixup()
        .regex_replace(r'(?s)[ \t]*<effectProxy name="music_helper".*?</effectProxy>\n?', '')
        .regex_replace(r'(?s)[ \t]*<postprocess>.*?</postprocess>\n?', '')
        .regex_replace(r'(?s)[ \t]*<preprocess>.*?</preprocess>\n?', '')
        .regex_replace(
            r'(?m)^.*(mmieffects|mot_speaker_helper|maxxaudio3|_helper"|name="aec"|name="ns").*\n?',
            '',
        ),
    'system_ext/etc/permissions/moto-telephony.xml': blob_fixup()
        .regex_replace('/system/framework/', '/system_ext/framework/'),
    ('vendor/bin/STFlashTool', 'vendor/lib64/sensors.moto.so'): blob_fixup()
        .add_needed('libbase_shim.so'),
    ('vendor/bin/rmt_storage', 'vendor/bin/thermal-engine', 'vendor/lib64/libril-qc-hal-qmi.so'): blob_fixup()
        .binary_regex_replace(b'ro.mot.build.customerid', b'vendor.build.customerid'),
    'vendor/lib64/libdpps.so': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2-v34.so'),
    'vendor/lib64/camera/components/com.mot.node.c2d.so': blob_fixup()
        .sig_replace('13 04 00 B5 00 20 80 52 75 0A 00 94', '13 04 00 B5 00 00 82 52 75 0A 00 94')
        .sig_replace('33 04 00 B5 00 20 80 52 AC 07 00 94', '33 04 00 B5 00 00 82 52 AC 07 00 94'),
    'vendor/lib64/camera/components/com.vidhance.node.processing.so': blob_fixup()
        .sig_replace('F3 03 00 AA 00 20 80 52 F5 03 06 AA', 'F3 03 00 AA 00 00 82 52 F5 03 06 AA')
        .sig_replace('D8 17 00 94 00 20 80 52 E6 17 00 94', 'D8 17 00 94 00 00 82 52 E6 17 00 94'),
    'vendor/lib64/libmot_chi_desktop_helper.so': blob_fixup()
        # NOTE: Neoteric also added libgui_buffer_shim_vendor.so here; Lineage has no such shim
        # (racer/sm8250-common patch the GraphicBuffer size instead), so only the size patches stay.
        .sig_replace('A8 59 00 94 00 20 80 D2 62 59 00 94', 'A8 59 00 94 00 00 82 D2 62 59 00 94')
        .sig_replace('D3 55 00 94 00 20 80 D2 8D 55 00 94', 'D3 55 00 94 00 00 82 D2 8D 55 00 94'),
    'vendor/lib64/libvidhance.so': blob_fixup()
        .add_needed('libcomparetf2_shim.so'),
    'vendor/lib64/libwvhidl.so': blob_fixup()
        .add_needed('libcrypto_shim.so'),
    'vendor/lib64/vendor.qti.hardware.camera.postproc@1.0-service-impl.so': blob_fixup()
        .sig_replace('E4 0A 00 94', '1F 20 03 D5'),
}  # fmt: skip

module = ExtractUtilsModule(
    'burton',
    'motorola',
    namespace_imports=namespace_imports,
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
)

if __name__ == '__main__':
    utils = ExtractUtils.device(module)
    utils.run()
