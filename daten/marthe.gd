class_name Marthe
## Marthe Kolk, Hauerin: 75 Karten, naemlich 3 Grundkarten, je Ader 18, 12 Bruecken, 6 allgemeine. Dazu kommen die Karten fuer alle (fuer_alle.gd).
## rang: g Grundkarte, h haeufig, s selten, k kostbar. ziel: einer, alle, selbst.
## w = Werte, plus = was sich beim Schaerfen aendert. tun verweist mit Namen auf w.
const LEBEN := 76
const START := ["hauen", "hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "anreissen", "strebe"]

const KARTEN := {
	# --- Grundkarten ---
	"hauen": {"name": "Hauen", "art": "angriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "einer", "w": {"s": 7}, "plus": {"s": 10}, "tun": [["schaden", "s"]], "text": "{s} Schaden."},
	"ducken": {"name": "Ducken", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 6}, "plus": {"d": 9}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"durchatmen": {"name": "Durchatmen", "art": "handgriff", "kosten": 1, "ader": [], "rang": "g", "ziel": "selbst", "w": {"d": 4, "n": 1}, "plus": {"d": 7}, "tun": [["deckung", "d"], ["ziehen", "n"]], "text": "{d} Deckung. Ziehe {n} Karte."},

	# --- Risse ---
	"anreissen": {"name": "Anreißen", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"s": 5, "r": 3}, "plus": {"s": 7, "r": 4}, "tun": [["schaden", "s"], ["risse", "r"]], "text": "{s} Schaden. {r} Risse."},
	"haarriss": {"name": "Haarriss", "art": "angriff", "kosten": 0, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"s": 2, "r": 2}, "plus": {"s": 3, "r": 3}, "tun": [["schaden", "s"], ["risse", "r"]], "text": "{s} Schaden. {r} Risse."},
	"durchbruch": {"name": "Durchbruch", "art": "angriff", "kosten": 2, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"j": 5}, "plus": {"j": 6}, "tun": [["bruch", "j"]], "text": "Bruch: {j} Schaden je Riss."},
	"kurze_schlaege": {"name": "Kurze Schläge", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"s": 3, "m": 3}, "plus": {"m": 4}, "tun": [["schaden", "s", "m"]], "text": "{m}-mal {s} Schaden."},
	"abklopfen": {"name": "Abklopfen", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "alle", "w": {"d": 6, "r": 2}, "plus": {"d": 8, "r": 3}, "tun": [["deckung", "d"], ["risse_alle", "r"]], "text": "{d} Deckung. {r} Risse auf alle Gegner."},
	"keil": {"name": "Keil", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "einer", "einmalig": true, "w": {}, "plus": {"kosten": 0}, "tun": [["keil"]], "text": "Verdoppelt die Risse eines Gegners."},
	"nachsetzen": {"name": "Nachsetzen", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "einer", "w": {"s": 8, "ab": 8}, "plus": {"s": 11}, "tun": [["nachsetzen", "s", "ab"]], "text": "{s} Schaden. Ab {ab} Rissen doppelt."},
	"klueftung": {"name": "Klüftung", "art": "schicht", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 4}, "tun": [["schicht", "klueftung", "n"]], "text": "Zu Beginn deines Zuges: {n} Risse auf alle Gegner."},
	"absplittern": {"name": "Absplittern", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "einer", "w": {"j": 3}, "plus": {"j": 4}, "tun": [["absplittern", "j"]], "text": "Bruch: {j} Schaden und 1 Deckung je Riss."},
	"sollbruch": {"name": "Sollbruchstelle", "art": "schicht", "kosten": 2, "ader": ["risse"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "sollbruch", "n"]], "text": "Nach jedem Bruch: {n} Licht, ziehe {n} Karte."},
	"bergschlag": {"name": "Bergschlag", "art": "angriff", "kosten": 3, "ader": ["risse"], "rang": "k", "ziel": "einer", "w": {"j": 5, "ab": 15}, "plus": {"j": 7}, "tun": [["bergschlag", "j", "ab"]], "text": "Bruch: {j} Schaden je Riss. Ab {ab} Rissen trifft er alle Gegner."},
	"spaltkeil": {"name": "Spaltkeil", "art": "angriff", "kosten": 2, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"s": 10, "r": 5}, "plus": {"s": 13, "r": 7}, "tun": [["schaden", "s"], ["risse", "r"]], "text": "{s} Schaden. {r} Risse."},
	"horchen": {"name": "Horchen", "art": "handgriff", "kosten": 0, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"r": 2, "n": 1}, "plus": {"r": 4}, "tun": [["risse", "r"], ["ziehen", "n"]], "text": "{r} Risse. Ziehe {n} Karte."},
	"feine_spalten": {"name": "Feine Spalten", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "alle", "w": {"s": 4, "r": 2}, "plus": {"s": 6, "r": 3}, "tun": [["treffer_alle", "s"], ["risse_alle", "r"]], "text": "{s} Schaden und {r} Risse für alle Gegner."},
	"teilbruch": {"name": "Teilbruch", "art": "angriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"j": 5}, "plus": {"j": 7}, "tun": [["teilbruch", "j"]], "text": "Bruch, aber nur mit der Hälfte der Risse: {j} Schaden je Riss."},
	"ausbreiten": {"name": "Ausbreiten", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "einer", "w": {"r": 4}, "plus": {"r": 7}, "tun": [["risse", "r"], ["ausbreiten"]], "text": "{r} Risse. Alle anderen Gegner bekommen dann so viele Risse, wie dieser hat."},
	"nachbeben": {"name": "Nachbeben", "art": "schicht", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "nachbeben", "n"]], "text": "Am Zugende nimmt der Gegner mit den meisten Rissen halb so viel Schaden, wie er Risse hat."},
	"ins_mark": {"name": "Bis ins Mark", "art": "angriff", "kosten": 2, "ader": ["risse"], "rang": "k", "ziel": "einer", "w": {"j": 2}, "plus": {"j": 3}, "tun": [["kernriss", "j"]], "text": "{j} Schaden je Riss. Die Risse bleiben."},
	"gesteinsprobe": {"name": "Gesteinsprobe", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "h", "ziel": "einer", "w": {"r": 5, "n": 3}, "plus": {"r": 7}, "tun": [["risse", "r"], ["vorausschau", "n"]], "text": "{r} Risse. Vorausschau {n}."},
	"spaltblick": {"name": "Spaltblick", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 0}, "tun": [["entdecke", "risse"]], "text": "Entdecke eine Karte mit Rissen. Sie kostet nichts."},
	"riss_ernte": {"name": "Riss-Ernte", "art": "handgriff", "kosten": 1, "ader": ["risse"], "rang": "s", "ziel": "einer", "w": {"n": 1, "r": 8}, "plus": {"r": 11}, "tun": [["risse", "r"], ["verbrauche", "n"]], "text": "{r} Risse. Verbrauche {n} Karte deiner Hand."},

	# --- Stuetzen ---
	"strebe": {"name": "Strebe", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"n": 7}, "plus": {"n": 10}, "tun": [["stuetze", "n"]], "text": "Stütze mit {n}."},
	"nachkeilen": {"name": "Nachkeilen", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["staerke", "n"]], "text": "Alle Stützen +{n}."},
	"rauben": {"name": "Rauben", "art": "angriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "alle", "w": {"b": 0}, "plus": {"b": 3}, "tun": [["rauben", "b"]], "text": "Reißt deine stärkste Stütze ein: ihre Stärke +{b}, mal Anzahl deiner Stützen, als Schaden an alle."},
	"schulterstoss": {"name": "Schulterstoß", "art": "angriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "einer", "w": {"s": 7, "p": 4}, "plus": {"s": 8, "p": 6}, "tun": [["schulterstoss", "s", "p"]], "text": "{s} Schaden, +{p} je Stütze."},
	"verzug": {"name": "Verzug", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "n": 4}, "plus": {"d": 5, "n": 6}, "tun": [["deckung", "d"], ["stuetze", "n"]], "text": "{d} Deckung. Stütze mit {n}."},
	"tuerstock": {"name": "Türstock", "art": "handgriff", "kosten": 2, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 7, "m": 2}, "plus": {"n": 10}, "tun": [["stuetze", "n", "m"]], "text": "{m} Stützen mit {n}."},
	"gewoelbe": {"name": "Gewölbe", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"d": 6, "v": 14}, "plus": {"d": 8, "v": 19}, "tun": [["gewoelbe", "d", "v"]], "text": "{d} Deckung. Ab 3 Stützen stattdessen {v}."},
	"zimmerung": {"name": "Zimmerung", "art": "schicht", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "zimmerung", "n"]], "text": "Stützen splittern um {n} weniger."},
	"einsturz": {"name": "Einsturz", "art": "angriff", "kosten": 2, "ader": ["stuetzen"], "rang": "s", "ziel": "alle", "w": {"f": 2}, "plus": {"kosten": 1}, "tun": [["einsturz", "f"]], "text": "Reißt alle Stützen ein: ihre Stärke mal {f} als Schaden an alle."},
	"grundpfeiler": {"name": "Grundpfeiler", "art": "schicht", "kosten": 2, "ader": ["stuetzen"], "rang": "k", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "grundpfeiler", "n"]], "text": "Zu Beginn deines Zuges: Stütze mit {n}."},
	"widerlager": {"name": "Widerlager", "art": "schicht", "kosten": 2, "ader": ["stuetzen"], "rang": "k", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "widerlager", "n"]], "text": "Am Zugende: {n} Schaden an alle je Stütze."},
	"schwerer_stempel": {"name": "Schwerer Stempel", "art": "handgriff", "kosten": 2, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"n": 16}, "plus": {"n": 21}, "tun": [["stuetze", "n"]], "text": "Stütze mit {n}."},
	"balkenwurf": {"name": "Balkenwurf", "art": "angriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "einer", "w": {"s": 5}, "plus": {"s": 9}, "tun": [["balkenwurf", "s"]], "text": "{s} Schaden und noch einmal so viel, wie deine stärkste Stütze stark ist."},
	"umsetzen": {"name": "Umsetzen", "art": "handgriff", "kosten": 0, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"b": 2}, "plus": {"b": 6}, "tun": [["umlegen", "b"]], "text": "Nimmt deine schwächste Stütze weg: Deckung in ihrer Stärke +{b}, ziehe 1 Karte."},
	"flechtwerk": {"name": "Flechtwerk", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["flechtwerk", "n"]], "text": "Jede Stütze wird je Stütze um {n} stärker."},
	"junge_triebe": {"name": "Junge Triebe", "art": "schicht", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "junge_triebe", "n"]], "text": "Am Zugende: deine schwächste Stütze +{n}."},
	"ramme": {"name": "Stützenramme", "art": "angriff", "kosten": 2, "ader": ["stuetzen"], "rang": "s", "ziel": "einer", "w": {"p": 60}, "plus": {"p": 85}, "tun": [["ramme", "p"]], "text": "Trifft einmal je Stütze mit {p} % ihrer Stärke. Die Stützen bleiben stehen."},
	"bollwerk": {"name": "Bollwerk", "art": "handgriff", "kosten": 2, "ader": ["stuetzen"], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 1}, "tun": [["bollwerk"]], "text": "Verdoppelt alle Stützen."},
	"richtschnur": {"name": "Richtschnur", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"s": 6, "n": 2}, "plus": {"s": 9}, "tun": [["stuetze", "s"], ["vorausschau", "n"]], "text": "Stütze mit {s}. Vorausschau {n}."},
	"bauplan": {"name": "Bauplan", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {}, "plus": {"kosten": 0}, "tun": [["entdecke", "stuetzen"]], "text": "Entdecke eine Karte mit Stützen. Sie kostet nichts."},
	"einspannen": {"name": "Einspannen", "art": "handgriff", "kosten": 0, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["spanne", "n"]], "text": "Wähle bis zu {n} deiner Handkarten: Sie bleiben am Zugende auf der Hand und kosten 1 weniger."},

	# --- Staub ---
	"schraemen": {"name": "Schrämen", "art": "angriff", "kosten": 1, "ader": ["staub"], "rang": "h", "ziel": "einer", "w": {"s": 13, "a": 2}, "plus": {"s": 17}, "tun": [["schaden", "s"], ["staub_ablage", "a"]], "text": "{s} Schaden. {a} Staub in die Ablage."},
	"wetterzug": {"name": "Wetterzug", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "h", "ziel": "selbst", "w": {"n": 2}, "plus": {"n": 3}, "tun": [["wetterzug", "n"]], "text": "Ziehe {n} Karten, für jeden gezogenen Staub eine mehr."},
	"schlagwetter": {"name": "Schlagwetter", "art": "angriff", "kosten": 2, "ader": ["staub"], "rang": "h", "ziel": "alle", "w": {"f": 3}, "plus": {"f": 4}, "tun": [["schlagwetter", "f"]], "text": "Aller Staub auf der Hand verpufft: {f} × Staub × Staub Schaden an alle."},
	"aufwirbeln": {"name": "Aufwirbeln", "art": "handgriff", "kosten": 0, "ader": ["staub"], "rang": "h", "ziel": "selbst", "w": {"a": 2, "n": 1}, "plus": {"n": 2}, "tun": [["staub_hand", "a"], ["ziehen", "n"]], "text": "{a} Staub auf die Hand. Ziehe {n}."},
	"grober_hieb": {"name": "Grober Hieb", "art": "angriff", "kosten": 2, "ader": ["staub"], "rang": "h", "ziel": "einer", "w": {"s": 24, "a": 3}, "plus": {"s": 31}, "tun": [["schaden", "s"], ["staub_ablage", "a"]], "text": "{s} Schaden. {a} Staub in die Ablage."},
	"staubtuch": {"name": "Staubtuch", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"d": 6, "j": 3}, "plus": {"d": 7, "j": 5}, "tun": [["staubtuch", "d", "j"]], "text": "{d} Deckung, +{j} je Staub auf der Hand."},
	"funkenschlag": {"name": "Funkenschlag", "art": "angriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "einer", "w": {"s": 6}, "plus": {"s": 8}, "tun": [["funken", "s"]], "text": "{s} Schaden, noch einmal je Staub auf der Hand."},
	"auskehren": {"name": "Auskehren", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {}, "plus": {"kosten": 0}, "tun": [["auskehren"]], "text": "Aller Staub auf der Hand verpufft. Ziehe ebenso viele Karten."},
	"russlunge": {"name": "Rußige Lunge", "art": "schicht", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "russlunge", "n"]], "text": "Immer wenn du Staub ziehst: {n} Schaden an alle."},
	"kettenzuendung": {"name": "Kettenzündung", "art": "angriff", "kosten": 3, "ader": ["staub"], "rang": "k", "ziel": "alle", "w": {"f": 2}, "plus": {"kosten": 2}, "tun": [["kette", "f"]], "text": "Aller Staub auf Hand und Ablage verpufft: {f} × Staub × Staub Schaden an alle."},
	"zweiter_atem": {"name": "Zweiter Atem", "art": "schicht", "kosten": 2, "ader": ["staub"], "rang": "k", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["schicht", "zweiter_atem", "n"]], "text": "Zu Beginn deines Zuges: {n} Licht und {n} Staub auf die Hand."},
	"kleine_flamme": {"name": "Kleine Flamme", "art": "angriff", "kosten": 1, "ader": ["staub"], "rang": "h", "ziel": "einer", "w": {"s": 7, "z": 9}, "plus": {"s": 9, "z": 12}, "tun": [["flamme", "s", "z"]], "text": "{s} Schaden. Lässt 1 Staub auf der Hand verpuffen: noch {z} Schaden."},
	"kohlensack": {"name": "Kohlensack", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "h", "ziel": "selbst", "w": {"d": 10, "a": 1}, "plus": {"d": 13}, "tun": [["deckung", "d"], ["staub_ablage", "a"]], "text": "{d} Deckung. {a} Staub in die Ablage."},
	"schwarze_faust": {"name": "Schwarze Faust", "art": "angriff", "kosten": 2, "ader": ["staub"], "rang": "h", "ziel": "einer", "w": {"s": 13, "j": 6}, "plus": {"s": 16, "j": 8}, "tun": [["faust", "s", "j"]], "text": "{s} Schaden, +{j} je Staub auf der Hand."},
	"tief_einatmen": {"name": "Tief einatmen", "art": "handgriff", "kosten": 0, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["einatmen"], ["ziehen", "n"]], "text": "Nimm allen Staub aus der Ablage auf die Hand. Ziehe {n}."},
	"russwolke": {"name": "Rußwolke", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "alle", "w": {"n": 2, "a": 1}, "plus": {"n": 3}, "tun": [["g_blendung", "n"], ["staub_hand", "a"]], "text": "Blendet alle Gegner {n}-mal. {a} Staub auf die Hand."},
	"staubteufel": {"name": "Staubteufel", "art": "schicht", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "staubteufel", "n"]], "text": "Am Zugende: {n} Schaden an alle je Staub auf deiner Hand."},
	"grubenbrand": {"name": "Grubenbrand", "art": "schicht", "kosten": 2, "ader": ["staub"], "rang": "k", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "grubenbrand", "n"]], "text": "Verpufft Staub: {n} Schaden an alle je Staub. Die Hälfte davon rieselt in die Ablage zurück."},
	"staubsichtung": {"name": "Staubsichtung", "art": "handgriff", "kosten": 0, "ader": ["staub"], "rang": "h", "ziel": "selbst", "w": {"n": 4, "a": 1}, "plus": {"n": 6}, "tun": [["staub_hand", "a"], ["vorausschau", "n"]], "text": "Vorausschau {n}. {a} Staub auf die Hand."},
	"flammenwahl": {"name": "Flammenwahl", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"v": 1, "n": 2, "a": 1}, "plus": {"n": 3}, "tun": [["verbrauche", "v", [["ziehen", "n"], ["staub_hand", "a"]]]], "text": "Verbrauche {v} Karte deiner Hand. Ziehe {n} Karten, {a} Staub auf die Hand."},
	"asche_zu_glut": {"name": "Asche zu Glut", "art": "handgriff", "kosten": 1, "ader": ["staub"], "rang": "s", "ziel": "selbst", "w": {"d": 3, "n": 1}, "plus": {"d": 4}, "tun": [["asche", "d"], ["erinnere", "n"]], "text": "Aller Staub auf der Hand verpufft: je Staub {d} Deckung. Hole {n} Karte aus der Ablage."},

	# --- Bruecken ---
	"gebirgsdruck": {"name": "Gebirgsdruck", "art": "schicht", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "gebirgsdruck", "n"]], "text": "Wer eine deiner Stützen trifft, bekommt {n} Risse."},
	"setzriss": {"name": "Setzriss", "art": "handgriff", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "alle", "w": {"b": 3, "n": 2}, "plus": {"b": 5, "n": 3}, "tun": [["stuetze", "b"], ["setzriss", "n"]], "text": "Stütze mit {b}. Je Stütze {n} Risse auf alle Gegner."},
	"verdaemmen": {"name": "Verdämmen", "art": "handgriff", "kosten": 1, "ader": ["stuetzen", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 6}, "plus": {"n": 9}, "tun": [["verdaemmen", "n"]], "text": "Aller Staub auf der Hand verpufft: je Staub alle Stützen +{n} und {n} Schaden an alle. Ohne Stütze entsteht eine."},
	"kohlenstoss": {"name": "Kohlenstoß", "art": "schicht", "kosten": 0, "ader": ["stuetzen", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "kohlenstoss", "n"]], "text": "Verschwindet eine Stütze: {n} Staub auf die Hand, ziehe {n}."},
	"bohrmehl": {"name": "Bohrmehl", "art": "schicht", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "bohrmehl", "n"]], "text": "Nach einem Bruch: 1 Deckung je Riss und {n} Staub auf die Hand je 3 Risse."},
	"sprengloch": {"name": "Sprengloch", "art": "angriff", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "einer", "w": {"r": 6, "j": 3}, "plus": {"j": 4}, "tun": [["sprengloch", "r", "j"]], "text": "Aller Staub auf der Hand verpufft: {r} Risse je Staub. Dann Bruch: {j} Schaden je Riss."},
	"felsanker": {"name": "Felsanker", "art": "handgriff", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "einer", "w": {"m": 13}, "plus": {"m": 20}, "tun": [["felsanker", "m"]], "text": "Eine Stütze, so stark wie die Risse des Ziels, höchstens {m}."},
	"kerbschlag": {"name": "Kerbschlag", "art": "angriff", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "einer", "w": {"s": 7, "r": 2}, "plus": {"s": 9, "r": 3}, "tun": [["kerbschlag", "s", "r"]], "text": "{s} Schaden. Je Stütze {r} Risse."},
	"russbalken": {"name": "Rußbalken", "art": "handgriff", "kosten": 1, "ader": ["stuetzen", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 6, "j": 4}, "plus": {"n": 8, "j": 5}, "tun": [["russbalken", "n", "j"]], "text": "Stütze mit {n}, +{j} je Staub auf der Hand."},
	"sprengkammer": {"name": "Sprengkammer", "art": "angriff", "kosten": 2, "ader": ["stuetzen", "staub"], "rang": "k", "ziel": "alle", "w": {}, "plus": {"kosten": 1}, "tun": [["sprengkammer"]], "text": "Reißt deine stärkste Stütze ein, aller Staub auf der Hand verpufft: Stärke × (1 + Staub) Schaden an alle."},
	"glutader": {"name": "Glutader", "art": "schicht", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "glutader", "n"]], "text": "Verpufft Staub: {n} Risse auf alle Gegner."},
	"zuendriss": {"name": "Zündriss", "art": "angriff", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "einer", "w": {"s": 7, "r": 3}, "plus": {"s": 9, "r": 4}, "tun": [["zuendriss", "s", "r"]], "text": "{s} Schaden. Je Staub auf der Hand {r} Risse."},

	# --- Allgemein ---
	"lampe": {"name": "Lampe hochdrehen", "art": "handgriff", "kosten": 0, "ader": [], "rang": "h", "ziel": "selbst", "einmalig": true, "w": {"n": 2}, "plus": {"n": 3}, "tun": [["licht", "n"]], "text": "{n} Licht."},
	"schichtwechsel": {"name": "Schichtwechsel", "art": "handgriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "w": {"n": 5}, "plus": {"n": 7}, "tun": [["neue_hand", "n"]], "text": "Lege die Hand ab. Ziehe {n} Karten."},
	"henkelmann": {"name": "Henkelmann", "art": "handgriff", "kosten": 1, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 7}, "plus": {"n": 10}, "tun": [["heilen", "n"]], "text": "Heile {n} Leben."},
	"felsfaust": {"name": "Felsfaust", "art": "angriff", "kosten": 2, "ader": [], "rang": "h", "ziel": "einer", "w": {"s": 15}, "plus": {"s": 20}, "tun": [["felsfaust", "s"]], "text": "{s} Schaden. Wucht zählt hier dreifach."},
	"roter_schal": {"name": "Roter Schal", "art": "handgriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "bleibt": true, "w": {"d": 9}, "plus": {"d": 13}, "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"drei_kurz": {"name": "Drei kurz, einmal lang", "art": "angriff", "kosten": 2, "ader": [], "rang": "k", "ziel": "einer", "w": {"s": 4, "l": 14}, "plus": {"s": 5, "l": 19}, "tun": [["drei_kurz", "s"], ["schaden", "l"]], "text": "3-mal {s} Schaden, dann {l}."},
	# --- vom Felsarm ---
	"berg_nein": {"name": "Der Berg sagt nein", "art": "handgriff", "kosten": 2, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 1}, "plus": {"kosten": 1}, "tun": [["nein", "n"]], "text": "Der nächste Hieb trifft den, der ihn führt."},
	"kopf_wand": {"name": "Mit dem Kopf durch die Wand", "art": "angriff", "kosten": 2, "ader": [], "rang": "s", "ziel": "einer", "w": {"s": 14, "j": 3}, "plus": {"s": 19, "j": 4}, "tun": [["kopf", "s", "j"]], "text": "{s} Schaden, +{j} je Stein in deinem Arm. Deckung zählt nicht."},
	"noch_eine_sohle": {"name": "Noch eine Sohle", "art": "handgriff", "kosten": 0, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 5, "t": 1}, "plus": {"n": 7}, "tun": [["neue_hand", "n"], ["licht_voll"], ["stein", "t"]], "text": "Lege die Hand ab. Ziehe {n} Karten. Dein Licht ist wieder voll. {t} Stein in den Arm."},
	"schicht_schacht": {"name": "Schicht im Schacht", "art": "handgriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "einmalig": true, "w": {"n": 15}, "plus": {"n": 25}, "tun": [["feierabend", "n"]], "text": "Hat kein Gegner mehr als {n} Leben, ist der Kampf vorbei."},
}

## Was eine Schicht tut, solange sie liegt. "x" ist ihre Staerke. Zimmerung wirkt direkt beim Splittern.
const SCHICHTEN := {
	"klueftung": {"haken": [["zugstart", [["risse_alle", "x"]]]]},
	"sollbruch": {"haken": [["bruch", [["licht", "x"], ["ziehen", "x"]]]]},
	"zimmerung": {},
	"grundpfeiler": {"haken": [["zugstart", [["stuetze", "x"]]]]},
	"widerlager": {"haken": [["zugende", [["widerlager", "x"]]]]},
	"russlunge": {"haken": [["staub_gezogen", [["schaden_alle", "x"]]]]},
	"zweiter_atem": {"haken": [["zugstart", [["licht", "x"], ["staub_hand", "x"]]]]},
	"gebirgsdruck": {"haken": [["stuetze_getroffen", [["risse", "x"]]]]},
	"kohlenstoss": {"haken": [["stuetze_weg", [["staub_hand", "x"], ["ziehen", "x"]]]]},
	"bohrmehl": {"haken": [["bruch", [["bohrmehl"]]]]},
	"nachbeben": {"haken": [["zugende", [["nachgeben"]]]]},
	"junge_triebe": {"haken": [["zugende", [["staerke_schwaechste", "x"]]]]},
	"staubteufel": {"haken": [["zugende", [["staubteufel", "x"]]]]},
	"grubenbrand": {"haken": [["verpufft", [["je_staub_schaden", "x"], ["grubenbrand"]]]]},
	"glutader": {"haken": [["verpufft", [["risse_alle", "x"]]]]},
}
