#!/usr/bin/env python3
"""Generate the 1024x1024 app icon (pure PIL; the PNG is not stored in git)."""
import os

OUT = os.path.join(os.path.dirname(__file__), "..", "Sources", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")
SIZE = 1024

def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def main():
    try:
        from PIL import Image, ImageDraw, ImageFont
    except ImportError:
        # Minimal valid PNG fallback: dark background, one cyan rounded bar.
        import struct, zlib
        def chunk(kind, data):
            c = kind + data
            return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c) & 0xffffffff)
        raw = b""
        for y in range(SIZE):
            row = bytearray((10, 18, 32, 255)) * SIZE
            if 380 <= y <= 520:
                for x in range(160, 864):
                    row[x*4:x*4+4] = bytes((24, 184, 200, 255))
            raw += b"\x00" + bytes(row)
        png = (b"\x89PNG\r\n\x1a\n"
               + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0))
               + chunk(b"IDAT", zlib.compress(raw))
               + chunk(b"IEND", b""))
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        with open(OUT, "wb") as f:
            f.write(png)
        print("fallback icon written (Pillow not available)")
        return

    img = Image.new("RGB", (SIZE, SIZE), (10, 18, 32))
    px = img.load()
    top, bottom = (8, 14, 26), (22, 42, 66)
    for y in range(SIZE):
        c = lerp(top, bottom, y / SIZE)
        for x in range(SIZE):
            px[x, y] = c
    d = ImageDraw.Draw(img, "RGBA")
    # cyan wifi bar, purple signal bar, red 5G badge
    d.rounded_rectangle([110, 190, 610, 300], radius=55, fill=(24, 184, 200, 255))
    d.rounded_rectangle([110, 360, 610, 470], radius=55, fill=(150, 110, 230, 255))
    d.rounded_rectangle([640, 190, 914, 470], radius=55, fill=(225, 70, 60, 255))
    # wifi arcs on cyan bar
    for r in (58, 95, 132):
        d.arc([520 - r, 245 - r, 520 + r, 245 + r], start=200, end=340, fill=(255, 255, 255, 235), width=16)
    try:
        font_big = ImageFont.load_default(size=150)
        font_mid = ImageFont.load_default(size=84)
    except TypeError:
        font_big = ImageFont.load_default()
        font_mid = ImageFont.load_default()
    d.text((777, 330), "5G", font=font_big, fill=(255, 255, 255, 255), anchor="mm")
    # N letterform for the signal bar
    d.text((512, 650), "N", font=ImageFont.load_default(size=340), fill=(255, 255, 255, 255), anchor="mm")
    d.text((512, 905), "PocketGate", font=font_mid, fill=(200, 215, 235, 255), anchor="mm")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    img.save(OUT, "PNG")
    print("icon written:", os.path.abspath(OUT))

if __name__ == "__main__":
    main()
