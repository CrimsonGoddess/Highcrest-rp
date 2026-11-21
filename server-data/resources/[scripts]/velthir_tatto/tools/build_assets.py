#!/usr/bin/env python3
"""
velthir_tatto - asset uretici
=============================

Ozel (custom) dovmelerin ped uzerinde gorunmesi icin iki sey gerekir:

1) stream/vtink_<slot>_<zone>.ytd
   Her slot + bolge icin icinde tek bir kucuk (64x64, DXT5, tamamen saydam)
   doku bulunan texture dictionary. Bu doku oyunda calisma aninda
   AddReplaceTexture ile 512x512 runtime dokuyla degistirilir.

2) data/velthir_ink_overlays.xml
   PED_OVERLAY_FILE olarak yuklenen PedDecorationCollection. Her slot x bolge x
   cinsiyet icin bir dekorasyon (tattoo) tanimlar; her dekorasyon yukaridaki
   ytd icindeki dokuyu gosterir.

Kullanim:
    python3 tools/build_assets.py            # varsayilan 64 slot
    python3 tools/build_assets.py --slots 32

Slot sayisini degistirirsen shared/config.lua icindeki Config.Ink.Slots
degerini de ayni yap ve oyunculara reconnect attir (overlay XML sadece
baglanirken yuklenir).
"""
import argparse
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

COLLECTION = "velthir_ink"
TXD_FMT = "vtink_{slot:02d}_{zone}"      # ytd / txd adi
TEX_FMT = "vt{slot:02d}_{zone}"          # ytd icindeki doku adi
ITEM_FMT = "vtink_{slot:02d}_{zone}_{g}"  # dekorasyon (overlay) adi

# zone anahtari -> (GTA zone enum, erkek scale, kadin scale)
# scale: dekorasyonun bolge UV alanini ne kadar kaplayacagi. 512x512 tuvalin
# tum bolgeye yayilmasi icin secilmis degerler.
ZONES = {
    "torso":    ("ZONE_TORSO",     (0.600000, 0.5), (0.545455, 0.5)),
    "head":     ("ZONE_HEAD",      (0.600000, 0.5), (0.600000, 0.5)),
    "leftarm":  ("ZONE_LEFT_ARM",  (0.150000, 0.5), (0.150000, 0.5)),
    "rightarm": ("ZONE_RIGHT_ARM", (0.150000, 0.5), (0.150000, 0.5)),
    "leftleg":  ("ZONE_LEFT_LEG",  (0.200000, 0.5), (0.200000, 0.5)),
    "rightleg": ("ZONE_RIGHT_LEG", (0.200000, 0.5), (0.200000, 0.5)),
}


def joaat(text: str) -> int:
    h = 0
    for c in text.lower().encode("ascii"):
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    h = (h + (h << 15)) & 0xFFFFFFFF
    return h


# ---------------------------------------------------------------------------
# RSC7 (gen8 / legacy) texture dictionary yazicisi
# ---------------------------------------------------------------------------
# Bellek duzeni:
#   system segmenti  : 0x50000000 sanal adres, 0x2000 bayt
#   graphics segmenti: 0x60000000 sanal adres, 0x10000 bayt (piksel verisi)
SYS_BASE = 0x50000000
GFX_BASE = 0x60000000
SYS_SIZE = 0x2000
GFX_SIZE = 0x10000
SYS_FLAGS = 0x00020000   # 1 adet 0x2000'lik system sayfasi
GFX_FLAGS = 0xD0000020   # 1 adet 0x10000'lik graphics sayfasi
VFT_DICT = 0x140573510   # pgDictionary<grcTexture> vtable
VFT_TEX = 0x140619668    # grcTexturePC vtable

TEX_W = 64
TEX_H = 64
TEX_MIPS = 5             # 64,32,16,8,4


class Writer:
    def __init__(self, size):
        self.buf = bytearray(size)

    def u8(self, off, v):
        struct.pack_into("<B", self.buf, off, v)

    def u16(self, off, v):
        struct.pack_into("<H", self.buf, off, v)

    def u32(self, off, v):
        struct.pack_into("<I", self.buf, off, v)

    def u64(self, off, v):
        struct.pack_into("<Q", self.buf, off, v)

    def raw(self, off, data):
        self.buf[off:off + len(data)] = data


def build_ytd(tex_name: str) -> bytes:
    if len(tex_name) >= 0x1F:
        raise ValueError("doku adi cok uzun: " + tex_name)

    OFF_DICT = 0x000
    OFF_TEX = 0x040
    OFF_NAME = 0x0F0
    OFF_HASHES = 0x110
    OFF_PTRS = 0x120

    w = Writer(SYS_SIZE + GFX_SIZE)

    # --- pgDictionary --------------------------------------------------------
    w.u64(OFF_DICT + 0x00, VFT_DICT)
    w.u64(OFF_DICT + 0x08, SYS_BASE + 0xD0)       # page map
    w.u64(OFF_DICT + 0x10, 0)                      # parent
    w.u32(OFF_DICT + 0x18, 1)                      # usage count
    w.u64(OFF_DICT + 0x20, SYS_BASE + OFF_HASHES)  # hash dizisi
    w.u16(OFF_DICT + 0x28, 1)
    w.u16(OFF_DICT + 0x2A, 1)
    w.u64(OFF_DICT + 0x30, SYS_BASE + OFF_PTRS)    # texture pointer dizisi
    w.u16(OFF_DICT + 0x38, 1)
    w.u16(OFF_DICT + 0x3A, 1)

    # --- grcTexture ----------------------------------------------------------
    t = OFF_TEX
    w.u64(t + 0x00, VFT_TEX)
    w.u64(t + 0x28, SYS_BASE + OFF_NAME)           # isim pointer
    w.u32(t + 0x30, 0x00800001)                    # ref count / flags
    w.u32(t + 0x40, 0x2000A014)                    # usage / extra flags
    w.u16(t + 0x50, TEX_W)
    w.u16(t + 0x52, TEX_H)
    w.u16(t + 0x54, 1)                             # depth
    w.u16(t + 0x56, TEX_W)                         # stride (DXT5: w*16/4)
    w.raw(t + 0x58, b"DXT5")
    w.u8(t + 0x5C, 0)
    w.u8(t + 0x5D, TEX_MIPS)
    w.u64(t + 0x70, GFX_BASE)                      # piksel verisi
    w.u8(t + 0x98, 1)
    w.u8(t + 0x99, 1)

    # --- isim / hash / pointer ----------------------------------------------
    w.raw(OFF_NAME, tex_name.encode("ascii") + b"\x00")
    w.u32(OFF_HASHES, joaat(tex_name))
    w.u64(OFF_PTRS, SYS_BASE + OFF_TEX)

    # graphics segmenti sifir: DXT5 alpha0 = alpha1 = 0 -> tamamen saydam

    comp = zlib.compressobj(9, zlib.DEFLATED, -15)
    body = comp.compress(bytes(w.buf)) + comp.flush()
    header = struct.pack("<4sIII", b"RSC7", 13, SYS_FLAGS, GFX_FLAGS)
    return header + body


def build_xml(slots: int) -> str:
    out = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        "<PedDecorationCollection>",
        '  <bRequiredForSync value="true" />',
        f"  <nameHash>{COLLECTION}</nameHash>",
        "  <presets>",
    ]
    for slot in range(1, slots + 1):
        for zone, (enum, male, female) in ZONES.items():
            for g, gender, sc in (("m", "GENDER_MALE", male), ("f", "GENDER_FEMALE", female)):
                out += [
                    "    <Item>",
                    '      <uvPos x="0.500000" y="0.500000" />',
                    f'      <scale x="{sc[0]:.6f}" y="{sc[1]:.6f}" />',
                    '      <rotation value="0.000000" />',
                    f"      <nameHash>{ITEM_FMT.format(slot=slot, zone=zone, g=g)}</nameHash>",
                    f"      <txdHash>{TXD_FMT.format(slot=slot, zone=zone)}</txdHash>",
                    f"      <txtHash>{TEX_FMT.format(slot=slot, zone=zone)}</txtHash>",
                    f"      <zone>{enum}</zone>",
                    "      <type>TYPE_TATTOO</type>",
                    "      <faction>FM</faction>",
                    "      <garment>All</garment>",
                    f"      <gender>{gender}</gender>",
                    "      <award />",
                    "      <awardLevel />",
                    "    </Item>",
                ]
    out += ["  </presets>", "</PedDecorationCollection>", ""]
    return "\n".join(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--slots", type=int, default=64)
    args = ap.parse_args()
    if not 1 <= args.slots <= 99:
        raise SystemExit("slot sayisi 1-99 arasi olmali")

    stream_dir = os.path.join(ROOT, "stream")
    data_dir = os.path.join(ROOT, "data")
    os.makedirs(stream_dir, exist_ok=True)
    os.makedirs(data_dir, exist_ok=True)

    for f in os.listdir(stream_dir):
        if f.startswith("vtink_") and f.endswith(".ytd"):
            os.remove(os.path.join(stream_dir, f))

    count = 0
    for slot in range(1, args.slots + 1):
        for zone in ZONES:
            name = TXD_FMT.format(slot=slot, zone=zone)
            data = build_ytd(TEX_FMT.format(slot=slot, zone=zone))
            with open(os.path.join(stream_dir, name + ".ytd"), "wb") as fh:
                fh.write(data)
            count += 1

    with open(os.path.join(data_dir, "velthir_ink_overlays.xml"), "w", encoding="utf-8") as fh:
        fh.write(build_xml(args.slots))

    print(f"{count} ytd + overlay xml uretildi ({args.slots} slot)")


if __name__ == "__main__":
    main()
