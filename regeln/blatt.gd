class_name Blatt
## Spielkarten. Eine Karte im Deck ist nur {id, plus, nr}, alles Weitere steht in daten/.
## nr ist im ganzen Run eindeutig, damit sich gleiche Karten unterscheiden lassen.
static var D: Dictionary = Marthe.KARTEN.merged(Fuer_alle.KARTEN).merged({"staub": {"name": "Staub", "art": "staub", "kosten": -1, "ader": ["staub"], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Verschwindet nach dem Kampf."},
	"schutt": {"name": "Schutt", "art": "staub", "kosten": -1, "ader": [], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Verschwindet nach dem Kampf."}})
static var SCHICHTEN: Dictionary = Marthe.SCHICHTEN.merged(Fuer_alle.SCHICHTEN)
static var _w := {}
## Praegung verstaerkt den Hauptwert beim ersten Ausspielen im Kampf, danach nimmt der Kampf sie von allen Karten dieses Namens (praeg = 0)
const PRAEG := [0.0, 0.3, 0.5, 0.5]
const PRAEG_DECKUNG := [0, 2, 3, 3]      # fuer Karten ohne Hauptwert

static func neu(id: String, nr: int, plus := false) -> Dictionary: return {"id": id, "plus": plus, "nr": nr}
static func daten(id: String) -> Dictionary: return D[id]
static func werte(k: Dictionary) -> Dictionary:
	var pr: int = k.get("praeg", 0); var s: String = k.id + ("+" if k.plus else "") + "*".repeat(pr)
	if not _w.has(s):
		var w: Dictionary = D[k.id].w.merged(D[k.id].plus, true) if k.plus else D[k.id].w; var h := haupt(k)
		if pr > 0 and h != "": w = w.duplicate(); w[h] = int(w[h]) + ceili(int(w[h]) * PRAEG[pr])
		_w[s] = w
	return _w[s]
## Der Wert, den eine Praegung verstaerkt: der erste ab 4. Karten ohne solchen Wert geben stattdessen Deckung.
static func haupt(k: Dictionary) -> String:
	var w: Dictionary = D[k.id].w
	for n: String in w: if n in ["s", "d", "n", "r"] and int(w[n]) >= 4 and D[k.id].art != "schicht": return n
	return ""
## -1 = nicht spielbar. eis = in diesem Zug gefroren, frei = kostet in diesem Kampf nichts
static func kosten(k: Dictionary) -> int:
	if k.has("eis"): return -1
	if k.has("frei"): return 0
	var d: Dictionary = D[k.id]; return d.plus.get("kosten", d.kosten) if k.plus else d.kosten
static func einmalig(k: Dictionary) -> bool:
	var d: Dictionary = D[k.id]; return d.plus.get("einmalig", d.get("einmalig", false)) if k.plus else d.get("einmalig", false)
static func name(k: Dictionary) -> String: return D[k.id].name + ("+" if k.plus else "")
static func text(k: Dictionary) -> String:
	var s: String = D[k.id].text.format(werte(k)).replace(" +0,", ","); return s + (" Bleibt auf der Hand." if D[k.id].get("bleibt", false) else "") + (" Einmalig." if einmalig(k) else "")
## Alle Karten, die als Beute vorkommen koennen
static func pool(rang := "") -> Array[String]:
	var o: Array[String] = []
	for id: String in D: if D[id].rang in ["h", "s", "k"] and (rang == "" or D[id].rang == rang): o.append(id)
	return o
## Karten, die jede Figur finden kann
static func fuer_alle(id: String) -> bool: return Fuer_alle.KARTEN.has(id)
