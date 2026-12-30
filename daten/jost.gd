class_name Jost
## Jost Aschenbrenner, Koehler: 84 Karten, naemlich 3 Grundkarten, je Ader 18, 12 Bruecken, 11 allgemeine, 4 legendaere. Dazu kommen die Karten fuer alle (fuer_alle.gd).
## Seine Hand bleibt liegen, und jede Karte darauf wird heisser (siehe glut.gd). Aufbau der Eintraege wie in marthe.gd.
## hastig = wird je Zug zwei Stufen heisser, kuehl = wird nie heiss, waermer = kostet auch mit Hauptwert je Stufe 1 weniger, in_meiler = legt sich nach dem Ausspielen selbst in den Meiler.
const LEBEN := 72
const START := ["stochern", "stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "mantel_zu", "abwarten", "schuerhaken", "einschichten"]

const KARTEN := {
	# --- Grundkarten ---
	"stochern": {"name": "Stochern", "art": "angriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "einer", "w": {"s": 6}, "plus": {"s": 9}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"mantel_zu": {"name": "Mantel zu", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 6}, "plus": {"d": 9}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"abwarten": {"name": "Abwarten", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 3, "n": 1}, "plus": {"d": 6}, "tun": [["deckung", "d"], ["ziehen", "n"]], "text": "{d} Deckung. Ziehe {n} Karte."},

	# --- Glut ---
	"schuerhaken": {"name": "Schürhaken", "art": "angriff", "kosten": 1, "ader": ["glut"], "rang": "h", "ziel": "einer", "w": {"s": 7}, "plus": {"s": 10}, "tun": [["schuerhaken", "s"]], "text": "{s} Schaden. Weißglühend: an alle Gegner."},
	"anfachen": {"name": "Anfachen", "art": "handgriff", "kosten": 0, "ader": ["glut"], "rang": "h", "ziel": "selbst", "w": {"n": 1, "g": 1}, "plus": {"g": 2}, "tun": [["fache_an", "n", "g"]], "text": "Wähle {n} Handkarte: Sie wird {g} Stufe heißer."},
	"heisses_eisen": {"name": "Heißes Eisen", "art": "angriff", "kosten": 2, "ader": ["glut"], "rang": "h", "ziel": "einer", "hastig": true, "w": {"s": 13}, "plus": {"s": 17}, "tun": [["schaden", "s"]], "text": "{s} Schaden. Wird doppelt so schnell heiß."},
	"schmieden": {"name": "Schmieden", "art": "angriff", "kosten": 1, "ader": ["glut"], "rang": "h", "ziel": "einer", "w": {"s": 7, "n": 1, "g": 1}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["fache_an", "n", "g"]], "text": "{s} Schaden. Wähle {n} Handkarte: Sie wird {g} Stufe heißer."},
	"gluehender_nagel": {"name": "Glühender Nagel", "art": "angriff", "kosten": 1, "ader": ["glut"], "rang": "h", "ziel": "einer", "w": {"s": 5, "j": 2}, "plus": {"s": 6, "j": 3}, "tun": [["nagel", "s", "j"]], "text": "{s} Schaden, +{j} je heiße Handkarte."},
	"ofentuer": {"name": "Ofentür", "art": "handgriff", "kosten": 1, "ader": ["glut"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 3}, "plus": {"d": 6, "j": 4}, "tun": [["ofentuer", "d", "j"]], "text": "{d} Deckung, +{j} je heiße Handkarte."},
	"zange": {"name": "Zange", "art": "handgriff", "kosten": 0, "ader": ["glut"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "n": 2}, "plus": {"d": 7, "n": 3}, "tun": [["deckung", "d"], ["zange", "n"]], "text": "{d} Deckung. Wähle bis zu {n} Handkarten: Sie werden am Zugende nicht heißer."},
	"nachlegen": {"name": "Nachlegen", "art": "handgriff", "kosten": 1, "ader": ["glut"], "rang": "h", "ziel": "selbst", "w": {"n": 2, "g": 1}, "plus": {"n": 3}, "tun": [["nachlegen", "n", "g"]], "text": "Ziehe {n} Karten. Sie sind schon {g} Stufe heiß."},
	"abschrecken": {"name": "Abschrecken", "art": "handgriff", "kosten": 0, "ader": ["glut"], "rang": "s", "ziel": "selbst", "w": {"n": 1, "j": 4}, "plus": {"j": 6}, "tun": [["abschrecken", "n", "j"]], "text": "Wähle {n} Handkarte: Sie wird kalt. Je Stufe {j} Deckung."},
	"blasebalg_treten": {"name": "Blasebalg treten", "art": "handgriff", "kosten": 1, "ader": ["glut"], "rang": "s", "ziel": "selbst", "w": {"g": 1}, "plus": {"kosten": 0}, "tun": [["fache_alle", "g"]], "text": "Alle Handkarten werden {g} Stufe heißer."},
	"funkenregen": {"name": "Funkenregen", "art": "angriff", "kosten": 1, "ader": ["glut"], "rang": "s", "ziel": "alle", "w": {"s": 4, "j": 2}, "plus": {"s": 5, "j": 3}, "tun": [["funkenregen", "s", "j"]], "text": "{s} Schaden an alle Gegner, +{j} je heiße Handkarte."},
	"amboss": {"name": "Auf den Amboss", "art": "angriff", "kosten": 2, "ader": ["glut"], "rang": "s", "ziel": "einer", "w": {"s": 12}, "plus": {"s": 16}, "tun": [["amboss", "s"]], "text": "{s} Schaden. Weißglühend: zweimal."},
	"durchgebrannt": {"name": "Durchgebrannt", "art": "schicht", "kosten": 1, "ader": ["glut"], "rang": "s", "ziel": "selbst", "w": {"n": 6}, "plus": {"n": 9}, "tun": [["schicht", "durchgebrannt", "n"]], "text": "Verbrennt eine deiner Karten: {n} Schaden an alle."},
	"nicht_anfassen": {"name": "Nicht anfassen", "art": "schicht", "kosten": 1, "ader": ["glut"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "nicht_anfassen", "n"]], "text": "Am Zugende: {n} Schaden an alle je weißglühende Handkarte."},
	"geduld": {"name": "Geduld", "art": "schicht", "kosten": 1, "ader": ["glut"], "rang": "s", "ziel": "selbst", "w": {"n": 1, "m": 2}, "plus": {"kosten": 0}, "tun": [["schicht", "geduld", "n"]], "text": "Hast du am Zugende höchstens {m} Karten gespielt: Im nächsten Zug {n} Licht mehr."},
	"feuerprobe": {"name": "Feuerprobe", "art": "angriff", "kosten": 3, "ader": ["glut"], "rang": "k", "ziel": "einer", "waermer": true, "w": {"s": 18}, "plus": {"s": 24}, "tun": [["schaden", "s"]], "text": "{s} Schaden. Kostet je Stufe 1 weniger."},
	"weissglut": {"name": "Weißglut", "art": "handgriff", "kosten": 2, "ader": ["glut"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"g": 3}, "plus": {"kosten": 1}, "tun": [["fache_alle", "g"]], "text": "Alle Handkarten werden weißglühend."},
	"zwei_feuer": {"name": "Zwei Eisen im Feuer", "art": "schicht", "kosten": 2, "ader": ["glut"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "zwei_feuer", "n"]], "text": "Die erste weißglühende Karte jedes Zuges wirkt zweimal."},

	# --- Meiler ---
	"einschichten": {"name": "Einschichten", "art": "handgriff", "kosten": 0, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["einlegen", "n"]], "text": "{d} Deckung. Lege {n} Handkarte in den Meiler."},
	"holzstoss": {"name": "Holzstoß", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 7, "n": 2}, "plus": {"d": 10}, "tun": [["deckung", "d"], ["einlegen", "n"]], "text": "{d} Deckung. Lege bis zu {n} Handkarten in den Meiler."},
	"erdmantel": {"name": "Erdmantel", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "j": 3}, "plus": {"d": 7, "j": 4}, "tun": [["erdmantel", "d", "j"]], "text": "{d} Deckung, +{j} je Karte im Meiler."},
	"meilerstoss": {"name": "Kohlenmeißel", "art": "angriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "einer", "w": {"s": 6, "j": 3}, "plus": {"s": 7, "j": 5}, "tun": [["meilerstoss", "s", "j"]], "text": "{s} Schaden, +{j} je Karte im Meiler."},
	"kienholz": {"name": "Kienholz", "art": "angriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "einer", "in_meiler": true, "w": {"s": 6}, "plus": {"s": 9}, "tun": [["schaden", "s"]], "text": "{s} Schaden. Legt sich danach selbst in den Meiler."},
	"nachtwache": {"name": "Nachtwache", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 6, "n": 1}, "plus": {"d": 9}, "tun": [["deckung", "d"], ["nachtwache", "n"]], "text": "{d} Deckung. Die oberste Karte deines Ziehstapels kommt in den Meiler."},
	"stammholz": {"name": "Stammholz", "art": "angriff", "kosten": 3, "ader": ["meiler"], "rang": "h", "ziel": "einer", "w": {"s": 24}, "plus": {"s": 31}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"dicke_rinde": {"name": "Dicke Rinde", "art": "handgriff", "kosten": 3, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 22}, "plus": {"d": 29}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"luftloch": {"name": "Luftloch", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "h", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["luftloch", "n"]], "text": "{d} Deckung. Alles im Meiler ist {n} Zug früher fertig."},
	"aufbrechen": {"name": "Aufbrechen", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "selbst", "w": {}, "plus": {"kosten": 0}, "tun": [["aufbrechen"]], "text": "Alles im Meiler ist jetzt fertig."},
	"umstossen": {"name": "Umstoßen", "art": "angriff", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "alle", "w": {"s": 9}, "plus": {"s": 13}, "tun": [["umstossen", "s"]], "text": "Räumt den Meiler auf die Ablage: je Karte {s} Schaden an alle."},
	"holz_vor_huette": {"name": "Holz vor der Hütte", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["huette", "n"]], "text": "{n} zufällige Karten aus der Ablage kommen in den Meiler."},
	"langer_brand": {"name": "Langer Brand", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["langer_brand", "n"]], "text": "Lege {n} Handkarte in den Meiler. Sie braucht einen Zug länger und wirkt dafür zweimal."},
	"grasnarbe": {"name": "Grasnarbe", "art": "schicht", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "grasnarbe", "n"]], "text": "Am Zugende: {n} Deckung je Karte im Meiler."},
	"breiter_grund": {"name": "Breiter Grund", "art": "schicht", "kosten": 1, "ader": ["meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "breiter_grund", "n"]], "text": "In den Meiler passt {n} Karte mehr."},
	"holzkohle": {"name": "Gute Kohle", "art": "schicht", "kosten": 2, "ader": ["meiler"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "holzkohle", "n"]], "text": "Kommt eine Karte aus dem Meiler: ziehe {n}."},
	"koehlerhuette": {"name": "Köhlerhütte", "art": "schicht", "kosten": 2, "ader": ["meiler"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "koehlerhuette", "n"]], "text": "Zu Beginn deines Zuges kommt die oberste Karte deines Ziehstapels in den Meiler."},
	"meisterstueck": {"name": "Meisterstück", "art": "handgriff", "kosten": 1, "ader": ["meiler"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["meisterstueck", "n"]], "text": "Wähle {n} Handkarte: Kopien davon füllen jeden freien Platz im Meiler."},

	# --- Rauch ---
	"nasses_laub": {"name": "Nasses Laub", "art": "handgriff", "kosten": 1, "ader": ["rauch"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "q": 2}, "plus": {"d": 6, "q": 3}, "tun": [["deckung", "d"], ["rauch", "q"]], "text": "{d} Deckung. {q} Rauch."},
	"husten": {"name": "Husten", "art": "angriff", "kosten": 1, "ader": ["rauch"], "rang": "h", "ziel": "alle", "w": {"j": 2}, "plus": {"j": 3}, "tun": [["husten", "j"]], "text": "Aller Rauch ist weg: je Rauch {j} Schaden an alle."},
	"pfeife_stopfen": {"name": "Pfeife stopfen", "art": "handgriff", "kosten": 0, "ader": ["rauch"], "rang": "h", "ziel": "selbst", "w": {"q": 1, "n": 1}, "plus": {"q": 3}, "tun": [["rauch", "q"], ["ziehen", "n"]], "text": "{q} Rauch. Ziehe {n} Karte."},
	"aus_dem_qualm": {"name": "Aus dem Qualm", "art": "angriff", "kosten": 1, "ader": ["rauch"], "rang": "h", "ziel": "einer", "w": {"s": 6, "j": 1}, "plus": {"s": 7, "j": 2}, "tun": [["qualm", "s", "j"]], "text": "{s} Schaden, +{j} je Rauch."},
	"verheizen": {"name": "Verheizen", "art": "handgriff", "kosten": 0, "ader": ["rauch"], "rang": "h", "ziel": "selbst", "w": {"v": 1, "n": 1}, "plus": {"n": 2}, "tun": [["verbrenne", "v", [["ziehen", "n"]]]], "text": "Verbrenne {v} Handkarte. Ziehe {n}."},
	"rauchwand": {"name": "Rauchwand", "art": "handgriff", "kosten": 2, "ader": ["rauch"], "rang": "h", "ziel": "selbst", "w": {"d": 7, "q": 4}, "plus": {"d": 9, "q": 6}, "tun": [["deckung", "d"], ["rauch", "q"]], "text": "{d} Deckung. {q} Rauch."},
	"rauchfahne": {"name": "Rauchfahne", "art": "handgriff", "kosten": 1, "ader": ["rauch"], "rang": "h", "ziel": "einer", "w": {"q": 2, "n": 1}, "plus": {"n": 2}, "tun": [["rauch", "q"], ["g_blendung", "n"]], "text": "{q} Rauch. Blendet das Ziel {n}-mal."},
	"brandschlag": {"name": "Brandschlag", "art": "angriff", "kosten": 1, "ader": ["rauch"], "rang": "h", "ziel": "einer", "w": {"s": 7, "v": 1}, "plus": {"s": 10}, "tun": [["schaden", "s"], ["verbrenne", "v"]], "text": "{s} Schaden. Verbrenne {v} Handkarte."},
	"was_ich_nicht_sehe": {"name": "Was ich nicht sehe", "art": "angriff", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "einer", "w": {"s": 8, "ab": 8}, "plus": {"s": 11}, "tun": [["nicht_sehe", "s", "ab"]], "text": "{s} Schaden. Ab {ab} Rauch doppelt."},
	"aschehaufen": {"name": "Aschehaufen", "art": "angriff", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "einer", "w": {"s": 5, "j": 2}, "plus": {"s": 6, "j": 3}, "tun": [["aschehaufen", "s", "j"]], "text": "{s} Schaden, +{j} je Karte, die dir in diesem Kampf verbrannt ist."},
	"raeuchern": {"name": "Räuchern", "art": "handgriff", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "alle", "w": {"q": 2, "n": 1}, "plus": {"n": 2}, "tun": [["rauch", "q"], ["g_muerbe", "n"]], "text": "{q} Rauch. Macht alle Gegner {n}-mal mürbe."},
	"verdichten": {"name": "Decke drauf", "art": "handgriff", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 0}, "tun": [["rauch_doppelt"]], "text": "Verdoppelt deinen Rauch."},
	"frische_luft": {"name": "Frische Luft", "art": "handgriff", "kosten": 0, "ader": ["rauch"], "rang": "s", "ziel": "selbst", "w": {"m": 4, "n": 1}, "plus": {"m": 3}, "tun": [["frische_luft", "m", "n"]], "text": "Aller Rauch ist weg: je {m} Rauch {n} Licht."},
	"stickluft": {"name": "Stickluft", "art": "angriff", "kosten": 2, "ader": ["rauch"], "rang": "s", "ziel": "einer", "w": {"j": 3}, "plus": {"j": 4}, "tun": [["stickluft", "j"]], "text": "{j} Schaden je Rauch. Der Rauch bleibt."},
	"dicke_luft": {"name": "Dicke Luft", "art": "schicht", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["schicht", "dicke_luft", "n"]], "text": "Zu Beginn deines Zuges: {n} Rauch."},
	"asche_im_bart": {"name": "Asche im Bart", "art": "schicht", "kosten": 1, "ader": ["rauch"], "rang": "s", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "asche_im_bart", "n"]], "text": "Verbrennt eine deiner Karten: {n} Deckung."},
	"schwefel": {"name": "Schwefel", "art": "schicht", "kosten": 3, "ader": ["rauch"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 2}, "tun": [["schicht", "schwefel", "n"]], "text": "Am Zugende: {n} Schaden an alle je Rauch."},
	"aus_der_asche": {"name": "Aus der Asche", "art": "handgriff", "kosten": 1, "ader": ["rauch"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 2}, "plus": {"n": 3}, "tun": [["aus_der_asche", "n"]], "text": "Hole bis zu {n} verbrannte Karten auf die Hand. Sie sind weißglühend."},

	# --- Bruecken ---
	"glutnest": {"name": "Glutnest", "art": "schicht", "kosten": 1, "ader": ["glut", "meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "glutnest", "n"]], "text": "Kommt eine Karte aus dem Meiler: Alle anderen Handkarten werden {n} Stufe heißer."},
	"offener_meiler": {"name": "Offener Meiler", "art": "angriff", "kosten": 1, "ader": ["glut", "meiler"], "rang": "s", "ziel": "einer", "w": {"s": 6}, "plus": {"s": 8}, "tun": [["offener_meiler", "s"]], "text": "{s} Schaden, noch einmal je Karte im Meiler."},
	"heiss_einlegen": {"name": "Heiß einlegen", "art": "handgriff", "kosten": 0, "ader": ["glut", "meiler"], "rang": "s", "ziel": "selbst", "w": {"n": 1, "j": 5}, "plus": {"j": 7}, "tun": [["heiss_einlegen", "n", "j"]], "text": "Lege {n} Handkarte in den Meiler. War sie heiß: je Stufe {j} Deckung."},
	"kohlenbrenner": {"name": "Kohlenbrenner", "art": "angriff", "kosten": 1, "ader": ["glut", "meiler"], "rang": "s", "ziel": "einer", "w": {"s": 8, "g": 1}, "plus": {"s": 11}, "tun": [["kohlenbrenner", "s", "g"]], "text": "{s} Schaden. Je Karte im Meiler wird eine zufällige Handkarte {g} Stufe heißer."},
	"feuerschlucker": {"name": "Feuerschlucker", "art": "angriff", "kosten": 1, "ader": ["glut", "rauch"], "rang": "s", "ziel": "einer", "w": {"v": 1, "s": 6, "j": 6}, "plus": {"s": 8, "j": 8}, "tun": [["verbrenne", "v", [["feuerschlucker", "s", "j"]]]], "text": "Verbrenne {v} Handkarte: {s} Schaden, +{j} je Stufe, die sie heiß war."},
	"ueberhitzt": {"name": "Überhitzt", "art": "handgriff", "kosten": 0, "ader": ["glut", "rauch"], "rang": "s", "ziel": "selbst", "w": {"l": 1, "q": 1}, "plus": {"q": 3}, "tun": [["ueberhitzt", "l", "q"]], "text": "Alle weißglühenden Handkarten verbrennen: je Karte {l} Licht und noch {q} Rauch."},
	"funken_im_qualm": {"name": "Funken im Qualm", "art": "schicht", "kosten": 1, "ader": ["glut", "rauch"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "funken_im_qualm", "n"]], "text": "Verbrennt eine deiner Karten: {n} zufällige Handkarte wird weißglühend."},
	"brandgeruch": {"name": "Brandgeruch", "art": "angriff", "kosten": 1, "ader": ["glut", "rauch"], "rang": "s", "ziel": "einer", "w": {"s": 7, "q": 1}, "plus": {"s": 9, "q": 2}, "tun": [["schaden", "s"], ["brandgeruch", "q"]], "text": "{s} Schaden. Je Stufe, die sie heiß ist, {q} Rauch."},
	"schwelbrand": {"name": "Schwelbrand", "art": "schicht", "kosten": 1, "ader": ["meiler", "rauch"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "schwelbrand", "n"]], "text": "Am Zugende: {n} Rauch je Karte im Meiler."},
	"rauchfang": {"name": "Rauchfang", "art": "handgriff", "kosten": 1, "ader": ["meiler", "rauch"], "rang": "s", "ziel": "selbst", "w": {"q": 2, "n": 1, "k": 1}, "plus": {"q": 3}, "tun": [["rauch", "q"], ["ziehen", "k"], ["einlegen", "n"]], "text": "{q} Rauch. Ziehe {k} Karte. Lege {n} Handkarte in den Meiler."},
	"zugedeckt": {"name": "Zugedeckt", "art": "handgriff", "kosten": 1, "ader": ["meiler", "rauch"], "rang": "s", "ziel": "selbst", "w": {"d": 5, "q": 1}, "plus": {"d": 8, "q": 1}, "tun": [["deckung", "d"], ["zugedeckt", "q"]], "text": "{d} Deckung. {q} Rauch je Karte im Meiler."},
	"meilerbrand": {"name": "Meilerbrand", "art": "angriff", "kosten": 2, "ader": ["meiler", "rauch"], "rang": "k", "ziel": "alle", "w": {"s": 9}, "plus": {"s": 13}, "tun": [["meilerbrand", "s"]], "text": "Alles im Meiler verbrennt: je Karte {s} Schaden an alle."},

	# --- Allgemein ---
	"handwaerme": {"name": "Hände am Feuer", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 6, "n": 1}, "plus": {"d": 9}, "tun": [["deckung", "d"], ["fache_heisseste", "n"]], "text": "{d} Deckung. Deine kälteste Handkarte wird {n} Stufe heißer."},
	"kienspan": {"name": "Kienspan", "art": "handgriff", "kosten": 0, "ader": [], "rang": "h", "ziel": "selbst", "einmalig": true, "w": {"n": 2}, "plus": {"n": 3}, "tun": [["licht", "n"]], "text": "{n} Licht."},
	"weg_da": {"name": "Weg da", "art": "angriff", "kosten": 2, "ader": [], "rang": "h", "ziel": "einer", "w": {"s": 12, "n": 1}, "plus": {"s": 16}, "tun": [["schaden", "s"], ["g_blendung", "n"]], "text": "{s} Schaden. Blendet das Ziel {n}-mal."},
	"zweiter_mantel": {"name": "Zweiter Mantel", "art": "handgriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "kuehl": true, "w": {"d": 10}, "plus": {"d": 14}, "tun": [["deckung", "d"]], "text": "{d} Deckung. Wird nicht heiß."},
	"suppe": {"name": "Aufgewärmte Suppe", "art": "handgriff", "kosten": 1, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "kuehl": true, "w": {"n": 7}, "plus": {"n": 10}, "tun": [["heilen", "n"]], "text": "Heile {n} Leben. Wird nicht heiß."},
	"haken_ruck": {"name": "Haken und Ruck", "art": "angriff", "kosten": 2, "ader": [], "rang": "k", "ziel": "einer", "w": {"s": 11, "m": 2}, "plus": {"s": 14}, "tun": [["schaden", "s", "m"]], "text": "{m}-mal {s} Schaden."},
	"hand_ins_feuer": {"name": "Hand ins Feuer", "art": "handgriff", "kosten": 0, "ader": [], "rang": "s", "ziel": "selbst", "w": {"v": 3, "g": 1}, "plus": {"v": 1}, "tun": [["aderlass", "v"], ["fache_alle", "g"]], "text": "Verliere {v} Leben. Alle Handkarten werden {g} Stufe heißer."},
	# --- vom Brandmal ---
	"brandnarbe": {"name": "Brandnarbe", "art": "angriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "einer", "w": {"s": 7, "j": 3}, "plus": {"s": 12}, "tun": [["brandnarbe", "s", "j"]], "text": "{s} Schaden, +{j} je Brandmal."},
	"noch_ein_scheit": {"name": "Noch ein Scheit", "art": "handgriff", "kosten": 0, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 2, "t": 1}, "plus": {"n": 4}, "tun": [["ziehen", "n"], ["licht_voll"], ["brandmal", "t"]], "text": "Ziehe {n} Karten. Dein Licht ist wieder voll. {t} Brandmal."},
	"zu_asche": {"name": "Zu Asche", "art": "angriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "einer", "einmalig": true, "w": {"n": 16, "q": 4}, "plus": {"n": 24}, "tun": [["zu_asche", "n", "q"]], "text": "Hat das Ziel höchstens {n} Leben, zerfällt es: {q} Rauch."},
	"kohlen_holen": {"name": "Kastanien aus dem Feuer", "art": "handgriff", "kosten": 1, "ader": [], "rang": "h", "ziel": "selbst", "w": {"d": 5, "n": 1}, "plus": {"d": 8}, "tun": [["deckung", "d"], ["erinnere", "n"]], "text": "{d} Deckung. Hole {n} Karte aus der Ablage."},
	# --- legendaer (rang l): nur vom Waechter, selten von einem Brocken, siehe lauf.gd ---
	"alles_ins_feuer": {"name": "Alles ins Feuer", "art": "angriff", "kosten": 3, "ader": ["glut"], "rang": "l", "ziel": "alle", "einmalig": true, "w": {"n": 3}, "plus": {"n": 4}, "tun": [["alles_ins_feuer", "n"]], "text": "Deine ganze Hand verbrennt: {n} Schaden an alle je Karte und je Stufe Glut."},
	"ewiges_feuer": {"name": "Das ewige Feuer", "art": "schicht", "kosten": 2, "ader": ["rauch"], "rang": "l", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "ewiges_feuer", "n"]], "text": "Die erste Karte, die in einem Zug verbrennt, kommt kalt auf deine Hand zurück."},
	"koehlerfest": {"name": "Köhlerfest", "art": "handgriff", "kosten": 2, "ader": ["meiler"], "rang": "l", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 1}, "tun": [["koehlerfest"]], "text": "Alles im Meiler ist sofort fertig. Dann füllt er sich vom Ziehstapel."},
	"blosse_haende": {"name": "Mit bloßen Händen", "art": "angriff", "kosten": 2, "ader": [], "rang": "l", "ziel": "alle", "einmalig": true, "w": {"s": 10, "j": 4}, "plus": {"s": 14, "j": 5}, "tun": [["blosse_haende", "s", "j"], ["noch_einmal", "feuer_weg"]], "text": "{s} Schaden an alle, +{j} je Brandmal. Du darfst noch einmal etwas ins Feuer werfen."},
}

## Was eine Schicht tut, solange sie liegt. "x" ist ihre Staerke. Breiter Grund wirkt direkt in glut.gd, Zwei Eisen in kampf.gd.
const SCHICHTEN := {
	"durchgebrannt": {"haken": [["verbrannt", [["schaden_alle", "x"]]]]},
	"nicht_anfassen": {"haken": [["zugende", [["nicht_anfassen", "x"]]]]},
	"geduld": {"haken": [["zugende", [["geduld", "x"]]]]},
	"zwei_feuer": {},
	"grasnarbe": {"haken": [["zugende", [["grasnarbe", "x"]]]]},
	"breiter_grund": {},
	"holzkohle": {"haken": [["meiler_fertig", [["ziehen", "x"]]]]},
	"koehlerhuette": {"haken": [["zugstart", [["nachtwache", "x"]]]]},
	"dicke_luft": {"haken": [["zugstart", [["rauch", "x"]]]]},
	"asche_im_bart": {"haken": [["verbrannt", [["deckung", "x"]]]]},
	"schwefel": {"haken": [["zugende", [["schwefel", "x"]]]]},
	"glutnest": {"haken": [["meiler_fertig", [["fache_alle", "x"]]]]},
	"funken_im_qualm": {"haken": [["verbrannt", [["funken_im_qualm", "x"]]]]},
	"schwelbrand": {"haken": [["zugende", [["schwelbrand", "x"]]]]},
	"ewiges_feuer": {"haken": [["verbrannt", [["ewiges_feuer", "x"]]]]},
}
