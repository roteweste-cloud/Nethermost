class_name Blatt
## Spielkarten. Eine Karte im Deck ist nur {id, plus, nr}, alles Weitere steht in daten/.
## nr ist im ganzen Run eindeutig, damit sich gleiche Karten unterscheiden lassen.
static var D: Dictionary = Marthe.KARTEN.merged({"staub": {"name": "Staub", "art": "staub", "kosten": -1, "ader": ["staub"], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Verschwindet nach dem Kampf."}})
static var SCHICHTEN: Dictionary = Marthe.SCHICHTEN
static var _w := {}

static func neu(id: String, nr: int, plus := false) -> Dictionary: return {"id": id, "plus": plus, "nr": nr}
static func daten(id: String) -> Dictionary: return D[id]
static func werte(k: Dictionary) -> Dictionary:
	var s: String = k.id + ("+" if k.plus else "")
	if not _w.has(s): _w[s] = D[k.id].w.merged(D[k.id].plus, true) if k.plus else D[k.id].w
	return _w[s]
static func kosten(k: Dictionary) -> int:
	var d: Dictionary = D[k.id]; return d.plus.get("kosten", d.kosten) if k.plus else d.kosten
static func einmalig(k: Dictionary) -> bool:
	var d: Dictionary = D[k.id]; return d.plus.get("einmalig", d.get("einmalig", false)) if k.plus else d.get("einmalig", false)
static func name(k: Dictionary) -> String: return D[k.id].name + ("+" if k.plus else "")
static func text(k: Dictionary) -> String:
	var s: String = D[k.id].text.format(werte(k)).replace(" +0,", ","); return s + (" Einmalig." if einmalig(k) else "")
## Alle Karten, die als Beute vorkommen koennen
static func pool(rang := "") -> Array[String]:
	var o: Array[String] = []
	for id: String in D: if D[id].rang in ["h", "s", "k"] and (rang == "" or D[id].rang == rang): o.append(id)
	return o
