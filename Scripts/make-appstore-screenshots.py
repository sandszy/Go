#!/usr/bin/env python3
"""把 App Store 的原始截图拼成带标题的上架竖图。

输出尺寸跟拍图设备一致（12.9 寸是 2048×2732，13 寸是 2064×2752），
两者都是 App Store 接受的竖屏尺寸。

原始截图由 DengDengGoUITests/AppStoreScreenshotsTests 拍，导出后文件名带
“上架截图-01-拍作业”这样的前缀；脚本按 01/02/03 找文件。

用法：
    Scripts/make-appstore-screenshots.py <原始截图目录> <输出目录> [文件名前缀]
    iPhone 一套用前缀 iPhone-，得到 iPhone-01-拍作业.png 等。
"""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

TITLE_COLOR = (51, 37, 26)
ACCENT = (107, 81, 51)
FONT_PATH = "/System/Library/Fonts/Hiragino Sans GB.ttc"
FONT_INDEX = 1  # W6

CAPTIONS = [
    ("01", "拍作业", "拍下作业\n自动摆成棋盘"),
    ("02", "打分", "每一手都告诉孩子\n亏了几目"),
    ("03", "对弈", "和 AI 下一整盘\n下完一键数子"),
]


def background(size):
    width, height = size
    img = Image.new("RGB", size)
    top, bottom = (251, 247, 239), (238, 228, 208)
    draw = ImageDraw.Draw(img)
    for y in range(height):
        t = y / (height - 1)
        color = tuple(round(a + (b - a) * t) for a, b in zip(top, bottom))
        draw.line([(0, y), (width, y)], fill=color)
    return img


def rounded_card(shot, size, radius):
    shot = shot.convert("RGB").resize(size, Image.LANCZOS)
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=255)
    card = Image.new("RGB", size, (255, 255, 255))
    card.paste(shot, (0, 0), mask)
    return card, mask


def compose(raw: Path, caption: str) -> Image.Image:
    shot = Image.open(raw)
    if shot.width > shot.height:
        # 这套图是竖屏的；拍成横屏时转回来。
        shot = shot.rotate(90, expand=True)
    W, H = shot.size

    band = round(H * 0.176)  # 顶部标题区
    pad = round(W * 0.0273)  # 截图卡片四周留白
    margin = round(W * 0.0469)  # 标题左右留白
    caption_size = round(W * 0.0469)
    small_size = round(W * 0.0254)
    radius = round(W * 0.0176)
    shadow_offset = round(W * 0.0078)
    shadow_blur = round(W * 0.0137)

    area_w = W - 2 * pad
    area_h = H - band - 2 * pad
    scale = min(area_w / shot.width, area_h / shot.height)
    size = (round(shot.width * scale), round(shot.height * scale))
    card, mask = rounded_card(shot, size, radius)

    canvas = background((W, H))
    x = (W - size[0]) // 2
    y = band + pad
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    shadow_shape = Image.new("L", size, 0)
    ImageDraw.Draw(shadow_shape).rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius, fill=120)
    shadow.paste((0, 0, 0, 120), (x, y + shadow_offset), shadow_shape)
    shadow = shadow.filter(ImageFilter.GaussianBlur(shadow_blur))
    canvas.paste(shadow, (0, 0), shadow)

    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype(FONT_PATH, caption_size, index=FONT_INDEX)
    small = ImageFont.truetype(FONT_PATH, small_size, index=FONT_INDEX)
    lines = caption.split("\n")
    line_h = caption_size * 1.3
    start_y = round(band * 0.16)
    for i, line in enumerate(lines):
        draw.text((margin, start_y + i * line_h), line, font=font, fill=TITLE_COLOR)

    name = "登登围棋"
    name_box = draw.textbbox((0, 0), name, font=small)
    draw.text((W - margin - (name_box[2] - name_box[0]), round(band * 0.22)), name, font=small, fill=ACCENT)

    canvas.paste(card, (x, y), mask)
    return canvas


def find_raw(src: Path, number: str, slug: str):
    """xcresulttool 导出时文件按 UUID 命名，真名在 manifest.json 里。"""
    manifest = src / "manifest.json"
    if manifest.exists():
        for entry in json.loads(manifest.read_text(encoding="utf-8")):
            for attachment in entry.get("attachments", []):
                name = attachment.get("suggestedHumanReadableName", "")
                if f"上架截图-{number}-{slug}" in name:
                    path = src / attachment["exportedFileName"]
                    if path.exists():
                        return path
    matches = sorted(src.glob(f"*上架截图-{number}-{slug}*.png"))
    return matches[0] if matches else None


def main():
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    prefix = sys.argv[3] if len(sys.argv) == 4 else ""
    out.mkdir(parents=True, exist_ok=True)
    for number, slug, caption in CAPTIONS:
        raw = find_raw(src, number, slug)
        if raw is None:
            sys.exit(f"没找到 {number}-{slug} 的原始截图：{src}")
        image = compose(raw, caption)
        target = out / f"{prefix}{number}-{slug}.png"
        image.save(target, format="PNG")
        print(f"{target}  {image.width}x{image.height}")


if __name__ == "__main__":
    main()
