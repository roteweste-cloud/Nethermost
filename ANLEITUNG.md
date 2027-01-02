[English](MANUAL.md)

# Nethermost: Anleitung

## Auf dem Steam Deck starten
1. In den **Desktopmodus** wechseln und `Nethermost-SteamDeck.tar.gz` von der [Downloadseite](https://github.com/roteweste-cloud/Nethermost/releases/latest) laden.
2. Das Archiv dorthin legen, wo das Spiel bleiben soll, zum Beispiel in den eigenen Ordner unter „Spiele“. Rechtsklick → **Hier entpacken**. Es entsteht ein Ordner `Nethermost`.
3. In Steam **Spiele → Steam-fremdes Spiel hinzufügen → Durchsuchen** und `Nethermost/Nethermost.x86_64` wählen. Findet Steam die Datei nicht, den Dateifilter auf **Alle Dateien** stellen.
4. Zurück in den Spielmodus. Als Controller-Vorlage **Gamepad** wählen. Der Touchscreen funktioniert wie eine Maus.

## Auf Windows starten
1. Das passende Paket laden: `Nethermost-Windows-ARM64.zip` für Rechner mit Snapdragon-Prozessor, `Nethermost-Windows-x64.zip` für Rechner mit Intel oder AMD. Welcher es ist, steht unter **Einstellungen → System → Info → Systemtyp**.
2. Rechtsklick auf die ZIP-Datei → **Alle extrahieren**. `Nethermost.exe` und `Nethermost.pck` müssen nebeneinander liegen.
3. `Nethermost.exe` starten. Das Spiel ist nicht signiert, deshalb kann Windows beim ersten Mal warnen: **Weitere Informationen → Trotzdem ausführen**.

Das Spiel startet im Vollbild, das lässt sich in den Einstellungen abschalten.

## Sprache
Das Spiel startet in der Sprache deines Geräts, oder auf Englisch, wenn es die nicht kennt. Ändern kannst du sie im Titelbild über die Flagge oder in den Einstellungen. Zur Wahl stehen Deutsch, Englisch, Chinesisch (vereinfacht), Russisch, Spanisch und Portugiesisch (Brasilien).

## Aktualisieren
Beim Start fragt das Spiel bei GitHub nach der neuesten Version. Gibt es eine, steht im Titelbild **„Update auf …“**. Dort **Jetzt aktualisieren** wählen: Das Spiel lädt das Paket, prüft es, startet neu und zeigt, was sich geändert hat. Dein Spielstand bleibt erhalten.

Die Suche beim Start lässt sich unter **Neuigkeiten → Beim Start suchen** abschalten. Übertragen wird nur die Anfrage an GitHub, keine Spieldaten.

## Steuerung
| Steam Deck | Tastatur | Maus und Finger | Wirkung |
|---|---|---|---|
| Steuerkreuz, linker Stick | Pfeiltasten, WASD | zeigen | Auswählen |
| A | Eingabe, Leertaste | Klick oder ziehen | Karte aufnehmen, ausspielen, bestätigen |
| B | Esc | Rechtsklick | Zurücklegen, zurück |
| X | X | Rechtsklick auf die Karte | Karte in die Brusttasche stecken |
| | 1 bis 0 | | Die erste bis zehnte Karte aufnehmen |
| R2 halten | E | Knopf „Zug beenden“ | Zug beenden |
| Y | F | Zeichen neben der Lampe | Die eigene Kraft: Marthes Felsarm heben oder senken, Josts Schürhaken nehmen oder weglegen, mit Hedwigs Lot den Berg irren lassen, mit Pirmins Käfig jemanden einfangen |
| Y | F | Lupe an der Karte | Außerhalb des Kampfs und überall, wo du Karten auswählst: die Karte groß ansehen |
| L2 | T | Trank anklicken | Im Kampf einen Trank trinken oder werfen |
| Hoch | Hoch | zeigen | Im Kampf umsehen: Gegner, Relikte, deine Figur |
| L1 / R1 | Q / R | Stapel anklicken | Ziehstapel und Ablage, unterwegs Deck und Gepäck. Bei Pirmin im Vogel-Modus: zwischen Vögeln wechseln |
| L3 | V | Flügel neben der Lampe | Pirmins Vögel direkt umsetzen (X oder Umschalt+Klick schickt mehrere zugleich) |
| ☰ | F1 | Knopf oben rechts | Pause und Einstellungen |

## So läuft es
- **Kampf:** Karten kosten Licht. Über jedem Gegner steht, was er als Nächstes tut. Deckung hält bis zu deinem nächsten Zug.
- **Die Figuren:** Marthe und Jost sind für den Anfang gedacht, Hedwig und Pirmin verlangen mehr und können dafür mehr. Alle spielen sich ganz verschieden. Jost kommt dazu, sobald du den ersten Wächter besiegt hast, Hedwig ab Sohle 3 oder nach insgesamt drei besiegten Wächtern, Pirmin ab Sohle 4 oder nach sechs. In der Probeschicht kannst du jede gleich nehmen. Erz, Relikte und die Kaue teilen sich alle.
- **Wer fährt hinab?** Vor jedem Abstieg machen alle vier Pause auf der Förderbühne. Am Anfang ist noch niemand gewählt. Zeigst du auf jemanden, tritt er ins Licht, und daneben steht, wie er sich spielt und was seine drei Fähigkeiten tun. Ein Druck wählt aus, der zweite bestätigt. Mit L1 und R1 blätterst du. Bei Gesperrten siehst du, was noch fehlt, und kannst sie in der Probeschicht ausprobieren.
- **Marthes Felsarm:** Einmal je Kampf fängt er den nächsten Hieb eines Gegners ab, egal wie schwer. Bis zum Zugende kannst du es dir anders überlegen. Danach sitzt ein *Stein* mehr im Arm, höchstens fünf, und er bleibt für den ganzen Abstieg: je Stein 1 Schaden mehr bei jedem Angriff und 10 % weniger Heilung. Mit fünf Steinen fängt der Arm nichts mehr. Im Nachtlager kannst du einen abschlagen.
- **Jost hat Geduld:** Er legt seine Hand am Zugende nicht ab und zieht dafür nur 3 Karten. Was er liegen lässt, wird heißer: Es *glimmt*, *glüht*, ist *weißglühend*. Jede Stufe macht die Karte um 30 % stärker. Wer eine weißglühende Karte noch einen Zug liegen lässt, verbrennt sie für diesen Kampf. Die Karte warnt vorher.
- **Meiler:** Drei Plätze auf der Bühne. Was Jost hineinlegt, kommt nach zwei Zügen weißglühend und kostenlos zurück.
- **Rauch:** Verbranntes wird zu Rauch, und jeder Rauch nimmt jedem Hieb 1 Schaden. Nach dem Gegnerzug ist nur noch die Hälfte da. Ab 8 Rauch siehst du nicht mehr, was die Gegner vorhaben.
- **Ins Feuer:** Einmal je Kampf wirft Jost eine Handkarte ins Feuer. Sie wirkt sofort, kostenlos, weißglühend und zweimal, danach ist sie für den ganzen Abstieg weg. Jedes *Brandmal* lässt eine Karte der ersten Hand schon glühen und kostet 3 höchstes Leben, höchstens fünf. Im Nachtlager kannst du eines ausheilen.
- **Hedwig rechnet:** Sie hat kein Licht. Ihre Karten tragen Zahlen, und jeder Zug hat ein *Soll* zwischen 10 und 14, das nächste steht schon dabei. Sie spielt, solange die Summe hineinpasst. Geht sie genau auf, ist das eine *Punktlandung*, und die letzte Karte wirkt zweimal. Karten, die gerade landen würden, haben eine goldene Zahl. Zeigst du auf eine Karte, zeigt das Soll direkt den Rest an und hebt passende Folge-Karten hervor (kräftig golden für direkte Partner, dezent blau für längere Kombinationen). Bei Karten, die allen gehören, entspricht 1 Licht 4 Maß.
- **Peilung:** Hedwig sieht sich die nächsten Karten an und ordnet sie selbst. Sie hängen dann offen an der Leine oben links.
- **Festpunkte:** Ein Treffer auf einen abgesteckten Gegner trifft jeden abgesteckten noch einmal, mit 20 % je Festpunkt, höchstens fünf.
- **Der Berg irrt sich:** Einmal je Kampf wird das Soll genau das, was schon daliegt, also sofort eine Punktlandung. Jede *Abweichung* lässt das Soll um 1 stärker schwanken, dafür macht jede Punktlandung 2 Schaden an alle, höchstens fünf. Im Nachtlager kannst du eine nachmessen.
- **Pirmins Vögel:** Er kommt mit drei kleinen. Jeder hat eine *Kraft*, am Anfang 1, und sein Platz entscheidet, was er damit tut: Auf einem *Gegner* pickt er am Zugende und macht jeden Hieb dieses Gegners um 1 schwächer. Auf *Pirmin* gibt er am Zugende Deckung. Auf einer *Handkarte* sorgt er dafür, dass sie liegen bleibt und um das Doppelte seiner Kraft stärker wird. Im *Käfig* tut er nichts, wächst aber jeden Zug um 1, und holst du einen heraus, kommen alle mit.
- **Flüge:** Einen Vogel darfst du jeden Zug umsetzen, die Zahl steht am Flügel neben der Lampe. *Lockruf* bringt mehr. Mit V, L3 oder einem Klick auf den Flügel springst du direkt zur Zielwahl mit deinem stärksten Vogel (L1/R1 bzw. Q/R wechselt den Vogel, A/Klick setzt einen um und bleibt bei weiteren Flügen direkt im Kettenflug, X oder Umschalt+Klick schickt so viele Vögel zugleich an denselben Platz, wie Flüge übrig sind). In den Einstellungen kannst du *Vögel direkt* und *Kettenflug* nach Geschmack umschalten. Mit der Maus kannst du Vögel auch wie gewohnt einzeln ziehen.
- **Käfig zu:** Einmal je Kampf passt ein Gegner mit höchstens 25 % Leben in den Käfig, Wächter nicht. Gefangene bleiben den ganzen Abstieg, höchstens drei, und schlagen am Ende jedes Zuges zu. Dafür nehmen sie Vögeln den Platz weg, und jeder frisst zu Beginn jedes Kampfes 2 Leben.
- **Licht:** Die Glut deiner Figur ist dein Licht. Je weniger übrig ist, desto dunkler wird die Bühne. Zahlen und Karten bleiben hell, und unter Einstellungen → *Bühnenlicht* lässt es sich abschalten.
- **Probeschicht:** Ein kurzer Abstieg über zwei Sohlen, zu finden am Schacht und bei jeder gesperrten Figur. Dort triffst du sicher auf alle sechs Gegner mit eigener Regel.
- **Adern:** Jede Figur hat drei. Marthes *Risse* sammeln sich am Gegner und lösen sich in einem Bruch, ihre *Stützen* fangen Schaden ab und splittern langsam, ihr *Staub* ist im Weg, bis du ihn verpuffen lässt. Josts Adern heißen *Glut*, *Meiler* und *Rauch*, die von Hedwig *Maß*, *Peilung* und *Festpunkte*, die von Pirmin *Schwarm*, *Lockruf* und *Käfig*. Viele Karten verbinden zwei davon.
- **Rang:** Karten sind häufig (ohne Risse), selten (leichte Silber-Risse), kostbar (verzweigte Gold-Risse) oder legendär (gesprengter Rahmen). *Legendäre* findest du nach jedem Wächter und manchmal nach einem Brocken, sonst nirgends.
- **Auswahl:** Manche Karten lassen dich mitten im Kampf wählen. Mit L1 (Tastatur: Q) siehst du dabei auf die Bühne. Was du in einem Zug gespielt hast, kommt frühestens im nächsten Zug zurück.
- **Flüche** bleiben im Deck, bis du sie beim Trödler, im Nachtlager oder am Schrein loswirst.
- **Tränke** hängen am Gürtel, drei Plätze hast du am Anfang. Sie kosten kein Licht und wirken sofort, jeder nur einmal. Ist der Gürtel voll, darfst du tauschen. Im Gepäck kannst du einen Trank weggießen.
- **Am Schacht** wählst du vor jedem Abstieg einen Aspekt, also dein Startdeck. Schaffst du Sohle 3, öffnet sich nach und nach der *Tiefendruck*: schwerer, dafür mehr Erz. Der *Tages-Abstieg* ist für alle gleich und lässt deinen Ausbau weg. Mit derselben *Saat* bekommst du denselben Berg.
- **Das Gesinde:** Nach jedem Wächter kommt einer der Dienstboten des Berges und erzählt, jedes Mal ein Kapitel weiter. Mit Weiter kommst du zum nächsten Satz, mit Überspringen gleich zur Wahl. Gehörte Kapitel stehen im Schichtbuch.
- **Herzstücke:** Nach jedem Wächter siehst du drei davon. Eines zu nehmen heißt, tiefer zu gehen. Jedes gibt viel und nimmt etwas, du kannst auch ohne Herz weitergehen.
- **Brocken** sind die schweren Gegner auf dem Plan, viel gefährlicher als ein normaler Kampf. Geh nicht angeschlagen hinein. Unter der Hälfte ihres Lebens werden sie wütend und machen neue Dinge. Jeder gibt ein Relikt. Hast du schon alle, gibt es dafür doppeltes Erz und eine geschärfte Karte.
- **Der Trödler** hat 14 Dinge: fünf Karten deiner Figur, zwei Karten für alle, drei Relikte und drei Tränke, dazu wirst du bei ihm eine Karte los. Eine Karte gibt es zum halben Preis.
- **Auffahren oder tiefer:** Nach jedem Wächter fährst du auf und behältst alles Erz, oder du gehst tiefer. Wer fällt, behält 60 %.
- **Das Schichtbuch** liegt in der Kaue. Blättern kannst du mit L1/R1, den Pfeiltasten, dem Mausrad oder einem Klick auf den Seitenrand. Rechts sind Lesezeichen für jedes Gebiet. Ist dir die Handschrift zu mühsam, stell im Menü auf Druckschrift um.
- **Kaue:** Mit Erz öffnest du das Geäder. Oft gespielte Karten bekommen eine Prägung, oft getragene Relikte eine Patina. Beides hilft, aber sanft. Für Erz kannst du dort auch die Kaue ausbauen.
- **Schichtende:** Nach jedem Abstieg wird abgerechnet. Kämpfe, Brocken, Wächter, Rekorde und Fährten geben *Erfahrung* für die Figur, mit der du unten warst. Ist die Ader voll, steigt ihr *Rang*, und eine Kiste mit neuen Karten, Relikten oder Tränken geht auf. Jede Figur hat ihren eigenen Rang. Die Karten drehst du einzeln um oder alle auf einmal. Ein Druck beschleunigt, der nächste springt weiter, langes Halten überspringt alles.
- **Fährten** sind kleine Ziele. Sie geben Erfahrung und öffnen Besonderes: Figuren, Aspekte, Funde und Schlusssteine. Das gilt sofort. Am Fächerschrank in der Kaue holst du Erledigtes ab, und mit genug davon kommt ein *Andenken* in die Kaue. Je Fach gibt es ein kleines und ein großes, zusammen 14. Mit L1/R1 oder einem Klick wechselst du das Fach.
- **Die Sammlung** sagt dir bei allem, was noch fehlt, mit welchem Rang es kommt.
- **Karten erklären:** Neben jeder angewählten Karte steht, was ihre Begriffe bedeuten. In den Einstellungen lässt sich das abschalten.
- **Gespeichert** wird von selbst nach jedem Schritt, auch mitten im Kampf.

## Spielstand
Er liegt auf dem Steam Deck unter `~/.local/share/godot/app_userdata/Nethermost`, unter Windows unter `%APPDATA%\Godot\app_userdata\Nethermost`. Die Datei heißt `stand.dat`, daneben liegt mit `stand.dat.alt` immer die vorige Fassung. Ganz von vorn anfangen kannst du in den Einstellungen unter **Fortschritt zurücksetzen**.
