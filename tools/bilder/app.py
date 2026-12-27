"""App-Zeichen aus art_raw/gemini/welt/zeichen_app: kunst/app.png (512) und kunst/app.ico fuer Windows, Ecken abgeschnitten wie die Tafeln im Spiel."""
from pathlib import Path
from PIL import Image, ImageDraw
W = Path(__file__).resolve().parents[2]; q = next((W / "art_raw/gemini/welt").glob("zeichen_app.*")); b = Image.open(q).convert("RGB"); g = b.width
b = b.crop((round(g * .13), round(g * .03), round(g * .87), round(g * .77))).resize((2048, 2048), Image.LANCZOS)
m = Image.new("L", (2048, 2048), 0); e = 330; p = [(e, 0), (2048 - e, 0), (2048, e), (2048, 2048 - e), (2048 - e, 2048), (e, 2048), (0, 2048 - e), (0, e)]; ImageDraw.Draw(m).polygon(p, fill=255)
z = ImageDraw.Draw(b); z.line(p + p[:2], fill=(242, 184, 75), width=64, joint="curve"); b.putalpha(m); b = b.resize((512, 512), Image.LANCZOS); b.save(W / "kunst/app.png"); b.save(W / "kunst/app.ico", sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
