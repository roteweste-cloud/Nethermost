class_name Hedwig
## Hedwig Lot, Markscheiderin: 84 Karten, naemlich 3 Grundkarten, je Ader 18, 12 Bruecken, 11 allgemeine, 4 legendaere. Dazu kommen die Karten fuer alle (fuer_alle.gd).
## Sie hat kein Licht. "kosten" ist hier die Zahl der Karte (siehe mass.gd). Aufbau der Eintraege wie in marthe.gd.
## passt = nimmt sich, was bis zum Soll noch fehlt, hoechstens m. Festpunkte setzt "fest", Peilung "peilung".
const LEBEN := 60
const START := ["lotschlag", "lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "krumme_sieben", "passstueck"]

const KARTEN := {
	# --- Grundkarten ---
	"lotschlag": {"name": "Lotschlag", "art": "angriff", "kosten": 4, "ader": [], "rang": "g", "ziel": "einer", "w": {"s": 5}, "plus": {"s": 8}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"abstand": {"name": "Abstand halten", "art": "handgriff", "kosten": 3, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 4}, "plus": {"d": 6}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"nachrechnen": {"name": "Nachrechnen", "art": "handgriff", "kosten": 2, "ader": [], "rang": "g", "ziel": "selbst", "w": {"p": 2, "n": 1}, "plus": {"p": 4}, "tun": [["ziehen", "n"], ["peilung", "p"]], "text": "Ziehe {n} Karte. Peilung {p}."},

	# --- Mass ---
	"krumme_sieben": {"name": "Krumme Sieben", "art": "angriff", "kosten": 7, "ader": ["mass"], "rang": "h", "ziel": "einer", "w": {"s": 10}, "plus": {"s": 14}, "tun": [["krumme_sieben", "s"]], "text": "{s} Schaden. Punktlandung: an alle Gegner."},
	"passstueck": {"name": "Passstück", "art": "handgriff", "kosten": 4, "passt": true, "ader": ["mass"], "rang": "h", "ziel": "selbst", "w": {"m": 4, "j": 2}, "plus": {"m": 5}, "tun": [["je_zahl_deckung", "j"]], "text": "Nimmt sich, was bis zum Soll fehlt, höchstens {m}. Je Maß {j} Deckung."},
	"eins_dazu": {"name": "Eins dazu", "art": "angriff", "kosten": 1, "ader": ["mass"], "rang": "h", "ziel": "einer", "w": {"s": 3}, "plus": {"s": 5}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"zwei_finger": {"name": "Zwei Fingerbreit", "art": "handgriff", "kosten": 2, "ader": ["mass"], "rang": "h", "ziel": "selbst", "w": {"d": 4}, "plus": {"d": 6}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"massband": {"name": "Maßband", "art": "angriff", "kosten": 3, "ader": ["mass"], "rang": "h", "ziel": "einer", "w": {"s": 5, "n": 1}, "plus": {"s": 7}, "tun": [["schaden", "s"], ["landet", ["ziehen", "n"]]], "text": "{s} Schaden. Punktlandung: ziehe {n}."},
	"satte_sechs": {"name": "Satte Sechs", "art": "angriff", "kosten": 6, "ader": ["mass"], "rang": "h", "ziel": "einer", "w": {"s": 11}, "plus": {"s": 15}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"achtkant": {"name": "Achtkant", "art": "handgriff", "kosten": 8, "ader": ["mass"], "rang": "h", "ziel": "selbst", "w": {"d": 14}, "plus": {"d": 19}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"nachmessen": {"name": "Nachmessen", "art": "handgriff", "kosten": 2, "ader": ["mass"], "rang": "h", "ziel": "selbst", "w": {"d": 3, "m": 2}, "plus": {"d": 5}, "tun": [["deckung", "d"], ["soll", "m"]], "text": "{d} Deckung. Soll +{m}."},
	"abrunden": {"name": "Abrunden", "art": "handgriff", "kosten": 0, "ader": ["mass"], "rang": "s", "ziel": "selbst", "w": {"d": 4, "m": 1}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["soll_weg", "m"]], "text": "{d} Deckung. Soll -{m}."},
	"aufrunden": {"name": "Aufrunden", "art": "handgriff", "kosten": 0, "ader": ["mass"], "rang": "s", "ziel": "selbst", "w": {"m": 3}, "plus": {"m": 5}, "tun": [["soll", "m"]], "text": "Soll +{m}."},
	"gegenprobe": {"name": "Gegenprobe", "art": "angriff", "kosten": 4, "ader": ["mass"], "rang": "s", "ziel": "einer", "w": {"s": 6, "m": 3}, "plus": {"s": 9}, "tun": [["schaden", "s"], ["landet", ["soll", "m"]]], "text": "{s} Schaden. Punktlandung: Soll +{m}."},
	"rest_verwerten": {"name": "Reste verwerten", "art": "schicht", "kosten": 3, "ader": ["mass"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "rest_verwerten", "n"]], "text": "Am Zugende: {n} Deckung je Maß, das bis zum Soll fehlt."},
	"runde_sache": {"name": "Runde Sache", "art": "schicht", "kosten": 4, "ader": ["mass"], "rang": "s", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "runde_sache", "n"]], "text": "Punktlandung: {n} Deckung."},
	"lotrecht": {"name": "Lotrecht", "art": "schicht", "kosten": 5, "ader": ["mass"], "rang": "s", "ziel": "selbst", "w": {"n": 5}, "plus": {"n": 7}, "tun": [["schicht", "lotrecht", "n"]], "text": "Punktlandung: {n} Schaden an alle."},
	"quersumme": {"name": "Quersumme", "art": "angriff", "kosten": 5, "ader": ["mass"], "rang": "s", "ziel": "einer", "w": {"b": 0}, "plus": {"b": 4}, "tun": [["quersumme", "b"]], "text": "So viel Schaden, wie du in diesem Zug schon gelegt hast, diese Karte mitgezählt, +{b}."},
	"goldener_schnitt": {"name": "Goldener Schnitt", "art": "schicht", "kosten": 8, "ader": ["mass"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 6}, "tun": [["schicht", "goldener_schnitt", "n"]], "text": "Bei einer Punktlandung wirkt die letzte Karte noch {n}-mal mehr."},
	"feinmass": {"name": "Ungefähr genau", "art": "schicht", "kosten": 5, "ader": ["mass"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 3}, "tun": [["schicht", "feinmass", "n"]], "text": "Fehlt bis zum Soll nur {n}, ist auch das eine Punktlandung."},
	"schlussrechnung": {"name": "Schlussrechnung", "art": "angriff", "kosten": 9, "ader": ["mass"], "rang": "k", "ziel": "alle", "w": {"s": 11, "j": 2}, "plus": {"s": 14, "j": 3}, "tun": [["schlussrechnung", "s", "j"]], "text": "{s} Schaden an alle Gegner, +{j} je Punktlandung in diesem Kampf."},

	# --- Peilung ---
	"kimme_korn": {"name": "Über Kimme und Korn", "art": "angriff", "kosten": 4, "ader": ["peilung"], "rang": "h", "ziel": "einer", "w": {"s": 6, "p": 2}, "plus": {"s": 9}, "tun": [["schaden", "s"], ["peilung", "p"]], "text": "{s} Schaden. Peilung {p}."},
	"augenmass": {"name": "Augenmaß", "art": "handgriff", "kosten": 3, "ader": ["peilung"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "p": 3}, "plus": {"d": 7, "p": 4}, "tun": [["deckung", "d"], ["peilung", "p"]], "text": "{d} Deckung. Peilung {p}."},
	"feldstecher": {"name": "Feldstecher", "art": "handgriff", "kosten": 1, "ader": ["peilung"], "rang": "h", "ziel": "selbst", "w": {"p": 5, "d": 1}, "plus": {"p": 6, "d": 3}, "tun": [["peilung", "p"], ["deckung", "d"]], "text": "Peilung {p}. {d} Deckung."},
	"abgreifen": {"name": "Abgreifen", "art": "handgriff", "kosten": 3, "ader": ["peilung"], "rang": "h", "ziel": "selbst", "w": {"n": 1, "k": 1}, "plus": {"n": 2}, "tun": [["abgreifen", "n", "k"]], "text": "Ziehe {n}. Lag die oberste Karte offen: noch {k}."},
	"vorausberechnet": {"name": "Vorausberechnet", "art": "angriff", "kosten": 5, "ader": ["peilung"], "rang": "h", "ziel": "einer", "w": {"s": 6, "j": 1}, "plus": {"s": 7, "j": 2}, "tun": [["vorausberechnet", "s", "j"]], "text": "{s} Schaden, +{j} je Maß der obersten offenen Karte."},
	"lot_haengt": {"name": "Das Lot hängt still", "art": "handgriff", "kosten": 4, "ader": ["peilung"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 1}, "plus": {"d": 8}, "tun": [["lot_haengt", "d", "j"]], "text": "{d} Deckung, +{j} je Maß der obersten offenen Karte."},
	"vormerken": {"name": "Vormerken", "art": "handgriff", "kosten": 2, "ader": ["peilung"], "rang": "h", "ziel": "selbst", "w": {"n": 1, "d": 1}, "plus": {"d": 4}, "tun": [["deckung", "d"], ["vormerken", "n"]], "text": "{d} Deckung. Wähle {n} offene Karte des Ziehstapels und nimm sie auf die Hand."},
	"kreuzblick": {"name": "Kreuzblick", "art": "angriff", "kosten": 5, "ader": ["peilung"], "rang": "h", "ziel": "einer", "w": {"s": 5, "m": 3}, "plus": {"s": 6, "m": 4}, "tun": [["kreuzblick", "s", "m"]], "text": "{s} Schaden, noch einmal je offene Karte, höchstens {m}-mal mehr."},
	"nummer_sicher": {"name": "Auf Nummer sicher", "art": "handgriff", "kosten": 4, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"d": 7, "n": 1}, "plus": {"d": 10}, "tun": [["deckung", "d"], ["wenn_offen", ["ziehen", "n"]]], "text": "{d} Deckung. Liegt die oberste Karte offen: ziehe sie."},
	"vorgriff": {"name": "Vorgriff", "art": "handgriff", "kosten": 4, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 3}, "tun": [["vorgriff", "n"]], "text": "Nimm die oberste Karte des Ziehstapels auf die Hand. Sie kostet in diesem Zug nichts."},
	"wiedervorlage": {"name": "Wiedervorlage", "art": "handgriff", "kosten": 2, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["obenauf_hand", "n"]], "text": "{d} Deckung. Lege {n} Handkarte offen oben auf den Ziehstapel."},
	"nachtpeilung": {"name": "Nachtpeilung", "art": "handgriff", "kosten": 3, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"d": 4, "n": 1}, "plus": {"n": 2}, "tun": [["deckung", "d"], ["obenauf_ablage", "n"]], "text": "{d} Deckung. Lege {n} aus der Ablage offen oben auf den Ziehstapel."},
	"fluchtlinie": {"name": "Fluchtlinie", "art": "angriff", "kosten": 6, "ader": ["peilung"], "rang": "s", "ziel": "alle", "w": {"s": 6, "j": 1}, "plus": {"s": 7, "j": 2}, "tun": [["fluchtlinie", "s", "j"]], "text": "{s} Schaden an alle Gegner, +{j} je offene Karte."},
	"karte_lesen": {"name": "Karten lesen", "art": "schicht", "kosten": 3, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "karte_lesen", "n"]], "text": "Zu Beginn deines Zuges: Peilung {n}."},
	"klare_sicht": {"name": "Klare Sicht", "art": "schicht", "kosten": 4, "ader": ["peilung"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "klare_sicht", "n"]], "text": "Ziehst du eine offene Karte: {n} Deckung und {n} Schaden an alle."},
	"ich_weiss": {"name": "Ich weiß, was kommt", "art": "schicht", "kosten": 6, "ader": ["peilung"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 4}, "tun": [["schicht", "ich_weiss", "n"]], "text": "Die oberste Karte des Ziehstapels liegt immer offen, und du kannst sie von dort spielen."},
	"plan_des_berges": {"name": "Plan des Berges", "art": "handgriff", "kosten": 5, "ader": ["peilung"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 2}, "plus": {"n": 3}, "tun": [["suche", "n"]], "text": "Suche {n} Karten aus dem Ziehstapel aus und nimm sie auf die Hand."},
	"dreimal_gemessen": {"name": "Dreimal gemessen", "art": "angriff", "kosten": 7, "ader": ["peilung"], "rang": "k", "ziel": "einer", "w": {"m": 3, "s": 2}, "plus": {"s": 4}, "tun": [["dreimal_gemessen", "s", "m"]], "text": "{m}-mal {s} Schaden, jedes Mal +1 je Maß der obersten offenen Karte."},

	# --- Festpunkte ---
	"pflock": {"name": "Pflock einschlagen", "art": "angriff", "kosten": 3, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"s": 4, "f": 1}, "plus": {"s": 7}, "tun": [["schaden", "s"], ["fest", "f"]], "text": "{s} Schaden. {f} Festpunkt."},
	"abstecken": {"name": "Abstecken", "art": "handgriff", "kosten": 4, "ader": ["festpunkt"], "rang": "h", "ziel": "alle", "w": {"d": 3, "f": 1}, "plus": {"d": 6}, "tun": [["deckung", "d"], ["fest_alle", "f"]], "text": "{d} Deckung. Jeder Gegner bekommt {f} Festpunkt."},
	"zwei_naegel": {"name": "Zwei Nägel", "art": "handgriff", "kosten": 3, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"f": 2}, "plus": {"f": 3}, "tun": [["fest", "f"]], "text": "{f} Festpunkte."},
	"hier_nach_dort": {"name": "Von hier nach dort", "art": "angriff", "kosten": 5, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"s": 7, "b": 3}, "plus": {"s": 10}, "tun": [["hier_nach_dort", "s", "b"]], "text": "{s} Schaden, +{b}, wenn das Ziel einen Festpunkt hat."},
	"schnurschlag": {"name": "Schnurschlag", "art": "angriff", "kosten": 4, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"s": 3, "m": 2}, "plus": {"s": 5}, "tun": [["schaden", "s", "m"]], "text": "{m}-mal {s} Schaden."},
	"toter_winkel": {"name": "Toter Winkel", "art": "handgriff", "kosten": 4, "ader": ["festpunkt"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 1}, "plus": {"d": 6, "j": 2}, "tun": [["toter_winkel", "d", "j"]], "text": "{d} Deckung, +{j} je Festpunkt aller Gegner."},
	"ankerpunkt": {"name": "Ankerpunkt", "art": "handgriff", "kosten": 3, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"d": 4, "f": 1}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["fest", "f"]], "text": "{d} Deckung. {f} Festpunkt."},
	"geblendet": {"name": "Spiegelsignal", "art": "handgriff", "kosten": 4, "ader": ["festpunkt"], "rang": "h", "ziel": "einer", "w": {"f": 1, "n": 1}, "plus": {"n": 2}, "tun": [["fest", "f"], ["g_blendung", "n"]], "text": "{f} Festpunkt. Blendet das Ziel {n}-mal."},
	"dreiecksnetz": {"name": "Dreiecksnetz", "art": "angriff", "kosten": 5, "ader": ["festpunkt"], "rang": "s", "ziel": "alle", "w": {"j": 3}, "plus": {"j": 4}, "tun": [["dreiecksnetz", "j"]], "text": "Jeder Gegner bekommt {j} Schaden je Festpunkt, den er hat."},
	"umstecken": {"name": "Umstecken", "art": "handgriff", "kosten": 2, "ader": ["festpunkt"], "rang": "s", "ziel": "einer", "w": {"d": 3}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["umstecken"]], "text": "{d} Deckung. Das Ziel bekommt so viele Festpunkte, wie der am stärksten markierte Gegner hat."},
	"nachziehen": {"name": "Nachgezogen", "art": "handgriff", "kosten": 4, "ader": ["festpunkt"], "rang": "s", "ziel": "einer", "w": {}, "plus": {"kosten": 2}, "tun": [["nachziehen"]], "text": "Verdoppelt die Festpunkte des Ziels."},
	"rueckblick": {"name": "Rückwärts eingeschnitten", "art": "angriff", "kosten": 5, "ader": ["festpunkt"], "rang": "s", "ziel": "einer", "w": {"s": 6, "j": 2}, "plus": {"s": 7, "j": 3}, "tun": [["rueckblick", "s", "j"]], "text": "{s} Schaden, +{j} je Festpunkt des Ziels."},
	"eckpunkt": {"name": "Eckpunkt", "art": "angriff", "kosten": 6, "ader": ["festpunkt"], "rang": "s", "ziel": "einer", "w": {"s": 7, "f": 2}, "plus": {"s": 11}, "tun": [["fest", "f"], ["schaden", "s"]], "text": "{f} Festpunkte, danach {s} Schaden."},
	"stehende_messung": {"name": "Stehende Messung", "art": "schicht", "kosten": 4, "ader": ["festpunkt"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 2}, "tun": [["schicht", "stehende_messung", "n"]], "text": "Zu Beginn deines Zuges: {n} Festpunkt für den Gegner mit den wenigsten."},
	"kettenglieder": {"name": "Kettenglieder", "art": "schicht", "kosten": 4, "ader": ["festpunkt"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 4}, "tun": [["schicht", "kettenglieder", "n"]], "text": "Bekommt ein Gegner Festpunkte: {n} Deckung."},
	"alles_haengt": {"name": "Alles hängt zusammen", "art": "schicht", "kosten": 7, "ader": ["festpunkt"], "rang": "k", "ziel": "selbst", "w": {"n": 10}, "plus": {"n": 15}, "tun": [["schicht", "alles_haengt", "n"]], "text": "Jeder Festpunkt gibt {n} % mehr Schaden weiter."},
	"schlusspunkt": {"name": "Schlusspunkt", "art": "angriff", "kosten": 6, "ader": ["festpunkt"], "rang": "k", "ziel": "alle", "w": {"j": 6}, "plus": {"j": 8}, "tun": [["schlusspunkt", "j"]], "text": "Zieht alle Festpunkte: {j} Schaden an alle je Festpunkt des am stärksten markierten Gegners."},
	"sechster_punkt": {"name": "Der sechste Punkt", "art": "schicht", "kosten": 5, "ader": ["festpunkt"], "rang": "k", "ziel": "selbst", "w": {"n": 3, "f": 1}, "plus": {"f": 2}, "tun": [["schicht", "sechster_punkt", "n"], ["fest_alle", "f"]], "text": "Auf jeden Gegner passen {n} Festpunkte mehr. Jeder Gegner bekommt {f}."},

	# --- Bruecken ---
	"kopfrechnen": {"name": "Kopfrechnen", "art": "handgriff", "kosten": 2, "ader": ["mass", "peilung"], "rang": "s", "ziel": "selbst", "w": {"p": 3, "n": 1}, "plus": {"p": 5}, "tun": [["landet", ["ziehen", "n"]], ["peilung", "p"]], "text": "Punktlandung: ziehe {n}. Peilung {p}."},
	"vorschuss": {"name": "Vorschuss", "art": "handgriff", "kosten": 3, "ader": ["mass", "peilung"], "rang": "s", "ziel": "selbst", "w": {"d": 2}, "plus": {"d": 5}, "tun": [["vorschuss"], ["deckung", "d"]], "text": "Liegt die oberste Karte offen: Ziehe sie, und dein Soll wächst um ihre Zahl. {d} Deckung."},
	"punktgenau": {"name": "Punktgenau", "art": "schicht", "kosten": 4, "ader": ["mass", "peilung"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 2}, "tun": [["schicht", "punktgenau", "n"]], "text": "Punktlandung: Im nächsten Zug {n} Karte mehr."},
	"genau_hingesehen": {"name": "Genau hingesehen", "art": "angriff", "kosten": 5, "ader": ["mass", "peilung"], "rang": "k", "ziel": "einer", "w": {"s": 8, "n": 1}, "plus": {"s": 12}, "tun": [["schaden", "s"], ["landet", ["vorgriff", "n"]]], "text": "{s} Schaden. Punktlandung: Nimm die oberste Karte auf die Hand. Sie kostet in diesem Zug nichts."},
	"treffpunkt": {"name": "Treffpunkt", "art": "angriff", "kosten": 5, "ader": ["mass", "festpunkt"], "rang": "s", "ziel": "einer", "w": {"s": 8, "f": 1}, "plus": {"s": 11}, "tun": [["landet", ["fest_alle", "f"]], ["schaden", "s"]], "text": "Punktlandung: Jeder Gegner bekommt {f} Festpunkt. {s} Schaden."},
	"winkelmass": {"name": "Winkelmaß", "art": "handgriff", "kosten": 3, "ader": ["mass", "festpunkt"], "rang": "s", "ziel": "einer", "w": {"d": 4, "m": 1}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["winkelmass", "m"]], "text": "{d} Deckung. Soll +{m} je Festpunkt des Ziels."},
	"grenzstein": {"name": "Grenzstein", "art": "schicht", "kosten": 6, "ader": ["mass", "festpunkt"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 4}, "tun": [["schicht", "grenzstein", "n"]], "text": "Punktlandung: Jeder Gegner bekommt {n} Festpunkt."},
	"abrechnung": {"name": "Abrechnung", "art": "angriff", "kosten": 8, "ader": ["mass", "festpunkt"], "rang": "k", "ziel": "alle", "w": {"b": 2}, "plus": {"b": 7}, "tun": [["abrechnung", "b"]], "text": "Jeder markierte Gegner bekommt so viel Schaden, wie du in diesem Zug gelegt hast, +{b}."},
	"visier": {"name": "Visier", "art": "angriff", "kosten": 4, "ader": ["peilung", "festpunkt"], "rang": "s", "ziel": "einer", "w": {"s": 6, "f": 1}, "plus": {"s": 7, "f": 2}, "tun": [["wenn_offen", ["fest", "f"]], ["schaden", "s"]], "text": "Liegt die oberste Karte offen: {f} Festpunkt. {s} Schaden."},
	"vorhergesehen": {"name": "Vorhergesehen", "art": "schicht", "kosten": 4, "ader": ["peilung", "festpunkt"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 2}, "tun": [["schicht", "vorhergesehen", "n"]], "text": "Peilst du: {n} Festpunkt für den Gegner mit den wenigsten."},
	"sichtlinie": {"name": "Sichtlinie", "art": "handgriff", "kosten": 3, "ader": ["peilung", "festpunkt"], "rang": "s", "ziel": "einer", "w": {"d": 3, "f": 1, "p": 2}, "plus": {"d": 5, "p": 4}, "tun": [["deckung", "d"], ["fest", "f"], ["peilung", "p"]], "text": "{d} Deckung. {f} Festpunkt. Peilung {p}."},
	"durchblick": {"name": "Durchblick", "art": "angriff", "kosten": 6, "ader": ["peilung", "festpunkt"], "rang": "k", "ziel": "alle", "w": {"s": 4, "j": 3}, "plus": {"s": 6, "j": 4}, "tun": [["durchblick", "s", "j"]], "text": "Jeder markierte Gegner bekommt {s} Schaden, +{j} je offene Karte."},

	# --- Allgemein ---
	"volle_neun": {"name": "Volle Neun", "art": "angriff", "kosten": 9, "ader": [], "rang": "h", "ziel": "einer", "w": {"s": 19}, "plus": {"s": 25}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"stahllineal": {"name": "Stahllineal", "art": "angriff", "kosten": 5, "ader": [], "rang": "h", "ziel": "einer", "w": {"s": 7, "n": 1}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["g_muerbe", "n"]], "text": "{s} Schaden. Macht das Ziel {n}-mal mürbe."},
	"klapptisch": {"name": "Klapptisch", "art": "handgriff", "kosten": 5, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 9}, "plus": {"d": 12}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"radieren": {"name": "Radieren", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"v": 1, "n": 1}, "plus": {"n": 2}, "tun": [["verbrauche", "v", [["ziehen", "n"]]]], "text": "Verbrauche {v} Karte deiner Hand. Ziehe {n}."},
	"vorgezogen": {"name": "Vorgezogen", "art": "handgriff", "kosten": 0, "ader": [], "rang": "s", "ziel": "selbst", "w": {"n": 0}, "plus": {"n": 1}, "tun": [["vorgezogen"], ["ziehen", "n"]], "text": "Tausche das Soll dieses Zuges mit dem nächsten. Ziehe {n}."},
	"kalter_tee": {"name": "Kalter Tee", "art": "handgriff", "kosten": 4, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 6}, "plus": {"n": 9}, "tun": [["heilen", "n"]], "text": "Heile {n} Leben."},
	"rechthaberei": {"name": "Rechthaberei", "art": "schicht", "kosten": 5, "ader": [], "rang": "k", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "rechthaberei", "n"]], "text": "In jedem Zug Soll +{n}."},
	# --- von der Abweichung ---
	"schiefes_lot": {"name": "Schiefes Lot", "art": "angriff", "kosten": 4, "ader": [], "rang": "s", "ziel": "einer", "w": {"s": 7, "j": 3}, "plus": {"s": 9, "j": 4}, "tun": [["schiefes_lot", "s", "j"]], "text": "{s} Schaden, +{j} je Abweichung."},
	"haengt_schief": {"name": "Hängt schief", "art": "handgriff", "kosten": 3, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 2}, "plus": {"d": 6, "j": 3}, "tun": [["haengt_schief", "d", "j"]], "text": "{d} Deckung, +{j} je Abweichung."},
	"berg_luegt": {"name": "Der Berg lügt", "art": "handgriff", "kosten": 0, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"m": 8, "n": 2, "t": 1}, "plus": {"m": 12}, "tun": [["soll", "m"], ["ziehen", "n"], ["abweichung", "t"]], "text": "Soll +{m}. Ziehe {n} Karten. {t} Abweichung."},
	"libelle": {"name": "Ruhige Libelle", "art": "handgriff", "kosten": 3, "ader": [], "rang": "s", "ziel": "selbst", "w": {"d": 4, "n": 1}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["sicher", "n"]], "text": "{d} Deckung. Die nächste Karte, für die du Maß zahlst, ist auf jeden Fall eine Punktlandung."},
	# --- legendaer (rang l): nur vom Waechter, selten von einem Brocken, siehe lauf.gd ---
	"nullpunkt": {"name": "Nullpunkt", "art": "schicht", "kosten": 8, "ader": ["mass"], "rang": "l", "ziel": "selbst", "w": {"n": 6}, "plus": {"kosten": 6}, "tun": [["schicht", "nullpunkt", "n"]], "text": "Nach der ersten Punktlandung jedes Zuges: Soll +{n}."},
	"grosses_lot": {"name": "Das große Lot", "art": "angriff", "kosten": 10, "ader": ["festpunkt"], "rang": "l", "ziel": "einer", "einmalig": true, "w": {"n": 1, "f": 2, "h": 60}, "plus": {"n": 2}, "tun": [["fest_alle", "n"], ["grosses_lot", "f", "h"]], "text": "{n} Festpunkt auf jeden Gegner. Dann {f} × Soll Schaden, höchstens {h}."},
	"berg_im_kopf": {"name": "Der Berg im Kopf", "art": "handgriff", "kosten": 5, "ader": ["peilung"], "rang": "l", "ziel": "selbst", "einmalig": true, "w": {"n": 6, "m": 1}, "plus": {"n": 8, "m": 2}, "tun": [["offenlegen", "n"], ["suche", "m"]], "text": "Die obersten {n} Karten liegen offen. Suche {m} aus dem Ziehstapel aus."},
	"recht_behalten": {"name": "Recht behalten", "art": "handgriff", "kosten": 4, "ader": [], "rang": "l", "ziel": "selbst", "einmalig": true, "w": {"d": 8, "n": 1}, "plus": {"d": 12, "n": 2}, "tun": [["deckung", "d"], ["ziehen", "n"], ["noch_einmal", "irrt_weg"]], "text": "{d} Deckung. Ziehe {n}. Der Berg kann sich noch einmal irren."},
}

## Was eine Schicht tut, solange sie liegt. "x" ist ihre Staerke. Goldener Schnitt, Ungefaehr genau, Alles haengt zusammen und Der sechste Punkt wirken direkt in mass.gd, Ich weiss in kampf.gd.
const SCHICHTEN := {
	"rest_verwerten": {"haken": [["zugende", [["rest_verwerten", "x"]]]]},
	"runde_sache": {"haken": [["landung", [["deckung", "x"]]]]},
	"lotrecht": {"haken": [["landung", [["schaden_alle", "x"]]]]},
	"goldener_schnitt": {},
	"feinmass": {},
	"karte_lesen": {"haken": [["zugstart", [["peilung", "x"]]]]},
	"klare_sicht": {"haken": [["offen_gezogen", [["deckung", "x"], ["schaden_alle", "x"]]]]},
	"ich_weiss": {},
	"stehende_messung": {"haken": [["zugstart", [["fest_wenigste", "x"]]]]},
	"kettenglieder": {"haken": [["festpunkt", [["deckung", "x"]]]]},
	"alles_haengt": {},
	"sechster_punkt": {},
	"punktgenau": {"haken": [["landung", [["morgen", 0, "x"]]]]},
	"grenzstein": {"haken": [["landung", [["fest_alle", "x"]]]]},
	"vorhergesehen": {"haken": [["gepeilt", [["fest_wenigste", "x"]]]]},
	"rechthaberei": {"haken": [["zugstart", [["soll", "x"]]]]},
	"nullpunkt": {"haken": [["landung", [["nullpunkt", "x"]]]]},
}
