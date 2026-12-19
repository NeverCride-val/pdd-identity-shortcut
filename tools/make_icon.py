#!/usr/bin/env python3
"""生成 App 图标：橙色底 + 白色「码」字。

输出：
  res/mipmap-*/ic_launcher.png            传统图标（API < 26 用）
  res/drawable-xxxhdpi/ic_launcher_fg.png  自适应图标前景（API 26+）
"""
from PIL import Image, ImageDraw, ImageFont
import os, glob

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORANGE = (255, 80, 0, 255)
WHITE = (255, 255, 255, 255)

FONT_CANDIDATES = [
    ("/system/fonts/NotoSansCJK-Bold.ttc", 0),
    ("/system/fonts/NotoSansCJK-Regular.ttc", 0),
]


def load_font(size):
    for path, idx in FONT_CANDIDATES:
        if os.path.exists(path):
            try:
                return ImageFont.truetype(path, size, index=idx)
            except Exception:
                continue
    return ImageFont.load_default()


def draw_glyph(img, box_size, scale=0.60):
    """在 img 中心画白色「码」字。"""
    d = ImageDraw.Draw(img)
    font = load_font(int(box_size * scale))
    d.text((box_size / 2, box_size / 2), "码", font=font, fill=WHITE, anchor="mm")


def rounded_icon(size):
    """传统图标：圆角橙底 + 白字。"""
    s = size * 4  # 超采样
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    radius = int(s * 0.22)
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=radius, fill=ORANGE)
    draw_glyph(img, s, 0.70)
    return img.resize((size, size), Image.LANCZOS)


def adaptive_foreground(size=432):
    """自适应前景：透明底 + 白字（安全区内）。"""
    s = size * 2
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    draw_glyph(img, s, 0.52)  # 安全区约 66/108，取 0.46 更保守
    return img.resize((size, size), Image.LANCZOS)


def main():
    for dens in ["mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"]:
        os.makedirs(f"{BASE}/res/mipmap-{dens}", exist_ok=True)

    for dens, px in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)]:
        p = f"{BASE}/res/mipmap-{dens}/ic_launcher.png"
        rounded_icon(px).save(p)
        print("wrote", p)

    os.makedirs(f"{BASE}/res/drawable-xxxhdpi", exist_ok=True)
    p = f"{BASE}/res/drawable-xxxhdpi/ic_launcher_fg.png"
    adaptive_foreground(432).save(p)
    print("wrote", p)


if __name__ == "__main__":
    main()
