class_name Relikte
## 24 Relikte (4 je Ader, 12 allgemeine) und Marthes drei Schlusssteine.
## haken = [Ausloeser, Wirkungen], mod = Dauerwerte, beide liest kampf.gd. lauf = Wirkung ausserhalb des Kampfes, liest lauf.gd.
const D := {
	# --- Risse ---
	"meissel": {"name": "Meißel der Großmutter", "ader": "risse", "text": "Zu Kampfbeginn: 3 Risse auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 3]]]]},
	"stimmgabel": {"name": "Stimmgabel", "ader": "risse", "text": "Nach jedem Bruch: 6 Deckung.", "haken": [["bruch", [["deckung", 6]]]]},
	"lupe": {"name": "Angelaufene Lupe", "ader": "risse", "text": "Schon je 2 Risse geben deinen Treffern +1 Schaden.", "mod": {"risse_je": 2}},
	"bernstein": {"name": "Bernsteinsplitter", "ader": "risse", "text": "Fällt ein Gegner, springen seine Risse auf einen anderen über.", "mod": {"risse_erben": true}},
	# --- Stuetzen ---
	"fichte": {"name": "Harzige Fichte", "ader": "stuetzen", "text": "Zu Kampfbeginn: Stütze mit 7.", "haken": [["kampfstart", [["stuetze", 7]]]]},
	"eisenschuh": {"name": "Eiserner Schuh", "ader": "stuetzen", "text": "Neue Stützen sind um 2 stärker.", "mod": {"stuetze_plus": 2}},
	"zollstock": {"name": "Zollstock", "ader": "stuetzen", "text": "Platz für 6 Stützen statt 4.", "mod": {"stuetzen_max": 6}},
	"diele": {"name": "Knarrende Diele", "ader": "stuetzen", "text": "Verschwindet eine Stütze: 5 Schaden an alle.", "haken": [["stuetze_weg", [["schaden_alle", 5]]]]},
	# --- Staub ---
	"halstuch": {"name": "Nasses Halstuch", "ader": "staub", "text": "Beim ersten Staub, den du im Zug ziehst: ziehe 1 Karte.", "haken": [["staub_gezogen", [["halstuch"]]]]},
	"feuerstein": {"name": "Feuerstein", "ader": "staub", "text": "Verpufft Staub, zählt 1 mehr.", "mod": {"staub_plus": 1}},
	"kanarienfeder": {"name": "Kanarienfeder", "ader": "staub", "text": "Beginnst du den Zug mit 2 oder mehr Staub auf der Hand: 1 Licht.", "haken": [["gezogen", [["kanarie", 1]]]]},
	"schaufel": {"name": "Kohlenschaufel", "ader": "staub", "text": "Zu Kampfbeginn: 1 Wucht, 2 Staub in den Ziehstapel.", "haken": [["kampfstart", [["wucht", 1], ["staub_zieh", 2]]]]},
	# --- Allgemein ---
	"korb": {"name": "Henkelkorb", "ader": "", "text": "Heile nach jedem Kampf 4 Leben.", "lauf": {"heil_nach_kampf": 4}},
	"zweitlampe": {"name": "Zweite Lampe", "ader": "", "text": "Im ersten Zug: 1 Licht.", "haken": [["erster_zug", [["licht", 1]]]]},
	"sohlen": {"name": "Dicke Sohlen", "ader": "", "text": "Im ersten Zug: 9 Deckung.", "haken": [["erster_zug", [["deckung", 9]]]]},
	"lohnbeutel": {"name": "Lohnbeutel", "ader": "", "text": "Ein Viertel mehr Lohn.", "lauf": {"lohn_p": 25}},
	"pfeife": {"name": "Grubenpfeife", "ader": "", "text": "Im ersten Zug: ziehe 2 Karten mehr.", "mod": {"start_ziehen": 2}},
	"schleifstein": {"name": "Schleifstein", "ader": "", "text": "Jeder fünfte Angriff eines Kampfes: 10 Schaden extra.", "haken": [["angriff", [["schleifstein", 5, 10]]]]},
	"filzhut": {"name": "Verbeulter Filzhut", "ader": "", "text": "Der erste Treffer jedes Kampfes kostet höchstens 5 Leben.", "mod": {"erster_treffer": 5}},
	"hering": {"name": "Salzhering", "ader": "", "text": "Beim Fund: 10 Leben mehr, auch im Höchstwert.", "lauf": {"max": 10}},
	"knochenwuerfel": {"name": "Knochenwürfel", "ader": "", "text": "Nach Kämpfen eine Karte mehr zur Auswahl.", "lauf": {"auswahl": 1}},
	"taschenuhr": {"name": "Rostige Taschenuhr", "ader": "", "text": "In jedem dritten Zug: 1 Licht.", "haken": [["zugstart", [["jeder_dritte", 1]]]]},
	"oelkanne": {"name": "Ölkännchen", "ader": "", "text": "Jede Karte, die 0 kostet, gibt 3 Deckung.", "haken": [["gratis", [["deckung", 3]]]]},
	"handschuh": {"name": "Fremder Handschuh", "ader": "", "text": "Die Brusttasche fasst eine Karte mehr.", "mod": {"taschen": 1}},
}
const SCHLUSSSTEINE := {
	"risse": {"name": "Alter Bruch", "text": "Ein Bruch verbraucht nur die Hälfte der Risse.", "mod": {"bruch_halb": true}},
	"stuetzen": {"name": "Kernholz", "text": "Deine Stützen splittern nicht mehr.", "mod": {"splittert_nie": true}},
	"staub": {"name": "Schwarze Schicht", "text": "Staub bleibt am Zugende auf der Hand.", "mod": {"staub_bleibt": true}},
}

## Relikt samt Patina. p = [Stufe 0 bis 3, gewaehlte Eigenheit 0 oder 1, -1 = noch keine]
static var _mit := {}
static func mit(id: String, p: Array) -> Dictionary:
	if int(p[0]) <= 0: return D[id]
	var kn := "%s%d%d" % [id, p[0], p[1]]
	if not _mit.has(kn): _mit[kn] = Patina.reif(id, p[0], p[1])
	return _mit[kn]
