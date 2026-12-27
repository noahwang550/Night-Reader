#!/usr/bin/env python3
"""Generate the 月頁 brand icon set for 夜讀 Night Reader.

Run from the repository root:

    python tool/generate_brand_icon.py

Concept A「月頁」: ink (#1A1612) ground, warm paper open pages and a cinnabar
crescent above the spine. Flat geometric shapes only: no gradients, shadows or
text, so every asset stays a few kilobytes and still reads at 48px.

Outputs:
  assets/app-icon.png                                  1024 legacy/master
  assets/app_icon/ic_foreground.png                    1024 adaptive foreground
  android/app/src/main/res/drawable-*/ic_launcher_foreground.png
  android/app/src/main/res/drawable-*/ic_launcher_monochrome.png
  android/app/src/main/res/mipmap-*/ic_launcher.png     legacy launcher
  ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png   all Contents.json sizes
  assets/ui/app_icon.webp                               in-app About icon
  website/app-icon.png                                  social/favicon
  website/icon.webp                                     website download card
"""

from __future__ import annotations

import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

INK = (0x1A, 0x16, 0x12, 255)
PAPER = (0xFA, 0xF5, 0xE9, 255)
PAPER_SHADE = (0xF4, 0xEF, 0xE3, 255)
PAPER_EDGE = (0xDC, 0xD2, 0xBD, 255)
CINNABAR = (0xD6, 0x7B, 0x6E, 255)
WHITE = (255, 255, 255, 255)

SUPERSAMPLE = 4


def cubic(p0, p1, p2, p3, steps=24):
    """Sample a cubic Bezier curve."""
    points = []
    for i in range(steps + 1):
        t = i / steps
        u = 1 - t
        x = (
            u * u * u * p0[0]
            + 3 * u * u * t * p1[0]
            + 3 * u * t * t * p2[0]
            + t * t * t * p3[0]
        )
        y = (
            u * u * u * p0[1]
            + 3 * u * u * t * p1[1]
            + 3 * u * t * t * p2[1]
            + t * t * t * p3[1]
        )
        points.append((x, y))
    return points


def mirror(points, axis=512.0):
    return [(2 * axis - x, y) for x, y in points]


def left_page_points():
    points = []
    # Spine top -> outer top, with a gentle open-book curve.
    points += cubic((504, 512), (440, 472), (344, 464), (268, 492))
    # Outer edge, slightly tapered.
    points += cubic((268, 492), (256, 560), (246, 640), (238, 712))
    # Outer bottom -> spine bottom, curved like a page.
    points += cubic((238, 712), (330, 700), (430, 712), (504, 744))
    # Close up the spine.
    points.append((504, 512))
    return points


def render_master(*, foreground: bool, monochrome: bool = False) -> Image.Image:
    """Render a 1024 master.

    `foreground=True` leaves the ink ground transparent and keeps the emblem
    inside Android's adaptive safe zone (60% of the 108dp canvas).
    """
    size = 1024 * SUPERSAMPLE
    scale = size / 1024.0
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0) if foreground else INK)

    # Adaptive foreground artwork is slightly smaller so it sits in the safe
    # zone; legacy / iOS art fills the square a little more confidently.
    emblem_scale = 0.60 if foreground else 0.68
    # Emblem bounding box in 1024 space: x 230..794, y 242..800.
    ex0, ey0, ex1, ey1 = 230.0, 242.0, 794.0, 800.0
    ecx, ecy = (ex0 + ex1) / 2, (ey0 + ey1) / 2
    factor = emblem_scale * 1024.0 / (ex1 - ex0)

    def em(x, y):
        return (
            ((x - ecx) * factor + 512.0) * scale,
            ((y - ecy) * factor + 512.0) * scale,
        )

    def em_points(points):
        return [em(x, y) for x, y in points]

    if monochrome:
        page_color = WHITE
        shade_color = WHITE
        edge_color = None
        moon_color = WHITE
    else:
        page_color = PAPER
        shade_color = PAPER_SHADE
        edge_color = PAPER_EDGE
        moon_color = CINNABAR

    draw = ImageDraw.Draw(canvas)
    left = left_page_points()
    right = mirror(left)
    if edge_color is not None:
        # A thin paper edge under the pages gives the open book a little weight
        # without adding a shadow.
        for pts in (left, right):
            shifted = [(x, min(y + 14, 812)) for x, y in pts]
            draw.polygon(em_points(shifted), fill=edge_color)
    draw.polygon(em_points(right), fill=page_color)
    draw.polygon(em_points(left), fill=shade_color)

    # Draw the moon at its emblem-space position using the same transform.
    mx, my = em(512, 344)
    moon_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw_moon = ImageDraw.Draw(moon_layer)
    outer_r = 96 * factor * scale
    inner_r = 80 * factor * scale
    draw_moon.ellipse(
        (mx - outer_r, my - outer_r, mx + outer_r, my + outer_r), fill=moon_color
    )
    cut_x, cut_y = em(552, 310)
    cut = Image.new("L", (size, size), 0)
    ImageDraw.Draw(cut).ellipse(
        (cut_x - inner_r, cut_y - inner_r, cut_x + inner_r, cut_y + inner_r),
        fill=255,
    )
    alpha = moon_layer.getchannel("A")
    alpha.paste(0, mask=cut)
    moon_layer.putalpha(alpha)
    canvas.alpha_composite(moon_layer)

    return canvas.resize((1024, 1024), Image.Resampling.LANCZOS)


def downscale(image: Image.Image, size: int, *, opaque: bool = False) -> Image.Image:
    out = image.resize((size, size), Image.Resampling.LANCZOS)
    if opaque:
        ground = Image.new("RGBA", out.size, INK)
        ground.alpha_composite(out)
        return ground.convert("RGB")
    return out


def save_png(image: Image.Image, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path, format="PNG", optimize=True)


def save_webp(image: Image.Image, path: Path, size: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    out = downscale(image, size, opaque=True)
    out.save(path, format="WEBP", quality=90, method=6)


def main() -> None:
    full = render_master(foreground=False)
    foreground = render_master(foreground=True)
    monochrome = render_master(foreground=True, monochrome=True)

    # Master and in-app assets.
    save_png(full, ROOT / "assets/app-icon.png")
    save_png(foreground, ROOT / "assets/app_icon/ic_foreground.png")
    save_webp(full, ROOT / "assets/ui/app_icon.webp", 256)
    save_png(downscale(full, 512, opaque=True), ROOT / "website/app-icon.png")
    save_webp(full, ROOT / "website/icon.webp", 192)

    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    res = ROOT / "android/app/src/main/res"
    for name, factor in densities.items():
        dpi = int(48 * factor)
        save_png(
            downscale(full, dpi, opaque=True),
            res / f"mipmap-{name}/ic_launcher.png",
        )
        fg_dpi = int(108 * factor)
        save_png(
            downscale(foreground, fg_dpi),
            res / f"drawable-{name}/ic_launcher_foreground.png",
        )
        save_png(
            downscale(monochrome, fg_dpi),
            res / f"drawable-{name}/ic_launcher_monochrome.png",
        )

    # iOS AppIcon set from Contents.json.
    icon_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    contents = json.loads((icon_dir / "Contents.json").read_text(encoding="utf-8"))
    for entry in contents["images"]:
        filename = entry.get("filename")
        if not filename:
            continue
        width, height = entry["size"].split("x")
        scale = int(entry["scale"].rstrip("x"))
        px = int(round(float(width) * scale))
        save_png(downscale(full, px, opaque=True), icon_dir / filename)


if __name__ == "__main__":
    main()
