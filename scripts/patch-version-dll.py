#!/usr/bin/env python3
"""
Patches two stability bugs in PVZ Fusion 4.2 Spanish translation's version.dll:
  1. Unconditionally resets cached g_dailyButtonGo on EnterMainMenu hooks
     (0x2bde97315 and 0x2bde974d5) instead of dereferencing a stale GC'd pointer
     when returning from gameplay to the main menu.
  2. Hardens IsActive(GameObject*) at 0x2bde92ab1 via a .text cave (0x2bdffae80)
     to verify obj->klass == g_GameObjectClass and !IsBadReadPtr(obj->m_CachedPtr, 0x18)
     before invoking UnityEngine.GameObject::get_activeInHierarchy.

Idempotent and strictly verifies expected original bytes before patching.
"""
import struct
import sys
import hashlib

EXPECTED_ORIG_SHA256 = None  # Checked via exact instruction signatures at each site

def patch_version_dll(path: str) -> None:
    data = bytearray(open(path, "rb").read())

    pe_off = struct.unpack_from("<I", data, 0x3C)[0]
    if data[pe_off:pe_off+4] != b"PE\x00\x00":
        raise RuntimeError("Not a valid PE file")

    num_sec = struct.unpack_from("<H", data, pe_off + 6)[0]
    opt_size = struct.unpack_from("<H", data, pe_off + 20)[0]
    image_base = struct.unpack_from("<Q", data, pe_off + 24 + 24)[0]
    sec_off = pe_off + 24 + opt_size

    text_sec = None
    for i in range(num_sec):
        off = sec_off + i * 40
        name = data[off:off+8].rstrip(b"\x00")
        if name == b".text":
            vsize, vaddr, rsize, rptr = struct.unpack_from("<IIII", data, off + 8)
            text_sec = (off, vsize, vaddr, rsize, rptr)
            break

    if text_sec is None:
        raise RuntimeError(".text section not found")

    sec_hdr_off, vsize, vaddr, rsize, rptr = text_sec
    text_va = image_base + vaddr

    def va_to_raw(va: int) -> int:
        return rptr + (va - text_va)

    def rel32(next_va: int, target_va: int) -> bytes:
        return struct.pack("<i", target_va - next_va)

    # Target VAs (relative to version.dll ImageBase 0x2bde70000)
    base_delta = image_base - 0x2bde70000
    va_isactive_hook = 0x2bde92ab1 + base_delta
    va_isactive_resume = 0x2bde92ab9 + base_delta
    va_isactive_false = 0x2bde92af0 + base_delta
    va_isactive_resolve_method = 0x2bde92b00 + base_delta
    va_iat_isbadreadptr = 0x2be04f790 + base_delta
    va_enter_menu_1 = 0x2bde97312 + base_delta
    va_enter_menu_2 = 0x2bde974d2 + base_delta
    va_cave = 0x2bdffae80 + base_delta

    raw_hook = va_to_raw(va_isactive_hook)
    raw_em1 = va_to_raw(va_enter_menu_1)
    raw_em2 = va_to_raw(va_enter_menu_2)
    raw_cave = va_to_raw(va_cave)

    # Check if already patched
    if (data[raw_em1:raw_em1+5] == bytes.fromhex("48 85 c9 eb 49") and
        data[raw_em2:raw_em2+5] == bytes.fromhex("48 85 c9 eb 49") and
        data[raw_hook] == 0xE9):
        print(f"version.dll is already patched ({path})")
        return

    # Strict byte verification before patching
    assert data[raw_hook:raw_hook+8] == bytes.fromhex("48 89 d1 48 85 d2 74 47"), \
        f"Unexpected bytes at IsActive hook: {data[raw_hook:raw_hook+8].hex(' ')}"
    assert data[raw_em1:raw_em1+10] == bytes.fromhex("48 85 c9 74 49 e8 64 b7 ff ff"), \
        f"Unexpected bytes at EnterMainMenu #1: {data[raw_em1:raw_em1+10].hex(' ')}"
    assert data[raw_em2:raw_em2+10] == bytes.fromhex("48 85 c9 74 49 e8 a4 b5 ff ff"), \
        f"Unexpected bytes at EnterMainMenu #2: {data[raw_em2:raw_em2+10].hex(' ')}"
    assert all(b == 0 for b in data[raw_cave:raw_cave+0x60]), \
        "Code cave at 0x2bdffae80 is not empty"

    # Build hardened IsActive code cave (Win64 ABI 16-byte aligned + 32-byte shadow space)
    cave = bytearray()
    cur_va = lambda: va_cave + len(cave)

    # cmpq %rax, (%rbx)  -> verify obj->klass == g_GameObjectClass
    cave += b"\x48\x39\x03"
    # jne va_isactive_false
    cave += b"\x0f\x85" + rel32(cur_va() + 6, va_isactive_false)

    # Save %rax (g_GameObjectClass) and %rdx (g_get_activeInHierarchy); stack stays 16B aligned
    cave += b"\x50"              # pushq %rax
    cave += b"\x52"              # pushq %rdx
    cave += b"\x48\x83\xec\x20"  # subq $0x20, %rsp (Win64 shadow space)

    # IsBadReadPtr(obj->m_CachedPtr, 0x18)
    cave += b"\x48\x8b\x4b\x10"  # movq 0x10(%rbx), %rcx
    cave += b"\xba\x18\x00\x00\x00"  # movl $0x18, %edx
    cave += b"\xff\x15" + rel32(cur_va() + 6, va_iat_isbadreadptr)

    cave += b"\x48\x83\xc4\x20"  # addq $0x20, %rsp
    cave += b"\x5a"              # popq %rdx
    cave += b"\x85\xc0"          # testl %eax, %eax
    cave += b"\x58"              # popq %rax (preserves ZF)
    # jne va_isactive_false
    cave += b"\x0f\x85" + rel32(cur_va() + 6, va_isactive_false)

    # Original instructions at 0x2bde92ab1
    cave += b"\x48\x89\xd1"      # movq %rdx, %rcx
    cave += b"\x48\x85\xd2"      # testq %rdx, %rdx
    cave += b"\x0f\x84" + rel32(cur_va() + 6, va_isactive_resolve_method)
    cave += b"\xe9" + rel32(cur_va() + 5, va_isactive_resume)

    assert len(cave) <= 0x60, f"Cave too large: {len(cave)}"

    # Write cave
    data[raw_cave:raw_cave+len(cave)] = cave

    # Update .text VirtualSize to cover cave
    new_vsize = max(vsize, (va_cave - text_va) + len(cave))
    struct.pack_into("<I", data, sec_hdr_off + 8, new_vsize)

    # Patch 1 & 2: EnterMainMenu #1 and #2 -> always clear g_dailyButtonGo
    data[raw_em1 + 3] = 0xEB  # je -> jmp
    data[raw_em2 + 3] = 0xEB  # je -> jmp

    # Patch 3: IsActive -> jump to hardened cave
    hook_patch = b"\xe9" + rel32(va_isactive_hook + 5, va_cave) + b"\x90\x90\x90"
    assert len(hook_patch) == 8
    data[raw_hook:raw_hook+8] = hook_patch

    open(path, "wb").write(data)
    h = hashlib.sha256(data).hexdigest()
    print(f"Patched {path} cleanly (cave={len(cave)}B, .text VSize=0x{new_vsize:x}, sha256={h[:16]}...)")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <path/to/version.dll>")
        sys.exit(1)
    patch_version_dll(sys.argv[1])
