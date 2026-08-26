#!/usr/bin/env python3
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Adds a DT_NEEDED entry to a 32/64-bit Android ELF binary without disturbing
# the Android linker or the build's ELF parsers:
#   * keeps the program header table in place (relocating it breaks AT_PHDR),
#   * moves the PT_INTERP string and any PT_NOTE data that the new program
#     header slot would otherwise overwrite into an appended writable
#     PT_LOAD (the linker writes DT_DEBUG there),
#   * updates the dynamic string table / dynamic section in place.
#
# Used by extract-files.py after extraction to restore the required DT_NEEDED
# links on stock MTK blobs (aee_aedv, aee_aedv64, mnld, libsink-mtk.so).

import io
import struct
import sys


def _align(x, a):
    return (x + a - 1) & ~(a - 1)


def _has_needed(data, is64, dyn_off, dyn_size, needed, strtab_off):
    es = 16 if is64 else 8
    for i in range(dyn_size // es):
        tag = struct.unpack_from(('<q' if is64 else '<i'), data, dyn_off + i * es)[0]
        if tag != 1:  # DT_NEEDED
            continue
        off = struct.unpack_from(('<Q' if is64 else '<I'), data, dyn_off + i * es + es // 2)[0]
        end = data.find(b'\0', strtab_off + off)
        if end < 0:
            continue
        name = data[strtab_off + off:end]
        if name == needed.encode():
            return True
    return False


def add_needed(path, needed):
    from elftools.elf.elffile import ELFFile

    with open(path, 'rb') as f:
        data = bytearray(f.read())
    e = ELFFile(io.BytesIO(data))
    is64 = e.elfclass == 64

    dyn_seg = None
    dyn_idx = None
    interp_idx = None
    for i, seg in enumerate(e.iter_segments()):
        if seg['p_type'] == 'PT_DYNAMIC':
            dyn_seg, dyn_idx = seg, i
        if seg['p_type'] == 'PT_INTERP':
            interp_idx = i
    if dyn_seg is None or interp_idx is None:
        raise RuntimeError('%s: missing PT_DYNAMIC/PT_INTERP' % path)

    es = 16 if is64 else 8
    dyn_off = dyn_seg['p_offset']
    dyn_size = dyn_seg['p_filesz']
    strtab = e.get_section_by_name('.dynstr')
    if strtab is None:
        raise RuntimeError('%s: missing .dynstr' % path)
    strtab_off = strtab['sh_offset']
    if _has_needed(data, is64, dyn_off, dyn_size, needed, strtab_off):
        return  # already patched

    recs = [bytearray(data[dyn_off + i * es:dyn_off + (i + 1) * es])
            for i in range(dyn_size // es)]
    assert recs and struct.unpack_from(('<q' if is64 else '<i'), recs[-1], 0)[0] == 0

    dynstr = strtab.data()
    old_stripped = dynstr.rstrip(b'\0')
    new_dynstr = old_stripped + b'\0' + needed.encode() + b'\0'
    new_str_off = len(old_stripped) + 1

    new_recs = []
    for r in recs:
        tag = struct.unpack_from(('<q' if is64 else '<i'), r, 0)[0]
        if tag == 0:
            continue
        new_recs.append(r)

    base_off = _align(len(data), 0x1000)
    max_end = 0
    for seg in e.iter_segments():
        if seg['p_type'] == 'PT_LOAD':
            max_end = max(max_end, seg['p_vaddr'] + seg['p_memsz'])
    base_vaddr = _align(max_end, 0x1000)

    off_dynstr, va_dynstr = base_off, base_vaddr
    off_dynamic = off_dynstr + _align(len(new_dynstr), 8)
    va_dynamic = va_dynstr + _align(len(new_dynstr), 8)

    for r in new_recs:
        tag = struct.unpack_from(('<q' if is64 else '<i'), r, 0)[0]
        if tag == 5:  # DT_STRTAB
            struct.pack_into(('<Q' if is64 else '<I'), r, es // 2, va_dynstr)
        elif tag == 10:  # DT_STRSZ
            struct.pack_into(('<Q' if is64 else '<I'), r, es // 2, len(new_dynstr))
    new_recs.append(struct.pack(('<qQ' if is64 else '<iI'), 1, new_str_off))
    new_recs.append(struct.pack(('<qQ' if is64 else '<iI'), 0, 0))
    new_dynamic = b''.join(new_recs)

    # Move PT_INTERP string into the appended area.
    iph = e['e_phoff'] + interp_idx * e['e_phentsize']
    interp_off = struct.unpack_from(('<Q' if is64 else '<I'), data,
                                    iph + (8 if is64 else 4))[0]
    interp_size = struct.unpack_from(('<Q' if is64 else '<I'), data,
                                     iph + (32 if is64 else 16))[0]
    interp_str = bytes(data[interp_off:interp_off + interp_size]) + b'\0'

    cur_off = off_dynamic + _align(len(new_dynamic), 8)
    cur_va = va_dynamic + _align(len(new_dynamic), 8)
    moved = []  # (new_off, new_va, old_off, blob)

    def append_block(blob, old_off):
        nonlocal cur_off, cur_va
        o, v = cur_off, cur_va
        cur_off += _align(len(blob), 8)
        cur_va += _align(len(blob), 8)
        moved.append((o, v, old_off, blob))
        return o, v

    off_interp, va_interp = append_block(interp_str, interp_off)
    if is64:
        struct.pack_into('<Q', data, iph + 8, off_interp)
        struct.pack_into('<Q', data, iph + 16, va_interp)
        struct.pack_into('<Q', data, iph + 32, len(interp_str))
        struct.pack_into('<Q', data, iph + 40, len(interp_str))
    else:
        struct.pack_into('<I', data, iph + 4, off_interp)
        struct.pack_into('<I', data, iph + 8, va_interp)
        struct.pack_into('<I', data, iph + 16, len(interp_str))
        struct.pack_into('<I', data, iph + 20, len(interp_str))

    # Move PT_NOTE data blocks that the new program header slot would cover.
    phoff = e['e_phoff']
    phentsize = e['e_phentsize']
    old_phnum = e['e_phnum']
    zone_start = phoff + old_phnum * phentsize
    zone_end = zone_start + phentsize
    for seg in e.iter_segments():
        if seg['p_type'] != 'PT_NOTE':
            continue
        so = seg['p_offset']
        ss = seg['p_filesz']
        if so < zone_end and so + ss > zone_start:
            append_block(bytes(data[so:so + ss]), so)

    total = _align(cur_off, 0x1000)

    # Patch PT_DYNAMIC program header to the new dynamic section.
    ph = e['e_phoff'] + dyn_idx * phentsize
    if is64:
        struct.pack_into('<Q', data, ph + 8, off_dynamic)
        struct.pack_into('<Q', data, ph + 16, va_dynamic)
        struct.pack_into('<Q', data, ph + 32, len(new_dynamic))
        struct.pack_into('<Q', data, ph + 40, len(new_dynamic))
    else:
        struct.pack_into('<I', data, ph + 4, off_dynamic)
        struct.pack_into('<I', data, ph + 8, va_dynamic)
        struct.pack_into('<I', data, ph + 16, len(new_dynamic))
        struct.pack_into('<I', data, ph + 20, len(new_dynamic))

    # Update the PT_NOTE program headers that pointed at moved data.
    for seg in e.iter_segments():
        if seg['p_type'] != 'PT_NOTE':
            continue
        so = seg['p_offset']
        ss = seg['p_filesz']
        for o, v, old_off, blob in moved:
            if old_off == so and len(blob) == ss:
                idx = None
                for i, s in enumerate(e.iter_segments()):
                    if s['p_type'] == 'PT_NOTE' and s['p_offset'] == so:
                        idx = i
                        break
                bp = e['e_phoff'] + idx * phentsize
                if is64:
                    struct.pack_into('<Q', data, bp + 8, o)
                    struct.pack_into('<Q', data, bp + 16, v)
                    struct.pack_into('<Q', data, bp + 32, ss)
                    struct.pack_into('<Q', data, bp + 40, ss)
                else:
                    struct.pack_into('<I', data, bp + 4, o)
                    struct.pack_into('<I', data, bp + 8, v)
                    struct.pack_into('<I', data, bp + 16, ss)
                    struct.pack_into('<I', data, bp + 20, ss)

    # Append the new writable PT_LOAD at the old interp/note slot.
    new_ph_off = zone_start
    if new_ph_off + phentsize > e['e_shoff']:
        raise RuntimeError('%s: no room for an extra program header' % path)
    if is64:
        new_phdr = struct.pack('<IIQQQQQQ', 1, 6, off_dynstr, va_dynstr, va_dynstr,
                               total - off_dynstr, total - off_dynstr, 0x1000)
    else:
        new_phdr = struct.pack('<IIIIIIII', 1, off_dynstr, va_dynstr, va_dynstr,
                               total - off_dynstr, total - off_dynstr, 6, 0x1000)
    data[new_ph_off:new_ph_off + phentsize] = new_phdr
    if is64:
        data[56:58] = struct.pack('<H', old_phnum + 1)
    else:
        data[44:46] = struct.pack('<H', old_phnum + 1)

    out = bytearray(data)
    out.extend(b'\0' * (total - len(out)))
    out[off_dynstr:off_dynstr + len(new_dynstr)] = new_dynstr
    out[off_dynamic:off_dynamic + len(new_dynamic)] = new_dynamic
    for o, v, old_off, blob in moved:
        out[o:o + len(blob)] = blob

    # Refresh section headers for .dynstr/.dynamic and moved sections so
    # readelf/llvm-readelf (and the build's elf parser) agree with the
    # program headers.
    e3 = ELFFile(io.BytesIO(out))
    sections = list(e3.iter_sections())

    def sh_index(name, off):
        for i, sec in enumerate(sections):
            if sec.name == name and sec['sh_offset'] == off:
                return i
        return None

    for target, addr, off, size in (
        ('.dynamic', va_dynamic, off_dynamic, len(new_dynamic)),
        ('.dynstr', va_dynstr, off_dynstr, len(new_dynstr)),
    ):
        idx = sh_index(target, target == '.dynamic' and dyn_off or strtab_off)
        if idx is None:
            continue
        sh = e3['e_shoff'] + idx * e3['e_shentsize']
        if is64:
            struct.pack_into('<Q', out, sh + 16, addr)
            struct.pack_into('<Q', out, sh + 24, off)
            struct.pack_into('<Q', out, sh + 32, size)
        else:
            struct.pack_into('<I', out, sh + 12, addr)
            struct.pack_into('<I', out, sh + 16, off)
            struct.pack_into('<I', out, sh + 20, size)

    idx = sh_index('.interp', interp_off)
    if idx is not None:
        sh = e3['e_shoff'] + idx * e3['e_shentsize']
        if is64:
            struct.pack_into('<Q', out, sh + 16, va_interp)
            struct.pack_into('<Q', out, sh + 24, off_interp)
        else:
            struct.pack_into('<I', out, sh + 12, va_interp)
            struct.pack_into('<I', out, sh + 16, off_interp)

    for o, v, old_off, blob in moved:
        if old_off == interp_off:
            continue
        for sec in sections:
            so = sec['sh_offset']
            ss = sec['sh_size']
            if old_off <= so and so + ss <= old_off + len(blob):
                idx = sh_index(sec.name, so)
                if idx is None:
                    continue
                sh = e3['e_shoff'] + idx * e3['e_shentsize']
                delta = so - old_off
                if is64:
                    struct.pack_into('<Q', out, sh + 16, v + delta)
                    struct.pack_into('<Q', out, sh + 24, o + delta)
                else:
                    struct.pack_into('<I', out, sh + 12, v + delta)
                    struct.pack_into('<I', out, sh + 16, o + delta)

    with open(path, 'wb') as f:
        f.write(out)


if __name__ == '__main__':
    if len(sys.argv) != 3:
        print('usage: elf_patch.py <elf> <needed-lib>', file=sys.stderr)
        sys.exit(2)
    add_needed(sys.argv[1], sys.argv[2])
