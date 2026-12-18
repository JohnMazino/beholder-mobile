#!/usr/bin/env python3
"""Generate Beholder launcher icons from assets/icon/logo.png."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets" / "icon" / "logo.png"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
IOS = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"

BG = (0, 0, 0)


def load_source():
    im = Image.open(SOURCE).convert("RGB")
    if im.size != (1024, 1024):
        raise SystemExit(f"expected 1024x1024 source, got {im.size}")
    return im


def content_bbox(im):
    # The source is white line art on black; bbox of non-black pixels.
    gray = im.convert("L")
    return gray.getbbox()


def legacy_master(im):
    """Opaque square icon: black background, logo ~80% of the width."""
    x0, y0, x1, y1 = content_bbox(im)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    side = 800
    left = round(cx - side / 2)
    top = round(cy - side / 2)
    crop = im.crop((left, top, left + side, top + side))
    return crop.resize((1024, 1024), Image.LANCZOS)


def foreground_master(im):
    """White line art on transparency, inside the adaptive safe zone."""
    x0, y0, x1, y1 = content_bbox(im)
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    # The 1024 canvas is scaled to 400px: art becomes ~250x216px,
    # which fits the 264px (66dp) adaptive-icon safe zone on 432px.
    art = Image.new("RGBA", im.size, (255, 255, 255, 0))
    gray = im.convert("L")
    art.putalpha(gray)
    art = art.resize((400, 400), Image.LANCZOS)
    out = Image.new("RGBA", (432, 432), (255, 255, 255, 0))
    left = round(216 - cx * (400 / 1024))
    top = round(216 - cy * (400 / 1024))
    out.alpha_composite(art, (left, top))
    return out


def generate_android(im):
    legacy = legacy_master(im)
    foreground = foreground_master(im)
    density = {
        "mdpi": 1.0,
        "hdpi": 1.5,
        "xhdpi": 2.0,
        "xxhdpi": 3.0,
        "xxxhdpi": 4.0,
    }
    for name, scale in density.items():
        folder = RES / f"mipmap-{name}"
        folder.mkdir(parents=True, exist_ok=True)
        size = round(48 * scale)
        legacy.resize((size, size), Image.LANCZOS).convert("RGB").save(
            folder / "ic_launcher.png", optimize=True
        )
        fg_size = round(108 * scale)
        foreground.resize((fg_size, fg_size), Image.LANCZOS).save(
            folder / "ic_launcher_foreground.png", optimize=True
        )

    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '</adaptive-icon>\n'
    )
    values = RES / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<resources>\n'
        '    <color name="ic_launcher_background">#000000</color>\n'
        '</resources>\n'
    )
    # Google Play listing icon: 512x512, opaque PNG.
    out_dir = ROOT / "assets" / "icon"
    legacy.resize((512, 512), Image.LANCZOS).convert("RGB").save(
        out_dir / "play_store_512.png", optimize=True
    )
    legacy.save(out_dir / "icon_1024.png", optimize=True)
    foreground.save(out_dir / "adaptive_foreground_432.png", optimize=True)


def generate_ios(im):
    master = legacy_master(im)
    sizes = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for filename, size in sizes.items():
        master.resize((size, size), Image.LANCZOS).convert("RGB").save(
            IOS / filename, optimize=True
        )


def main():
    im = load_source()
    generate_android(im)
    generate_ios(im)
    print("Generated Android, iOS and store icons from", SOURCE)


if __name__ == "__main__":
    main()
