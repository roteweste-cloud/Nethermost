class_name Pirmin
## Pirmin Zeisig, Vogelwart: 84 Karten, naemlich 3 Grundkarten, je Ader 18, 12 Bruecken, 11 allgemeine, 4 legendaere. Dazu kommen die Karten fuer alle (fuer_alle.gd).
## Aufbau der Eintraege wie in marthe.gd, was die Voegel tun, steht in schwarm.gd. Lockruf n = n Fluege mehr in diesem Zug.
const LEBEN := 58
const START := ["stockhieb", "stockhieb", "stockhieb", "stockhieb", "kragen_hoch", "kragen_hoch", "kragen_hoch", "pfiff", "neuzugang", "hin_und_her"]

const KARTEN := {
	# --- Grundkarten ---
	"stockhieb": {"name": "Stockhieb", "art": "angriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "einer", "w": {"s": 5}, "plus": {"s": 8}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"kragen_hoch": {"name": "Kragen hoch", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 5}, "plus": {"d": 8}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"pfiff": {"name": "Pfiff", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"f": 2, "n": 1}, "plus": {"f": 3}, "tun": [["lockruf", "f"], ["ziehen", "n"]], "text": "Lockruf {f}. Ziehe {n} Karte."},

	# --- Schwarm ---
	"neuzugang": {"name": "Neuzugang", "art": "handgriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "selbst", "w": {"n": 1, "k": 2}, "plus": {"k": 3}, "tun": [["vogel", "n", "k"]], "text": "{n} neuer Vogel mit Kraft {k}."},
	"alle_auf_ihn": {"name": "Alle auf ihn", "art": "handgriff", "kosten": 0, "ader": ["schwarm"], "rang": "h", "ziel": "einer", "w": {"d": 2}, "plus": {"d": 5}, "tun": [["alle_auf"], ["deckung", "d"]], "text": "Alle Vögel fliegen auf das Ziel, nur die im Käfig nicht. {d} Deckung."},
	"spitzer_schnabel": {"name": "Spitzer Schnabel", "art": "angriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "einer", "w": {"s": 5, "j": 2}, "plus": {"s": 6, "j": 3}, "tun": [["schnabel", "s", "j"]], "text": "{s} Schaden, +{j} je Vogel auf dem Ziel."},
	"federkleid": {"name": "Federkleid", "art": "handgriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "j": 2}, "plus": {"d": 5, "j": 3}, "tun": [["federkleid", "d", "j"]], "text": "{d} Deckung, +{j} je Vogel auf Pirmin."},
	"hackordnung": {"name": "Hackordnung", "art": "angriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "einer", "w": {"s": 4}, "plus": {"s": 7}, "tun": [["schaden", "s"], ["picke_ziel", 1]], "text": "{s} Schaden. Alle Vögel auf dem Ziel picken sofort."},
	"futterneid": {"name": "Futterneid", "art": "handgriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "n": 2}, "plus": {"d": 5, "n": 3}, "tun": [["deckung", "d"], ["futter", "n"]], "text": "{d} Deckung. Dein schwächster Vogel: +{n} Kraft."},
	"geflatter": {"name": "Geflatter", "art": "angriff", "kosten": 1, "ader": ["schwarm"], "rang": "h", "ziel": "alle", "w": {"s": 2, "j": 1}, "plus": {"s": 5}, "tun": [["geflatter", "s", "j"]], "text": "{s} Schaden an alle Gegner, +{j} je Vogel im Schwarm."},
	"kommt_noch_einer": {"name": "Da kommt noch einer", "art": "angriff", "kosten": 2, "ader": ["schwarm"], "rang": "h", "ziel": "einer", "w": {"s": 11, "n": 1, "k": 2}, "plus": {"s": 15}, "tun": [["schaden", "s"], ["vogel", "n", "k"]], "text": "{s} Schaden. {n} neuer Vogel mit Kraft {k}."},
	"brutzeit": {"name": "Brutzeit", "art": "schicht", "kosten": 2, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"kosten": 1}, "tun": [["schicht", "brutzeit", "n"]], "text": "In jedem dritten Zug: 1 neuer Vogel mit Kraft {n}."},
	"aufgeplustert": {"name": "Aufgeplustert", "art": "schicht", "kosten": 1, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "aufgeplustert", "n"]], "text": "Jeder Vogel auf Pirmin gibt {n} Deckung mehr."},
	"scharfe_schnaebel": {"name": "Scharfe Schnäbel", "art": "schicht", "kosten": 2, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "scharfe_schnaebel", "n"]], "text": "Jeder Pick macht {n} Schaden mehr."},
	"alle_mann": {"name": "Alle zusammen", "art": "angriff", "kosten": 1, "ader": ["schwarm"], "rang": "s", "ziel": "einer", "w": {"s": 2}, "plus": {"s": 6}, "tun": [["schaden", "s"], ["alle_mann"]], "text": "{s} Schaden. Jeder Vogel pickt das Ziel, egal wo er sitzt. Nur aus dem Käfig kommt keiner heran."},
	"leckerbissen": {"name": "Leckerbissen", "art": "handgriff", "kosten": 1, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["futter_alle", "n"]], "text": "Alle Vögel: +{n} Kraft."},
	"es_wird_dunkel": {"name": "Es wird dunkel", "art": "handgriff", "kosten": 1, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["schatten", "n"]], "text": "{d} Deckung. Blendet {n}-mal jeden Gegner, auf dem ein Vogel sitzt."},
	"kuekenschar": {"name": "Kükenschar", "art": "handgriff", "kosten": 2, "ader": ["schwarm"], "rang": "s", "ziel": "selbst", "w": {"n": 2, "k": 2}, "plus": {"k": 3}, "tun": [["vogel", "n", "k"]], "text": "{n} neue Vögel mit Kraft {k}."},
	"hegen": {"name": "Hegen und Pflegen", "art": "schicht", "kosten": 2, "ader": ["schwarm"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "hegen", "n"]], "text": "Zu Beginn deines Zuges: Dein schwächster Vogel bekommt +{n} Kraft."},
	"himmel_voll": {"name": "Der Himmel ist voll", "art": "angriff", "kosten": 3, "ader": ["schwarm"], "rang": "k", "ziel": "alle", "w": {}, "plus": {"kosten": 2}, "tun": [["himmel_voll"]], "text": "Jeder Vogel pickt jeden Gegner, egal wo er sitzt. Nur die im Käfig nicht."},
	"leitvogel": {"name": "Leitvogel", "art": "schicht", "kosten": 2, "ader": ["schwarm"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "leitvogel", "n"]], "text": "Sitzt dein stärkster Vogel am Zugende auf einem Gegner, pickt er noch {n}-mal."},

	# --- Lockruf ---
	"hin_und_her": {"name": "Hin und her", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "einer", "w": {"s": 4}, "plus": {"s": 6}, "tun": [["hin_und_her", "s"]], "text": "{s} Schaden, dann noch {s} an einem anderen Gegner, sonst am selben. Dein stärkster Vogel fliegt auf das Ziel."},
	"herpfeifen": {"name": "Herpfeifen", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "selbst", "w": {"d": 6, "f": 1}, "plus": {"d": 9}, "tun": [["deckung", "d"], ["lockruf", "f"]], "text": "{d} Deckung. Lockruf {f}."},
	"zungenschnalzen": {"name": "Zungenschnalzen", "art": "handgriff", "kosten": 0, "ader": ["lockruf"], "rang": "h", "ziel": "selbst", "w": {"f": 2}, "plus": {"f": 3}, "tun": [["lockruf", "f"]], "text": "Lockruf {f}."},
	"abflug": {"name": "Abflug", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "einer", "w": {"s": 5, "j": 2}, "plus": {"s": 6, "j": 3}, "tun": [["abflug", "s", "j"]], "text": "{s} Schaden, +{j} je Umsetzen in diesem Zug."},
	"landeplatz": {"name": "Landeplatz", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "j": 2}, "plus": {"d": 5, "j": 3}, "tun": [["landeplatz", "d", "j"]], "text": "{d} Deckung, +{j} je Umsetzen in diesem Zug."},
	"aufscheuchen": {"name": "Aufscheuchen", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "einer", "w": {"s": 7}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["scheuche"]], "text": "{s} Schaden. Alle Vögel auf dem Ziel fliegen zu Pirmin."},
	"schnell_weg": {"name": "Schnell weg", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["umgesetzt_ab", 1, ["ziehen", "n"]]], "text": "{d} Deckung. Hast du in diesem Zug schon umgesetzt: ziehe {n}."},
	"federball": {"name": "Federball", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "h", "ziel": "einer", "w": {"s": 3, "m": 2, "f": 1}, "plus": {"s": 4}, "tun": [["schaden", "s", "m"], ["lockruf", "f"]], "text": "{m}-mal {s} Schaden. Lockruf {f}."},
	"trillerpfeife": {"name": "Trillerpfeife", "art": "schicht", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "trillerpfeife", "n"]], "text": "In jedem Zug {n} Flug mehr."},
	"aufwind": {"name": "Aufwind", "art": "schicht", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "aufwind", "n"]], "text": "Jedes Umsetzen: {n} Deckung."},
	"sturzflug": {"name": "Sturzflug", "art": "schicht", "kosten": 2, "ader": ["lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "sturzflug", "n"]], "text": "Setzt sich ein Vogel auf einen Gegner, pickt er sofort {n}-mal."},
	"zugvoegel": {"name": "Zugvögel", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 4}, "tun": [["zugvoegel", "n"]], "text": "Ziehe 1 Karte je Umsetzen in diesem Zug, höchstens {n}."},
	"durcheinander": {"name": "Durcheinander", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "alle", "w": {"s": 3}, "plus": {"s": 6}, "tun": [["schaden_alle", "s"], ["durcheinander"]], "text": "{s} Schaden an alle. Jeder Vogel fliegt auf einen zufälligen Gegner, nur die im Käfig nicht."},
	"wachabloesung": {"name": "Wachablösung", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "einer", "w": {"d": 4}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["abloesung"]], "text": "{d} Deckung. Wer auf Gegnern sitzt, fliegt zu Pirmin. Wer auf Pirmin saß, fliegt auf das Ziel."},
	"fliegender_wechsel": {"name": "Fliegender Wechsel", "art": "angriff", "kosten": 1, "ader": ["lockruf"], "rang": "s", "ziel": "einer", "w": {"s": 7}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["umgesetzt_ab", 2, ["licht", 1]]], "text": "{s} Schaden. Hast du in diesem Zug schon 2-mal umgesetzt: 1 Licht."},
	"dirigent": {"name": "Dirigent", "art": "schicht", "kosten": 2, "ader": ["lockruf"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "dirigent", "n"]], "text": "Jedes vierte Umsetzen eines Kampfes: {n} Licht."},
	"kunstflug": {"name": "Kunstflug", "art": "angriff", "kosten": 2, "ader": ["lockruf"], "rang": "k", "ziel": "einer", "w": {"s": 8, "j": 1}, "plus": {"s": 10, "j": 2}, "tun": [["kunstflug", "s", "j"]], "text": "{s} Schaden, +{j} je Umsetzen in diesem Kampf."},
	"freier_himmel": {"name": "Freier Himmel", "art": "handgriff", "kosten": 1, "ader": ["lockruf"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"f": 5, "n": 1}, "plus": {"f": 6, "n": 2}, "tun": [["lockruf", "f"], ["ziehen", "n"]], "text": "Lockruf {f}. Ziehe {n}."},

	# --- Kaefig ---
	"tuer_auf": {"name": "Tür auf", "art": "angriff", "kosten": 2, "ader": ["kaefig"], "rang": "h", "ziel": "einer", "w": {"n": 2}, "plus": {"kosten": 1}, "tun": [["tuer_auf", "n"]], "text": "Käfig auf: Alle fliegen auf das Ziel, und jeder pickt sofort {n}-mal."},
	"decke_drueber": {"name": "Decke drüber", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "h", "ziel": "selbst", "w": {"d": 6, "n": 1}, "plus": {"d": 8, "n": 2}, "tun": [["deckung", "d"], ["reife", "n"]], "text": "{d} Deckung. Vögel im Käfig: +{n} Kraft."},
	"napf_fuellen": {"name": "Napf füllen", "art": "handgriff", "kosten": 0, "ader": ["kaefig"], "rang": "h", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["reife", "n"]], "text": "Vögel im Käfig: +{n} Kraft."},
	"gitterstab": {"name": "Gitterstab", "art": "angriff", "kosten": 1, "ader": ["kaefig"], "rang": "h", "ziel": "einer", "w": {"s": 6, "j": 2}, "plus": {"s": 7, "j": 3}, "tun": [["gitterstab", "s", "j"]], "text": "{s} Schaden, +{j} je Vogel im Käfig."},
	"hinter_gittern": {"name": "Hinter Gittern", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 2}, "plus": {"d": 6, "j": 3}, "tun": [["hinter_gittern", "d", "j"]], "text": "{d} Deckung, +{j} je Vogel im Käfig."},
	"nach_hause": {"name": "Nach Hause", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "h", "ziel": "selbst", "w": {"d": 4}, "plus": {"d": 8}, "tun": [["nach_hause"], ["deckung", "d"]], "text": "Alle Vögel fliegen in den Käfig, soweit Platz ist. {d} Deckung."},
	"kaefigstoss": {"name": "Käfigstoß", "art": "angriff", "kosten": 2, "ader": ["kaefig"], "rang": "h", "ziel": "einer", "w": {"s": 13, "n": 1}, "plus": {"s": 17}, "tun": [["schaden", "s"], ["reife", "n"]], "text": "{s} Schaden. Vögel im Käfig: +{n} Kraft."},
	"freigang": {"name": "Freigang", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "h", "ziel": "selbst", "w": {"j": 4}, "plus": {"j": 6}, "tun": [["freigang", "j"]], "text": "Käfig auf: Alle fliegen zu Pirmin. Je Vogel {j} Deckung."},
	"eingewoehnt": {"name": "Eingewöhnt", "art": "schicht", "kosten": 2, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "eingewoehnt", "n"]], "text": "Vögel im Käfig wachsen am Zugende um {n} mehr."},
	"goldener_kaefig": {"name": "Goldener Käfig", "art": "schicht", "kosten": 1, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "goldener_kaefig", "n"]], "text": "Am Zugende: {n} Deckung je Vogel im Käfig."},
	"nachtgesang": {"name": "Nachtgesang", "art": "schicht", "kosten": 1, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "nachtgesang", "n"]], "text": "Am Zugende: je Vogel im Käfig {n} Schaden an einem zufälligen Gegner."},
	"losgelassen": {"name": "Losgelassen", "art": "angriff", "kosten": 1, "ader": ["kaefig"], "rang": "s", "ziel": "alle", "w": {"s": 2, "n": 1}, "plus": {"s": 5}, "tun": [["schaden_alle", "s"], ["losgelassen", "n"]], "text": "{s} Schaden an alle. Käfig auf: Jeder fliegt auf einen zufälligen Gegner und pickt sofort {n}-mal."},
	"mauser": {"name": "Mauser", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 0}, "tun": [["mauser"]], "text": "Dein stärkster Vogel im Käfig verdoppelt seine Kraft."},
	"gut_verschlossen": {"name": "Gut verschlossen", "art": "handgriff", "kosten": 1, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "w": {"d": 7, "b": 6}, "plus": {"d": 10}, "tun": [["deckung", "d"], ["kaefig_voll", 3, ["deckung", "b"]]], "text": "{d} Deckung. Sitzen 3 Vögel im Käfig: noch {b}."},
	"noch_nicht": {"name": "Noch nicht", "art": "handgriff", "kosten": 0, "ader": ["kaefig"], "rang": "s", "ziel": "selbst", "w": {"d": 2, "l": 1}, "plus": {"d": 6}, "tun": [["deckung", "d"], ["kaefig_voll", 1, ["morgen", "l", 0]]], "text": "{d} Deckung. Sitzt ein Vogel im Käfig: Im nächsten Zug {l} Licht mehr."},
	"ausbruch": {"name": "Ausbruch", "art": "angriff", "kosten": 3, "ader": ["kaefig"], "rang": "k", "ziel": "alle", "w": {}, "plus": {"kosten": 2}, "tun": [["ausbruch"]], "text": "Käfig auf: Jeder pickt sofort jeden Gegner und setzt sich dann auf einen zufälligen."},
	"langer_winter": {"name": "Langer Winter", "art": "schicht", "kosten": 1, "ader": ["kaefig"], "rang": "k", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "langer_winter", "n"]], "text": "Geht der Käfig auf: +{n} Kraft für jeden, der herausfliegt."},
	"festessen": {"name": "Festessen", "art": "handgriff", "kosten": 2, "ader": ["kaefig"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 3}, "plus": {"n": 4}, "tun": [["reife", "n"]], "text": "Vögel im Käfig: +{n} Kraft."},

	# --- Bruecken ---
	"formation": {"name": "Formation", "art": "schicht", "kosten": 1, "ader": ["schwarm", "lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 4}, "tun": [["schicht", "formation", "n"]], "text": "Setzt sich ein Vogel zu einem anderen auf einen Gegner: {n} Schaden an ihm."},
	"platzwechsel": {"name": "Platzwechsel", "art": "angriff", "kosten": 1, "ader": ["schwarm", "lockruf"], "rang": "s", "ziel": "einer", "w": {"s": 2, "f": 2}, "plus": {"s": 5}, "tun": [["schaden", "s"], ["picke_ziel", 1], ["lockruf", "f"]], "text": "{s} Schaden. Alle Vögel auf dem Ziel picken sofort. Lockruf {f}."},
	"neue_stimme": {"name": "Neue Stimme", "art": "handgriff", "kosten": 1, "ader": ["schwarm", "lockruf"], "rang": "s", "ziel": "selbst", "w": {"n": 1, "k": 1, "f": 2}, "plus": {"k": 2}, "tun": [["vogel", "n", "k"], ["lockruf", "f"]], "text": "{n} neuer Vogel mit Kraft {k}. Lockruf {f}."},
	"schwarmflug": {"name": "Schwarmflug", "art": "angriff", "kosten": 2, "ader": ["schwarm", "lockruf"], "rang": "k", "ziel": "einer", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schwarmflug", "n"]], "text": "Alle Vögel fliegen auf das Ziel, nur die im Käfig nicht. Wer dafür umzieht, pickt sofort {n}-mal."},
	"nestlinge": {"name": "Nestlinge", "art": "handgriff", "kosten": 1, "ader": ["schwarm", "kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 2, "k": 1}, "plus": {"k": 2}, "tun": [["nestling", "n", "k"]], "text": "{n} neue Vögel mit Kraft {k}. Sie sitzen schon im Käfig."},
	"alte_freunde": {"name": "Alte Freunde", "art": "angriff", "kosten": 1, "ader": ["schwarm", "kaefig"], "rang": "s", "ziel": "einer", "w": {"j": 2}, "plus": {"j": 3}, "tun": [["alte_freunde", "j"]], "text": "{j} Schaden je Kraft deines stärksten Vogels, egal wo er sitzt."},
	"wieder_da": {"name": "Wieder da", "art": "schicht", "kosten": 1, "ader": ["schwarm", "kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "wieder_da", "n"]], "text": "Geht der Käfig auf, bringen sie noch einen mit: 1 neuer Vogel mit Kraft {n}."},
	"volles_haus": {"name": "Volles Haus", "art": "handgriff", "kosten": 2, "ader": ["schwarm", "kaefig"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 1, "m": 2}, "plus": {"kosten": 1}, "tun": [["futter_alle", "n"], ["reife", "m"]], "text": "Alle Vögel: +{n} Kraft, die im Käfig noch einmal +{m}."},
	"drehtuer": {"name": "Drehtür", "art": "handgriff", "kosten": 1, "ader": ["lockruf", "kaefig"], "rang": "s", "ziel": "selbst", "w": {"d": 3, "f": 3}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["freigang", 0], ["lockruf", "f"]], "text": "{d} Deckung. Käfig auf: Alle fliegen zu Pirmin. Lockruf {f}."},
	"luftpost": {"name": "Luftpost", "art": "angriff", "kosten": 1, "ader": ["lockruf", "kaefig"], "rang": "s", "ziel": "einer", "w": {"s": 7, "f": 2, "n": 1}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["kaefig_leer", ["lockruf", "f"]], ["reife", "n"]], "text": "{s} Schaden. Ist der Käfig leer: Lockruf {f}. Sonst: Vögel im Käfig +{n} Kraft."},
	"rein_raus": {"name": "Rein und raus", "art": "schicht", "kosten": 1, "ader": ["lockruf", "kaefig"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 4}, "tun": [["schicht", "rein_raus", "n"]], "text": "Fliegt ein Vogel in den Käfig oder geht der Käfig auf: {n} Schaden an alle."},
	"grosse_pause": {"name": "Große Pause", "art": "handgriff", "kosten": 1, "ader": ["lockruf", "kaefig"], "rang": "k", "ziel": "selbst", "w": {"d": 4}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["grosse_pause"]], "text": "{d} Deckung. Vögel im Käfig: +1 Kraft je Umsetzen in diesem Zug."},

	# --- Allgemein ---
	"schwere_stange": {"name": "Schwere Stange", "art": "angriff", "kosten": 2, "ader": [], "rang": "h", "ziel": "einer", "w": {"s": 14}, "plus": {"s": 19}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"lederhandschuh": {"name": "Lederhandschuh", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 7}, "plus": {"d": 10}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"feder_am_hut": {"name": "Feder am Hut", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"n": 2, "f": 1}, "plus": {"n": 3}, "tun": [["ziehen", "n"], ["lockruf", "f"]], "text": "Ziehe {n} Karten. Lockruf {f}."},
	"von_oben": {"name": "Von oben herab", "art": "handgriff", "kosten": 0, "ader": [], "rang": "h", "ziel": "einer", "w": {"n": 1, "d": 2}, "plus": {"d": 5}, "tun": [["g_blendung", "n"], ["deckung", "d"]], "text": "Blendet das Ziel {n}-mal. {d} Deckung."},
	"leimrute": {"name": "Leimrute", "art": "angriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "einer", "w": {"s": 6, "n": 2}, "plus": {"s": 9}, "tun": [["schaden", "s"], ["g_muerbe", "n"]], "text": "{s} Schaden. Macht das Ziel {n}-mal mürbe."},
	"hirsebrei": {"name": "Hirsebrei", "art": "handgriff", "kosten": 1, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 6}, "plus": {"n": 9}, "tun": [["heilen", "n"]], "text": "Heile {n} Leben."},

	# --- von den Gefangenen ---
	"fuetterung": {"name": "Fütterungszeit", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 6, "j": 2}, "plus": {"d": 7, "j": 3}, "tun": [["fuetterung", "d", "j"]], "text": "{d} Deckung, +{j} je Gefangenem."},
	"los_fass": {"name": "Los, fass", "art": "angriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "einer", "w": {"s": 5}, "plus": {"s": 9}, "tun": [["schaden", "s"], ["los_fass"]], "text": "{s} Schaden. Jeder Gefangene schlägt sofort das Ziel."},
	"koeder": {"name": "Köder", "art": "handgriff", "kosten": 0, "ader": [], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {"p": 50, "n": 1}, "plus": {"n": 2}, "tun": [["koeder", "p"], ["ziehen", "n"]], "text": "In diesem Kampf geht der Käfig schon bei {p} % Leben zu. Ziehe {n}."},
	"gute_pflege": {"name": "Gute Pflege", "art": "schicht", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "gute_pflege", "n"]], "text": "Jeder Gefangene schlägt {n} härter zu."},
	"freilassen": {"name": "Freilassen", "art": "handgriff", "kosten": 1, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"s": 26}, "plus": {"s": 36}, "tun": [["freilassen", "s"]], "text": "Dein schwächster Gefangener ist für immer frei. {s} Schaden an alle."},
	# --- legendaer (rang l): nur vom Waechter, selten von einem Brocken, siehe lauf.gd ---
	"neunter_vogel": {"name": "Der neunte Vogel", "art": "handgriff", "kosten": 2, "ader": ["schwarm"], "rang": "l", "ziel": "selbst", "einmalig": true, "w": {"n": 5}, "plus": {"n": 7}, "tun": [["neunter_vogel", "n"]], "text": "Ein neunter Vogel mit Kraft {n} kommt dazu und pickt sofort alle Gegner."},
	"ueberall": {"name": "Überall zugleich", "art": "schicht", "kosten": 3, "ader": ["lockruf"], "rang": "l", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 2}, "tun": [["schicht", "ueberall", "n"]], "text": "Am Zugende picken auch die Vögel auf dir und deinen Karten, jeder einen zufälligen Gegner."},
	"freiheit": {"name": "Freiheit", "art": "angriff", "kosten": 3, "ader": ["kaefig"], "rang": "l", "ziel": "einer", "einmalig": true, "w": {"m": 6}, "plus": {"m": 10}, "tun": [["freiheit", "m"]], "text": "Käfig auf: Wer herausfliegt, hat doppelte Kraft, höchstens +{m}, und pickt sofort."},
	"platz_fuer_alle": {"name": "Platz für alle", "art": "handgriff", "kosten": 1, "ader": [], "rang": "l", "ziel": "selbst", "einmalig": true, "w": {"d": 8, "j": 4, "p": 40}, "plus": {"d": 11, "j": 6}, "tun": [["fuetterung", "d", "j"], ["koeder", "p"], ["noch_einmal", "zu_weg"]], "text": "{d} Deckung, +{j} je Gefangenem. Du darfst noch einen fangen, schon ab {p} % Leben."},
}

## Was eine Schicht tut, solange sie liegt. "x" ist ihre Staerke. Aufgeplustert, Scharfe Schnaebel, Leitvogel, Trillerpfeife, Sturzflug, Eingewoehnt, Langer Winter und Gute Pflege wirken direkt in schwarm.gd.
const SCHICHTEN := {
	"brutzeit": {"haken": [["zugstart", [["zug_je", 3, ["vogel", 1, "x"]]]]]},
	"aufgeplustert": {},
	"scharfe_schnaebel": {},
	"hegen": {"haken": [["zugstart", [["futter", "x"]]]]},
	"leitvogel": {},
	"trillerpfeife": {},
	"aufwind": {"haken": [["umgesetzt", [["deckung", "x"]]]]},
	"sturzflug": {},
	"dirigent": {"haken": [["umgesetzt", [["je", 4, ["licht", "x"]]]]]},
	"eingewoehnt": {},
	"goldener_kaefig": {"haken": [["zugende", [["kaefig_deckung", "x"]]]]},
	"nachtgesang": {"haken": [["zugende", [["kaefig_schaden", "x"]]]]},
	"langer_winter": {},
	"formation": {"haken": [["gelandet", [["formation", "x"]]]]},
	"wieder_da": {"haken": [["kaefig_auf", [["vogel", 1, "x"]]]]},
	"rein_raus": {"haken": [["eingesperrt", [["schaden_alle", "x"]]], ["kaefig_auf", [["schaden_alle", "x"]]]]},
	"gute_pflege": {},
	"ueberall": {},
}
