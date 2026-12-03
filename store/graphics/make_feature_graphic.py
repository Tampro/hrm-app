"""Google Play feature graphic (1024x500) per language, from the app icon and
real app screenshots. Run from the repo root after the store screenshots:
    python -I store/graphics/make_feature_graphic.py
Needs Pillow and Windows Segoe UI fonts (Malgun Gothic for Korean)."""
import pathlib

from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
TOP, BOT = (126, 87, 194), (69, 39, 160)
TEXT = {
    "vi": ("Chấm công, nghỉ phép,", "phiếu lương trên điện thoại"),
    "en": ("Attendance, leave and", "payslips on your phone"),
    "ko": ("출퇴근, 휴가, 급여 명세서를", "휴대폰에서 간편하게"),
}


def font(lang: str, size: int, bold: bool = True):
    name = "malgunbd.ttf" if lang == "ko" else ("segoeuib.ttf" if bold else "segoeui.ttf")
    return ImageFont.truetype(f"C:/Windows/Fonts/{name}", size)


def make(lang: str) -> None:
    W, H = 1024, 500
    im = Image.new("RGB", (W, H))
    d = ImageDraw.Draw(im)
    for x in range(W):
        t = x / (W - 1)
        d.line([(x, 0), (x, H)], fill=tuple(int(a + (b - a) * t) for a, b in zip(TOP, BOT)))
    icon = Image.open(ROOT / "assets/branding/icon.png").convert("RGBA").resize((120, 120), Image.LANCZOS)
    mask = Image.new("L", icon.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, 119, 119], radius=26, fill=255)
    im.paste(icon, (60, 70), mask)
    d.text((60, 215), "T-ERP", font=font("en", 64), fill="white")
    l1, l2 = TEXT[lang]
    d.text((60, 310), l1, font=font(lang, 34), fill="white")
    d.text((60, 356), l2, font=font(lang, 34), fill="white")
    shot = ROOT / f"store/screenshots/{lang}/01_home.png"
    if shot.exists():
        phone = Image.open(shot).convert("RGB")
        phone = phone.crop((0, 0, phone.width, int(phone.width * 1.55))).resize((300, 465), Image.LANCZOS)
        frame = Image.new("RGB", (316, 481), (30, 20, 60))
        frame.paste(phone, (8, 8))
        fm = Image.new("L", frame.size, 0)
        ImageDraw.Draw(fm).rounded_rectangle([0, 0, 315, 480], radius=28, fill=255)
        im.paste(frame, (650, 40), fm)
    out = ROOT / f"store/graphics/feature_graphic_{lang}.png"
    im.save(out)
    print(out)


for lang in TEXT:
    make(lang)
