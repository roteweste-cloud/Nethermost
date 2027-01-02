class_name Segen
## Was Odilie am Schacht anbietet, bevor es hinabgeht. Aus jeder Art eines, die Wirkungen versteht lauf.gd (_f).
## art: sicher (ohne Preis), deck (formt das Deck), taktik (fuer die ersten Kaempfe), gier (viel gegen einen Preis). Der Tausch gegen ein Herzstueck und der Aufwaermsegen entstehen in lauf.gd.
const D := {
	# --- Sicher (ohne Haken) ---
	"suppe": {"art": "sicher", "name": "Suppe für unterwegs", "text": "8 höchstes Leben mehr.", "tun": [["max", 8]], "bild": "relikt/schwarzbrot"},
	"vorschuss": {"art": "sicher", "name": "Vorschuss", "text": "110 Lohn.", "tun": [["lohn", 110]], "bild": "ding/lohn"},
	"kiste": {"art": "sicher", "name": "Zwei Flaschen", "text": "2 Tränke an den Gürtel.", "tun": [["trank", 2]], "bild": "relikt/guertel"},
	"schleifbank": {"art": "sicher", "name": "Eine Nacht am Schleifstein", "text": "2 zufällige Karten sind geschärft.", "tun": [["schaerfe", 2]], "bild": "relikt/schleifstein"},
	"vorratspack": {"art": "sicher", "name": "Proviantbeutel", "text": "60 Lohn und 1 Trank an den Gürtel.", "tun": [["lohn", 60], ["trank", 1]], "bild": "relikt/feldflasche"},
	"erzader": {"art": "sicher", "name": "Abgeschlagenes Erz", "text": "16 Erz sofort mitnehmen.", "tun": [["erz", 16]], "bild": "relikt/meissel"},
	"gute_schicht": {"art": "sicher", "name": "Ruhiger Anfang", "text": "In den ersten 3 Kämpfen: im ersten Zug 10 Deckung.", "tun": [["temp", 3, {"haken": [["erster_zug", [["deckung", 10]]]]}]], "bild": "relikt/moospolster"},
	# --- Deck (formt das Deck) ---
	"aufraeumen": {"art": "deck", "name": "Lass das hier", "text": "Entferne eine Karte aus dem Deck.", "tun": [["wahl", "entfernen"]], "bild": "relikt/besen"},
	"umlernen": {"art": "deck", "name": "Umlernen", "text": "Tausche 2 Karten gegen zufällige seltene.", "tun": [["wahl", "tauschen", 2]], "bild": "relikt/kartenspiel"},
	"schaerfen": {"art": "deck", "name": "Scharf hinabgehen", "text": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"]], "bild": "relikt/feile"},
	"auslegen": {"art": "deck", "name": "Such dir was aus", "text": "Nimm eine von 4 Karten.", "tun": [["karten", 4]], "bild": "relikt/zigarrenkiste"},
	"abdruck": {"art": "deck", "name": "Doppelter Stempel", "text": "Verdopple eine Karte deiner Wahl.", "tun": [["wahl", "verdoppeln"]], "bild": "relikt/spiegel"},
	"fachstueck": {"art": "deck", "name": "Etwas Kostbares", "text": "Nimm eine von 3 kostbaren Karten.", "tun": [["karten_rang", "k", 3]], "bild": "relikt/goldsieb"},
	"ausmisten": {"art": "deck", "name": "Leichte Tasche", "text": "Entferne eine Karte deiner Wahl und schärfe eine zufällige.", "tun": [["schaerfe", 1], ["wahl", "entfernen"]], "bild": "relikt/kaminbesen"},
	# --- Taktik (fuer den Anfang) ---
	"schwung": {"art": "taktik", "name": "Guter Schwung", "text": "In den ersten 3 Kämpfen: zu Kampfbeginn 2 Wucht.", "tun": [["temp", 3, {"haken": [["kampfstart", [["wucht", 2]]]]}]], "bild": "relikt/schmiedehammer"},
	"blendlicht": {"art": "taktik", "name": "Helle Lampe", "text": "In den ersten 3 Kämpfen: alle Gegner beginnen 2-mal geblendet und 2-mal mürbe.", "tun": [["temp", 3, {"haken": [["kampfstart", [["g_blendung", 2], ["g_muerbe", 2]]]]}]], "bild": "relikt/zweitlampe"},
	"fruehschicht": {"art": "taktik", "name": "Frühschicht", "text": "In den ersten 2 Kämpfen: im ersten Zug 1 Licht mehr und ziehe 2 Karten mehr.", "tun": [["temp", 2, {"haken": [["erster_zug", [["licht", 1]]]], "mod": {"start_ziehen": 2}}]], "bild": "relikt/wecker"},
	"lehrstunde": {"art": "taktik", "name": "Guter Rat", "text": "In den ersten 3 Kämpfen: zu Beginn jedes Zuges Vorausschau 2.", "tun": [["temp", 3, {"haken": [["zugstart", [["vorausschau", 2]]]]}]], "bild": "relikt/leselupe"},
	"wuehlkiste": {"art": "taktik", "name": "Wühlrecht", "text": "Auf dieser Sohle 2-mal mehr neue Karten aufdecken, dazu 45 Lohn.", "tun": [["wuehlen", 2], ["lohn", 45]], "bild": "relikt/holzkiepe"},
	"kaltes_eisen": {"art": "taktik", "held": "marthe", "name": "Kaltes Eisen", "text": "In den ersten 3 Kämpfen: zu Kampfbeginn 4 Risse auf alle Gegner und eine Stütze mit 6.", "tun": [["temp", 3, {"haken": [["kampfstart", [["risse_alle", 4], ["stuetze", 6]]]]}]], "bild": "relikt/eisenstifte"},
	"vorgeheizt": {"art": "taktik", "held": "jost", "name": "Vorgeheizt", "text": "In den ersten 3 Kämpfen: deine erste Hand glimmt schon, dazu 4 Rauch.", "tun": [["temp", 3, {"haken": [["erste_hand", [["fache_alle", 1]]], ["kampfstart", [["rauch", 4]]]]}]], "bild": "relikt/zunderdose"},
	"geeichtes_lot": {"art": "taktik", "held": "hedwig", "name": "Geeichtes Lot", "text": "In den ersten 3 Kämpfen: deine erste Karte ist sicher eine Punktlandung, vor dem ersten Zug Peilung 3.", "tun": [["temp", 3, {"haken": [["kampfstart", [["sicher", 1]]], ["erster_zug", [["peilung", 3]]]]}]], "bild": "relikt/senkblei"},
	"frische_hirse": {"art": "taktik", "held": "pirmin", "name": "Frische Hirse", "text": "In den ersten 3 Kämpfen: dein schwächster Vogel bekommt 2 Kraft, im ersten Zug 2 Flüge mehr.", "tun": [["temp", 3, {"haken": [["kampfstart", [["futter", 2]]], ["erster_zug", [["lockruf", 2]]]]}]], "bild": "relikt/hirsekolben"},
	# --- Gier (gegen einen Preis) ---
	"pfand": {"art": "gier", "name": "Das Pfand", "text": "2 Relikte. Dafür nimmst du einen Fluch mit.", "tun": [["fluch"], ["relikt"], ["relikt"]], "bild": "zeichen/fluch"},
	"schwur": {"art": "gier", "name": "Der Schwur", "text": "1 Relikt und eine kostbare Karte. Dafür 12 höchstes Leben weniger.", "tun": [["max", -12], ["relikt"], ["karte_rang", "k"]], "bild": "zeichen/zehrung"},
	"leichtsinn": {"art": "gier", "name": "Leichtes Gepäck", "text": "Entferne 2 Karten. Dafür nimmst du einen Fluch mit.", "tun": [["fluch"], ["wahl", "entfernen", 2]], "bild": "relikt/wanderstab"},
	"letztes_hemd": {"art": "gier", "name": "Das letzte Hemd", "text": "1 Relikt. Dafür verlierst du allen Lohn.", "tun": [["lohn", -9999], ["relikt"]], "bild": "relikt/lohnbeutel"},
	"blutgeld": {"art": "gier", "name": "Vorschuss auf Pump", "text": "240 Lohn. Dafür 10 höchstes Leben weniger.", "tun": [["max", -10], ["lohn", 240]], "bild": "relikt/goldzahn"},
	"schleifwut": {"art": "gier", "name": "Bis aufs Eisen", "text": "Schärfe 3 Karten deiner Wahl. Dafür beginnst du mit 14 Leben weniger.", "tun": [["leben", -14], ["wahl", "schaerfen", 3]], "bild": "relikt/wetzstahl"},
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
