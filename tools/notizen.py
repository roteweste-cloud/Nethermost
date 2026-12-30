"""Text der Veroeffentlichung: oberster Abschnitt aus CHANGELOG.md plus Hinweise. Das Spiel zeigt davon alles vor "## Herunterladen"."""
import re, sys
sys.stdout.reconfigure(encoding="utf-8", newline="\n")
version = re.search(r'config/version="(.+?)"', open("project.godot", encoding="utf-8").read())[1]
for q in re.findall(r'(?:file|product)_version="(.+?)"', open("export_presets.cfg", encoding="utf-8").read()):
    if q != version + ".0": sys.exit("export_presets.cfg nennt Version " + q)
def oben(datei):      # oberster Abschnitt, muss die aktuelle Version sein
    t = open(datei, encoding="utf-8").read().split("\n## ")[1].strip()
    if not t.startswith(version + " "): sys.exit(datei + " beginnt nicht mit Version " + version)
    return t
neu = open("CHANGELOG.md", encoding="utf-8").read().split("\n## ")[1].strip()
if not neu.startswith(version + " "): sys.exit("CHANGELOG.md beginnt nicht mit Version " + version)
for t in open("CHANGELOG.md", encoding="utf-8").read().split("\n## ")[1:]:
    g = None
    for l in t.split("\n"):
        if re.fullmatch(r"\*\*(Neu|Verbessert|Angepasst|Behoben)\*\*", l): g = l
        elif l.startswith("- ") and g is None: sys.exit("CHANGELOG.md, " + t.split("\n")[0] + ": Punkt ohne Gruppe: " + l[:60])
print("## " + neu + """

## Herunterladen
| Gerät | Paket |
|---|---|
| Steam Deck | `Nethermost-SteamDeck.tar.gz` |
| Windows mit Snapdragon (ARM64) | `Nethermost-Windows-ARM64.zip` |
| Windows mit Intel oder AMD | `Nethermost-Windows-x64.zip` |

Wer das Spiel schon hat, aktualisiert es im Titelbild unter „Neuigkeiten“.

**Windows:** ZIP mit Rechtsklick → „Alle extrahieren“ entpacken und `Nethermost.exe` starten. Das Spiel ist nicht signiert, Windows kann beim ersten Start warnen: „Weitere Informationen“ → „Trotzdem ausführen“.

Einrichtung auf dem Steam Deck und Steuerung stehen in der [Anleitung](https://github.com/roteweste-cloud/Nethermost/blob/main/ANLEITUNG.md).""")
# Fuer die anderen Sprachen: auf GitHub unsichtbar, das Spiel sucht sich seine heraus (kern/update.gd)
for s in ["en", "zh", "ru", "es", "pt"]: print("\n<!-- notizen:" + s + "\n## " + oben("CHANGELOG." + s + ".md") + "\n-->")
