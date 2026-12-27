class_name Marthe
## Marthe Kolk, Hauerin: 3 Grundkarten, je Ader 11, 6 Bruecken, 3 allgemeine.
## rang: g Grundkarte, h haeufig, s selten, k kostbar. ziel: einer, alle, selbst.
## w = Werte, plus = was sich beim Schaerfen aendert. tun verweist mit Namen auf w.
const LEBEN := 72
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

	# --- Stuetzen ---
	"strebe": {"name": "Strebe", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"n": 7}, "plus": {"n": 10}, "tun": [["stuetze", "n"]], "text": "Stütze mit {n}."},
	"nachkeilen": {"name": "Nachkeilen", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["staerke", "n"]], "text": "Alle Stützen +{n}."},
	"rauben": {"name": "Rauben", "art": "angriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "alle", "w": {"b": 0}, "plus": {"b": 3}, "tun": [["rauben", "b"]], "text": "Reißt deine stärkste Stütze ein: ihre Stärke +{b}, mal Zahl deiner Stützen, als Schaden an alle."},
	"schulterstoss": {"name": "Schulterstoß", "art": "angriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "einer", "w": {"s": 7, "p": 4}, "plus": {"s": 8, "p": 6}, "tun": [["schulterstoss", "s", "p"]], "text": "{s} Schaden, +{p} je Stütze."},
	"verzug": {"name": "Verzug", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "h", "ziel": "selbst", "w": {"d": 4, "n": 4}, "plus": {"d": 5, "n": 6}, "tun": [["deckung", "d"], ["stuetze", "n"]], "text": "{d} Deckung. Stütze mit {n}."},
	"tuerstock": {"name": "Türstock", "art": "handgriff", "kosten": 2, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 7, "m": 2}, "plus": {"n": 10}, "tun": [["stuetze", "n", "m"]], "text": "{m} Stützen mit {n}."},
	"gewoelbe": {"name": "Gewölbe", "art": "handgriff", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"d": 6, "v": 14}, "plus": {"d": 8, "v": 19}, "tun": [["gewoelbe", "d", "v"]], "text": "{d} Deckung. Ab 3 Stützen stattdessen {v}."},
	"zimmerung": {"name": "Zimmerung", "art": "schicht", "kosten": 1, "ader": ["stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "zimmerung", "n"]], "text": "Stützen splittern um {n} weniger."},
	"einsturz": {"name": "Einsturz", "art": "angriff", "kosten": 2, "ader": ["stuetzen"], "rang": "s", "ziel": "alle", "w": {"f": 2}, "plus": {"kosten": 1}, "tun": [["einsturz", "f"]], "text": "Reißt alle Stützen ein: ihre Stärke mal {f} als Schaden an alle."},
	"grundpfeiler": {"name": "Grundpfeiler", "art": "schicht", "kosten": 2, "ader": ["stuetzen"], "rang": "k", "ziel": "selbst", "w": {"n": 4}, "plus": {"n": 6}, "tun": [["schicht", "grundpfeiler", "n"]], "text": "Zu Beginn deines Zuges: Stütze mit {n}."},
	"widerlager": {"name": "Widerlager", "art": "schicht", "kosten": 2, "ader": ["stuetzen"], "rang": "k", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "widerlager", "n"]], "text": "Am Zugende: {n} Schaden an alle je Stütze."},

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

	# --- Bruecken ---
	"gebirgsdruck": {"name": "Gebirgsdruck", "art": "schicht", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "selbst", "w": {"n": 3}, "plus": {"n": 5}, "tun": [["schicht", "gebirgsdruck", "n"]], "text": "Wer eine deiner Stützen trifft, bekommt {n} Risse."},
	"setzriss": {"name": "Setzriss", "art": "handgriff", "kosten": 1, "ader": ["risse", "stuetzen"], "rang": "s", "ziel": "alle", "w": {"b": 3, "n": 2}, "plus": {"b": 5, "n": 3}, "tun": [["stuetze", "b"], ["setzriss", "n"]], "text": "Stütze mit {b}. Je Stütze {n} Risse auf alle Gegner."},
	"verdaemmen": {"name": "Verdämmen", "art": "handgriff", "kosten": 1, "ader": ["stuetzen", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 5}, "plus": {"n": 7}, "tun": [["verdaemmen", "n"]], "text": "Aller Staub auf der Hand verpufft: je Staub alle Stützen +{n} und {n} Schaden an alle. Ohne Stütze entsteht eine."},
	"kohlenstoss": {"name": "Kohlenstoß", "art": "schicht", "kosten": 0, "ader": ["stuetzen", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"n": 2}, "tun": [["schicht", "kohlenstoss", "n"]], "text": "Verschwindet eine Stütze: {n} Staub auf die Hand, ziehe {n}."},
	"bohrmehl": {"name": "Bohrmehl", "art": "schicht", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "selbst", "w": {"n": 1}, "plus": {"kosten": 0}, "tun": [["schicht", "bohrmehl", "n"]], "text": "Nach einem Bruch: 1 Deckung je Riss und {n} Staub auf die Hand je 3 Risse."},
	"sprengloch": {"name": "Sprengloch", "art": "angriff", "kosten": 1, "ader": ["risse", "staub"], "rang": "s", "ziel": "einer", "w": {"r": 6, "j": 3}, "plus": {"j": 4}, "tun": [["sprengloch", "r", "j"]], "text": "Aller Staub auf der Hand verpufft: {r} Risse je Staub. Dann Bruch: {j} Schaden je Riss."},

	# --- Allgemein ---
	"lampe": {"name": "Lampe hochdrehen", "art": "handgriff", "kosten": 0, "ader": [], "rang": "h", "ziel": "selbst", "einmalig": true, "w": {"n": 2}, "plus": {"n": 3}, "tun": [["licht", "n"]], "text": "{n} Licht."},
	"schichtwechsel": {"name": "Schichtwechsel", "art": "handgriff", "kosten": 1, "ader": [], "rang": "s", "ziel": "selbst", "w": {"n": 5}, "plus": {"n": 7}, "tun": [["neue_hand", "n"]], "text": "Lege die Hand ab. Ziehe {n} Karten."},
	"henkelmann": {"name": "Henkelmann", "art": "handgriff", "kosten": 1, "ader": [], "rang": "k", "ziel": "selbst", "einmalig": true, "w": {"n": 7}, "plus": {"n": 10}, "tun": [["heilen", "n"]], "text": "Heile {n} Leben."},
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
}
