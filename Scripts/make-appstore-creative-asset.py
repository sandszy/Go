#!/usr/bin/env python3
"""做 App Store 的创意素材（产品页头图 / 搜索结果通用图）。

Apple 规格：16:9，5244×2950，PNG，不能有透明通道。
关键内容要放在安全区 1402×962（x=1921, y=660）里；
其余画面会被不同位置裁切。

用法：
    Scripts/make-appstore-creative-asset.py [输出文件]
"""

import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

W, H = 5244, 2950
SAFE = (1921, 660, 1402, 962)
TITLE = (51, 37, 26)
ACCENT = (176, 91, 42)
SECONDARY = (107, 81, 51)
FONT = "/System/Library/Fonts/Hiragino Sans GB.ttc"
ICON = Path("DengDengGo/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")
OUT = Path("docs/AppStore素材/头图-5244x2950.png")


def gradient():
    img = Image.new("RGB", (W, H))
    top, bottom = (252, 248, 240), (233, 220, 198)
    draw = ImageDraw.Draw(img)
    for y in range(H):
        t = y / (H - 1)
        color = tuple(round(a + (b - a) * t) for a, b in zip(top, bottom))
        draw.line([(0, y), (W, y)], fill=color)
    return img


def draw_board(draw, x, y, size, alpha):
    margin = size * 0.075
    draw.rounded_rectangle(
        [x, y, x + size, y + size], radius=size * 0.03,
        fill=(196, 152, 96, alpha), outline=(120, 88, 50, alpha), width=6
    )
    span = size - 2 * margin
    for i in range(19):
        px = x + margin + i * span / 18
        py = y + margin + i * span / 18
        draw.line([(px, y + margin), (px, y + size - margin)], fill=(90, 64, 38, alpha), width=3)
        draw.line([(x + margin, py), (x + size - margin, py)], fill=(90, 64, 38, alpha), width=3)


def centered(draw, text, font, y, fill):
    box = draw.textbbox((0, 0), text, font=font)
    x = (W - (box[2] - box[0])) / 2
    draw.text((x, y), text, font=font, fill=fill)


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else OUT
    image = gradient().convert("RGBA")

    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    draw_board(draw, 3420, 320, 1600, 70)
    draw_board(draw, 260, 1900, 1250, 36)
    image = Image.alpha_composite(image, overlay)

    icon = Image.open(ICON).convert("RGB").resize((240, 240), Image.LANCZOS)
    mask = Image.new("L", (240, 240), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 239, 239], 52, fill=255)
    image.paste(icon, ((W - 240) // 2, 700), mask)

    draw = ImageDraw.Draw(image)
    title_font = ImageFont.truetype(FONT, 180, index=1)
    tagline_font = ImageFont.truetype(FONT, 62, index=1)
    note_font = ImageFont.truetype(FONT, 46, index=1)
    centered(draw, "登登围棋", title_font, 1000, TITLE)
    centered(draw, "拍作业 · AI 打分 · 陪孩子下棋", tagline_font, 1240, ACCENT)
    centered(draw, "本机运行 · 不联网 · 不收集数据", note_font, 1350, SECONDARY)

    out.parent.mkdir(parents=True, exist_ok=True)
    image.convert("RGB").save(out, format="PNG")
    print(f"{out}  {image.width}x{image.height}")


if __name__ == "__main__":
    main()
