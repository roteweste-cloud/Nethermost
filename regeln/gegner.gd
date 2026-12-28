class_name Gegner
## Verhalten der Gegner. Was sie koennen, steht in daten/, hier wird nur gewaehlt.
## folge = feste Reihenfolge, wahl = Gewichte (nie dreimal dasselbe), wut = eigene Folge unter der Haelfte des Lebens
## eigen = was immer gilt: dornen, schuppen, kruste, waechst, trauer, nebel, hoechstens, kehrt_wieder,
##   klopfen (Haustuer), gehoer (Grubenpferd), dreht (Karussell), stempelt (Buergermeister). tod = was beim Fallen geschieht.
## takt = [so viele Karten, Handlungen]. Regel fuer alles hier: Es muss jede Figur treffen koennen, nie nur eine einzelne Ader.
static var D: Dictionary = Zonen.alle_gegner()
## Handlungen, die davon abhaengen, was die Spielerin tut. kampf.gd loest sie in gewoehnliche auf (siehe tun_von):
## ["anprobe", Panzer, hoechstens] zieht die zuletzt gespielte Karte an, ["befehl", Schaden] zeigt auf eine Handkarte
const HIEBE := ["hieb", "saugt", "platzt"]     # alles, was als Schaden angezeigt wird

static func neu(id: String, z: RandomNumberGenerator, f: float) -> Dictionary:
	var d: Dictionary = D[id]; var l := roundi(z.randi_range(d.leben[0], d.leben[1]) * f)
	return {"id": id, "leben": l, "max": l, "deckung": 0, "risse": 0, "fest": 0, "starr": 0, "takt": 0, "heute": 0, "wieder": false, "karten": [], "klopf": 0, "offen": false, "gehorcht": true, "wucht": 0, "blendung": 0, "muerbe": 0, "absicht": "", "gleich": 0, "schritt": 0, "wut": false}
static func zug(g: Dictionary) -> Dictionary: return D[g.id].zuege[g.absicht]
## Legt fest, was der Gegner als Naechstes tut
static func plane(g: Dictionary, z: RandomNumberGenerator) -> void:
	var d: Dictionary = D[g.id]
	if d.has("wut") and not g.wut and g.leben * 2 <= g.max: g.wut = true; g.schritt = 0
	if g.wut or d.has("folge"):
		var f: Array = d.wut if g.wut else d.folge; g.absicht = f[g.schritt % f.size()]; g.schritt += 1; return
	if g.schritt == 0 and d.has("start"): g.absicht = d.start; g.schritt = 1; return
	g.schritt += 1; var summe := 0; var frei := {}
	for a: String in d.wahl: if not (a == g.absicht and g.gleich >= 1): frei[a] = d.wahl[a]; summe += d.wahl[a]
	var n := z.randi_range(1, summe)
	for a: String in frei:
		n -= frei[a]
		if n <= 0: g.gleich = g.gleich + 1 if a == g.absicht else 0; g.absicht = a; return
