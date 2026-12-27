"""Stellt die Stilprobe als zwei Tafeln zusammen, je Variante eine: python tools/bilder/uebersicht.py"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
W = Path(__file__).resolve().parents[2]; Q = W / "art_raw/gemini/stilprobe"; F = str(W / "kunst/schrift/GrenzeGotisch.ttf")
def tafel(v, titel):
    t = Image.new("RGB", (1920, 1287), (9, 13, 18)); d = ImageDraw.Draw(t); d.text((40, 18), titel, font=ImageFont.truetype(F, 64), fill=(245, 184, 92))
    def rein(n, x, y, b, h):
        im = Image.open(Q / f"{n}_{v}.jpeg").convert("RGB"); s = max(b / im.width, h / im.height); im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        l, o = (im.width - b) // 2, (im.height - h) // 2; t.paste(im.crop((l, o, l + b, o + h)), (x, y))
    rein("marthe", 40, 110, 540, 720); rein("gegner", 600, 110, 720, 720); rein("grubenplan", 1340, 110, 540, 720)
    rein("hintergrund", 40, 850, 635, 397); rein("kaue", 695, 850, 635, 397); rein("karte", 1350, 850, 530, 397)
    t.save(Q / f"tafel_{v}.jpg", quality=90)
tafel("a", "Variante A: ruhig und malerisch"); tafel("b", "Variante B: kantig und kontrastreich")
