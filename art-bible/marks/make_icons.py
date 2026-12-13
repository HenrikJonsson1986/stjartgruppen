"""Turns the Battle Marks paintings (comfy_icons.py output) into Stjartgruppen's TGA icons.

For each <name>.png in the source folder: remove the black background (rembg), crop to the
medallion, pad to a square and save a 128x128 32-bit uncompressed, bottom-up TGA named mark-<name>.tga.
See art-bible/MARKS.md.

Usage (from art-bible/marks): python -I make_icons.py ../../Stjartgruppen/Media --from ../source/marks [preview.png]
"""
import sys
from pathlib import Path

from PIL import Image
from rembg import new_session, remove

OUT = 128
PAD = 0.02  # empty border around the medallion, as a share of the size


def cut_out(path, session):
    im = Image.open(path).convert("RGB")
    rgba = remove(im, session=session)
    box = rgba.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    rgba = rgba.crop(box)
    side = int(max(rgba.size) * (1 + 2 * PAD))
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    square.paste(rgba, ((side - rgba.width) // 2, (side - rgba.height) // 2))
    return square.resize((OUT, OUT), Image.LANCZOS)


def main():
    args = sys.argv[1:]
    i = args.index("--from")
    src = Path(args[i + 1])
    del args[i:i + 2]
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    session = new_session("u2net")
    icons = []
    for path in sorted(src.glob("*.png")):
        icon = cut_out(path, session)
        icon.save(out / f"mark-{path.stem}.tga", orientation=-1)  # bottom-up, the classic TGA layout
        icons.append(icon)
        print("wrote", f"mark-{path.stem}.tga")
    if len(args) > 1 and icons:
        # Preview on a dark grey background: each icon at 128, 32 and 24 px.
        sheet = Image.new("RGBA", (len(icons) * 140, 190), (45, 45, 45, 255))
        for n, icon in enumerate(icons):
            for size, (x, y) in ((128, (6, 6)), (32, (30, 148)), (24, (80, 152))):
                small = icon.resize((size, size), Image.LANCZOS)
                sheet.paste(small, (n * 140 + x, y), small)
        sheet.save(args[1])


if __name__ == "__main__":
    main()
