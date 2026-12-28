class_name Segen
## Was Odilie am Schacht anbietet, bevor es hinabgeht. Aus jeder Art eines, die Wirkungen versteht lauf.gd (_f).
## art: sicher (ohne Preis), deck (formt das Deck), gier (viel gegen einen Preis). Der Tausch gegen ein Herzstueck und der Aufwaermsegen entstehen in lauf.gd.
const D := {
	"suppe": {"art": "sicher", "name": "Suppe für unterwegs", "text": "8 höchstes Leben mehr.", "tun": [["max", 8]], "bild": "relikt/schwarzbrot"},
	"vorschuss": {"art": "sicher", "name": "Vorschuss", "text": "110 Lohn.", "tun": [["lohn", 110]], "bild": "ding/lohn"},
	"kiste": {"art": "sicher", "name": "Zwei Flaschen", "text": "2 Tränke an den Gürtel.", "tun": [["trank", 2]], "bild": "relikt/guertel"},
	"schleifbank": {"art": "sicher", "name": "Eine Nacht am Schleifstein", "text": "2 zufällige Karten sind geschärft.", "tun": [["schaerfe", 2]], "bild": "relikt/schleifstein"},
	"aufraeumen": {"art": "deck", "name": "Lass das hier", "text": "Entferne eine Karte aus dem Deck.", "tun": [["wahl", "entfernen"]], "bild": "relikt/besen"},
	"umlernen": {"art": "deck", "name": "Umlernen", "text": "Tausche 2 Karten gegen zufällige seltene.", "tun": [["wahl", "tauschen", 2]], "bild": "relikt/kartenspiel"},
	"schaerfen": {"art": "deck", "name": "Scharf hinabgehen", "text": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"]], "bild": "relikt/feile"},
	"auslegen": {"art": "deck", "name": "Such dir was aus", "text": "Nimm eine von 4 Karten.", "tun": [["karten", 4]], "bild": "relikt/zigarrenkiste"},
	"pfand": {"art": "gier", "name": "Das Pfand", "text": "2 Relikte. Dafür nimmst du einen Fluch mit.", "tun": [["fluch"], ["relikt"], ["relikt"]], "bild": "zeichen/fluch"},
	"schwur": {"art": "gier", "name": "Der Schwur", "text": "1 Relikt und eine kostbare Karte. Dafür 12 höchstes Leben weniger.", "tun": [["max", -12], ["relikt"], ["karte_rang", "k"]], "bild": "zeichen/zehrung"},
	"leichtsinn": {"art": "gier", "name": "Leichtes Gepäck", "text": "Entferne 2 Karten. Dafür nimmst du einen Fluch mit.", "tun": [["fluch"], ["wahl", "entfernen", 2]], "bild": "relikt/wanderstab"},
	"letztes_hemd": {"art": "gier", "name": "Das letzte Hemd", "text": "1 Relikt. Dafür verlierst du allen Lohn.", "tun": [["lohn", -9999], ["relikt"]], "bild": "relikt/lohnbeutel"},
}
## Tages-Abstieg: drei davon gelten, das Datum entscheidet. mod und haken wirken im Kampf, lauf ausserhalb.
const TAG := {
	"zwei_steine": {"name": "Zwei Schlusssteine", "text": "Du beginnst mit einem zweiten Schlussstein.", "lauf": {"start_stein": 1}},
	"doppelte_brocken": {"name": "Doppelte Brocken", "text": "Auf dem Plan stehen viel mehr Brocken.", "lauf": {"brocken_mehr": 130}},
	"fliegendes_deck": {"name": "Fliegendes Deck", "text": "In jedem Zug 2 Karten mehr, aber die Brusttasche ist zu.", "mod": {"ziehen_mehr": 2, "taschen": -9}},
	"glutrot": {"name": "Glutrot", "text": "Alle Brocken brennen.", "lauf": {"alle_brennen": 1}},
	"zahltag": {"name": "Zahltag", "text": "Doppelter Lohn, aber der Trödler verlangt die Hälfte mehr.", "lauf": {"lohn_p": 100, "preis_p": 50}},
	"frisch_geschliffen": {"name": "Frisch geschliffen", "text": "Dein ganzes Startdeck ist geschärft.", "lauf": {"start_scharf": 99}},
	"schwere_last": {"name": "Schwere Last", "text": "Du beginnst mit 2 Flüchen und 2 Relikten.", "lauf": {"start_fluch": 2, "start_relikt": 2}},
	"duenne_haut": {"name": "Dünne Haut", "text": "20 höchstes Leben weniger, dafür in jedem Zug 1 Licht mehr.", "lauf": {"max": -20}, "mod": {"licht": 1}},
	"alte_bekannte": {"name": "Zäher Berg", "text": "Alle Gegner haben ein Fünftel mehr Leben, du beginnst Kämpfe mit 2 Wucht.", "mod": {"gegner_leben": 20}, "haken": [["kampfstart", [["wucht", 2]]]]},
}
## Immer dieselben drei am selben Tag. Der Tag ist eine Zahl wie 20261228 und zugleich die Saat.
static func tag(datum: int) -> Array:
	var z := RandomNumberGenerator.new(); z.seed = hash([datum, "tag"]); var l := TAG.keys(); var o := []
	while o.size() < 3: var i := z.randi_range(0, l.size() - 1); o.append(l[i]); l.remove_at(i)
	return o
