class_name Patina
## Relikte reifen, je mehr gewonnene Kaempfe sie mitmachen. Stufe 1: ihr Wert steigt. Stufe 2: die Spielerin waehlt eine von zwei
## Eigenheiten. Stufe 3: die Eigenheit wirkt doppelt.
const SCHWELLE := [20, 90, 300]
const STUFENNAME := ["blank", "angelaufen", "gereift", "alt wie der Berg"]
## Was sich auf Stufe 1 aendert. Fehlende Felder bleiben wie im Relikt.
const EINS := {
	"meissel": {"text": "Zu Kampfbeginn: 4 Risse auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 4]]]]},
	"stimmgabel": {"text": "Nach jedem Bruch: 8 Deckung.", "haken": [["bruch", [["deckung", 8]]]]},
	"lupe": {"text": "Schon je 2 Risse geben deinen Treffern +1 Schaden. Zu Kampfbeginn: 1 Riss auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 1]]]]},
	"bernstein": {"text": "Fällt ein Gegner, springen seine Risse auf einen anderen über. Du heilst dabei 1 Leben.", "haken": [["gegner_tot", [["heilen", 1]]]]},
	"fichte": {"text": "Zu Kampfbeginn: Stütze mit 8.", "haken": [["kampfstart", [["stuetze", 8]]]]},
	"eisenschuh": {"text": "Neue Stützen sind um 2 stärker. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"zollstock": {"text": "Platz für 6 Stützen statt 4. Im ersten Zug: Stütze mit 3.", "haken": [["erster_zug", [["stuetze", 3]]]]},
	"diele": {"text": "Verschwindet eine Stütze: 7 Schaden an alle.", "haken": [["stuetze_weg", [["schaden_alle", 7]]]]},
	"halstuch": {"text": "Beim ersten Staub, den du im Zug ziehst: ziehe 1 Karte. Im ersten Zug: 3 Deckung.", "haken": [["staub_gezogen", [["halstuch"]]], ["erster_zug", [["deckung", 3]]]]},
	"feuerstein": {"text": "Verpufft Staub, zählt 1 mehr. Dabei 2 Deckung.", "haken": [["verpufft", [["deckung", 2]]]]},
	"kanarienfeder": {"text": "Beginnst du den Zug mit 2 oder mehr Staub auf der Hand: 1 Licht. Im ersten Zug: 1 Staub auf die Hand.", "haken": [["gezogen", [["kanarie", 1]]], ["erster_zug", [["staub_hand", 1]]]]},
	"schaufel": {"text": "Zu Kampfbeginn: 1 Wucht, 3 Deckung, 2 Staub in den Ziehstapel.", "haken": [["kampfstart", [["wucht", 1], ["staub_zieh", 2]]], ["erster_zug", [["deckung", 3]]]]},
	"korb": {"text": "Heile nach jedem Kampf 5 Leben.", "lauf": {"heil_nach_kampf": 5}},
	"zweitlampe": {"text": "Im ersten Zug: 1 Licht und 3 Deckung.", "haken": [["erster_zug", [["licht", 1], ["deckung", 3]]]]},
	"sohlen": {"text": "Im ersten Zug: 12 Deckung.", "haken": [["erster_zug", [["deckung", 12]]]]},
	"lohnbeutel": {"text": "Ein Drittel mehr Lohn.", "lauf": {"lohn_p": 33}},
	"pfeife": {"text": "Im ersten Zug: ziehe 2 Karten mehr und 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"schleifstein": {"text": "Jeder fünfte Angriff eines Kampfes: 13 Schaden extra.", "haken": [["angriff", [["schleifstein", 5, 13]]]]},
	"filzhut": {"text": "Der erste Treffer jedes Kampfes kostet höchstens 4 Leben.", "mod": {"erster_treffer": 4}},
	"hering": {"text": "Beim Fund: 13 Leben mehr, auch im Höchstwert.", "lauf": {"max": 13}},
	"knochenwuerfel": {"text": "Nach Kämpfen eine Karte mehr zur Auswahl und 3 Lohn.", "lauf": {"auswahl": 1, "lohn_nach_kampf": 3}},
	"taschenuhr": {"text": "In jedem dritten Zug: 1 Licht. Im ersten Zug: 3 Deckung.", "haken": [["zugstart", [["jeder_dritte", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"oelkanne": {"text": "Jede Karte, die 0 kostet, gibt 4 Deckung.", "haken": [["gratis", [["deckung", 4]]]]},
	"handschuh": {"text": "Die Brusttasche fasst eine Karte mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
}
## Eigenheiten: N steht fuer den Wert, auf Stufe 3 verdoppelt er sich
const EIGEN := {
	"warm": {"name": "Handwarm", "text": "Im ersten Zug: {n} Deckung.", "n": 2, "haken": [["erster_zug", [["deckung", "N"]]]]},
	"spitz": {"name": "Spitz", "text": "Dein erster Angriff im Kampf: {n} Risse auf das Ziel.", "n": 1, "haken": [["angriff", [["erster_risse", "N"]]]]},
	"scharf": {"name": "Scharf", "text": "Dein erster Angriff im Kampf: {n} Schaden extra.", "n": 2, "haken": [["angriff", [["erster_schaden", "N"]]]]},
	"zaeh": {"name": "Zäh", "text": "Endet dein Zug ohne Deckung: {n} Deckung.", "n": 1, "haken": [["zugende", [["nackt", "N"]]]]},
	"klingend": {"name": "Klingend", "text": "Nach jedem Kampf: {n} Lohn mehr.", "n": 4, "lauf": {"lohn_nach_kampf": "N"}},
	"lebendig": {"name": "Lebendig", "text": "Nach jedem Kampf: heile {n} Leben.", "n": 1, "lauf": {"heil_nach_kampf": "N"}},
	"harzig": {"name": "Harzig", "text": "Im ersten Zug: Stütze mit {n}.", "n": 2, "haken": [["erster_zug", [["stuetze", "N"]]]]},
	"russig": {"name": "Rußig", "text": "Verpufft Staub: {n} Deckung.", "n": 1, "haken": [["verpufft", [["deckung", "N"]]]]},
	"hungrig": {"name": "Hungrig", "text": "Fällt ein Gegner: heile {n} Leben.", "n": 1, "haken": [["gegner_tot", [["heilen", "N"]]]]},
	"schwer": {"name": "Erzschwer", "text": "{n} Erz mehr von Brocken und Wächtern.", "n": 3, "lauf": {"erz_brocken": "N"}},
}
const ZWEI := {
	"meissel": ["spitz", "scharf"], "stimmgabel": ["warm", "spitz"], "lupe": ["spitz", "klingend"], "bernstein": ["hungrig", "spitz"],
	"fichte": ["harzig", "warm"], "eisenschuh": ["harzig", "zaeh"], "zollstock": ["zaeh", "schwer"], "diele": ["scharf", "harzig"],
	"halstuch": ["lebendig", "russig"], "feuerstein": ["russig", "scharf"], "kanarienfeder": ["lebendig", "warm"], "schaufel": ["schwer", "russig"],
	"korb": ["lebendig", "klingend"], "zweitlampe": ["warm", "scharf"], "sohlen": ["zaeh", "warm"], "lohnbeutel": ["klingend", "schwer"], "pfeife": ["warm", "spitz"], "schleifstein": ["scharf", "spitz"],
	"filzhut": ["zaeh", "lebendig"], "hering": ["lebendig", "hungrig"], "knochenwuerfel": ["klingend", "schwer"], "taschenuhr": ["zaeh", "scharf"], "oelkanne": ["warm", "hungrig"], "handschuh": ["scharf", "zaeh"],
}
static func stufe(n: int) -> int:
	var s := 0
	for g: int in SCHWELLE: if n >= g: s += 1
	return s
static func eigen_text(id: String, st: int) -> String: var q: Dictionary = EIGEN[id]; return q.text.format({"n": q.n * (2 if st >= 3 else 1)})
static func reif(id: String, st: int, wahl: int) -> Dictionary:
	var d: Dictionary = Relikte.D[id].merged(EINS[id], true).duplicate(true)
	if st < 2 or wahl < 0: return d
	var q: Dictionary = EIGEN[ZWEI[id][wahl]]; var n: int = q.n * (2 if st >= 3 else 1); d.text += "\n%s: %s" % [q.name, eigen_text(ZWEI[id][wahl], st)]
	if q.has("haken"):
		var l: Array = d.get("haken", [])
		for h: Array in q.haken: l.append([h[0], h[1].map(func(t: Array) -> Array: return t.map(func(x: Variant) -> Variant: return n if x is String and x == "N" else x))])
		d["haken"] = l
	if q.has("lauf"):
		var l: Dictionary = d.get("lauf", {})
		for k: String in q.lauf: l[k] = int(l.get(k, 0)) + n
		d["lauf"] = l
	return d
