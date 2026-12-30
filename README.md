# Nethermost

Ein düsteres Deckbau-Roguelike fürs Steam Deck und für Windows. Die Hauerin Marthe Kolk, der Köhler Jost Aschenbrenner, die Markscheiderin Hedwig Lot und der Vogelwart Pirmin Zeisig steigen in die Zeche Hollern hinab. Unter der letzten Sohle ist noch eine, und darunter wieder eine.

![Titelbild von Nethermost](docs/titel.jpg)

## Herunterladen
Die fertigen Pakete liegen unter **[Releases](../../releases/latest)**:

| Gerät | Paket |
|---|---|
| Steam Deck | `Nethermost-SteamDeck.tar.gz` |
| Windows mit Snapdragon (ARM64) | `Nethermost-Windows-ARM64.zip` |
| Windows mit Intel oder AMD | `Nethermost-Windows-x64.zip` |

Entpacken und starten. Danach aktualisiert sich das Spiel auf Knopfdruck selbst. Einrichtung und Steuerung stehen in der [Anleitung](ANLEITUNG.md), was neu ist, im [Changelog](CHANGELOG.md).

## Was drin ist
- Ein Abstieg ohne Ende, der mit jeder Sohle schwerer wird. Nach jedem Wächter entscheidest du: auffahren oder tiefer.
- Vier Gebiete mit 70 Gegnern und Wächtern
- Vier Figuren, die sich ganz verschieden spielen, jede mit drei Adern, die ineinandergreifen, und vier Aspekten mit eigenem Startdeck: Marthe (Risse, Stützen, Staub), Jost (Glut, Meiler, Rauch), Hedwig (Maß, Peilung, Festpunkte) und Pirmin (Schwarm, Lockruf, Käfig)
- 398 Karten, 154 Relikte, 56 Tränke und 61 Funde
- Ein Grubenplan mit Kämpfen, Truhen, Schreinen, Nachtlagern und einem Trödler
- Tiefendruck in 20 Stufen, ein Tages-Abstieg und Saaten zum Teilen
- Nach jedem Abstieg eine Auswertung mit Erfahrung, Rängen und Kisten: 20 Ränge je Figur schalten Karten, Relikte und Tränke frei
- Dauerhafter, sanfter Fortschritt: Geäder, Prägung, Patina und Fährten
- Eine Kaue, die lebt und mit dir wächst: 14 Andenken und die Spuren deiner Figuren
- Ein eigenes Gemälde für jeden der 16 Aspekte
- Eigene Musik für jeden der zwölf Wächter, und je tiefer die Sohle, desto verstimmter klingt der Berg
- 16 legendäre Karten, bei denen die Figur aus dem Rahmen tritt
- Karten, die ihre Begriffe selbst erklären, auf Wunsch abschaltbar
- Das Gesinde des Berges: vier gemalte Wesen, die dir nach jedem Wächter ein Stück ihrer Geschichte erzählen
- Ein gekritzeltes Schichtbuch zum Blättern, mit 60 Zeichnungen und vielen Handschriften
- Controller, Tastatur, Maus und Touch. Sprache: Deutsch

![Marthe, Jost, Hedwig und Pirmin im Kampf](docs/figuren.jpg)

![Die 16 legendären Karten](docs/legendaer.jpg)

| | |
|---|---|
| ![Wer fährt hinab?](docs/wahl.jpg) | ![Eine Kiste geht auf](docs/kiste.jpg) |
| ![Kampf](docs/kampf.jpg) | ![Grubenplan](docs/plan.jpg) |
| ![Tante Ebbe erzählt](docs/gesinde.jpg) | ![Schrein der Tiefe](docs/schrein.jpg) |
| ![Ein Wächter](docs/waechter.jpg) | ![Die Kaue](docs/kaue.jpg) |
| ![Am Schacht](docs/schacht.jpg) | ![Fährten](docs/faehrten.jpg) |
| ![Das Schichtbuch](docs/schichtbuch.jpg) | ![Herzstücke zur Wahl](docs/herzstuecke.jpg) |

## Selbst bauen
Nethermost ist mit Godot 4.8 in GDScript geschrieben. Projekt in Godot öffnen und starten genügt zum Spielen. `tools/export.sh` baut alle Pakete, `tools/tests.sh` prüft Regeln und Bedienung. Die Pfade zu Godot in `tools/godot.sh` und zu den Exportvorlagen in `export_presets.cfg` müssen an den eigenen Rechner angepasst werden.

## Lizenzen
Näheres in [LIZENZEN.md](LIZENZEN.md).
