class_name Blatt
## Spielkarten. Eine Karte im Deck ist nur {id, plus, nr}, alles Weitere steht in daten/.
## nr ist im ganzen Run eindeutig, damit sich gleiche Karten unterscheiden lassen.
## Die eigenen Karten jeder Figur
static var EIGENE := {"marthe": Marthe.KARTEN, "jost": Jost.KARTEN, "hedwig": Hedwig.KARTEN, "pirmin": Pirmin.KARTEN}
static var D: Dictionary = Marthe.KARTEN.merged(Fuer_alle.KARTEN).merged(Flueche.D).merged({"staub": {"name": "Staub", "art": "staub", "kosten": -1, "ader": ["staub"], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Verschwindet nach dem Kampf."},
	"schutt": {"name": "Schutt", "art": "staub", "kosten": -1, "ader": [], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Verschwindet nach dem Kampf."},
	"verdeckt": {"name": "Unbekannte Karte", "art": "verdeckt", "kosten": -1, "ader": [], "rang": "-", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Noch nicht gezogen."}}).merged(Jost.KARTEN).merged(Hedwig.KARTEN).merged(Pirmin.KARTEN)      # Platzhalter in Vorschauen
static var SCHICHTEN: Dictionary = Marthe.SCHICHTEN.merged(Fuer_alle.SCHICHTEN).merged(Jost.SCHICHTEN).merged(Hedwig.SCHICHTEN).merged(Pirmin.SCHICHTEN)
static var _w := {}
## Praegung verstaerkt den Hauptwert beim ersten Ausspielen im Kampf, danach nimmt der Kampf sie von allen Karten dieses Namens (praeg = 0)
const PRAEG := [0.0, 0.3, 0.5, 0.5]
const GLUT_JE := 0.3                     # um so viel verstaerkt jede Glutstufe den Hauptwert (siehe glut.gd)
const PRAEG_DECKUNG := [0, 2, 3, 3]      # fuer Karten ohne Hauptwert

static func neu(id: String, nr: int, plus := false) -> Dictionary: return {"id": id, "plus": plus, "nr": nr}
static func daten(id: String) -> Dictionary: return D[id]
## Staub, Schutt und Flueche liegen im Weg: Sie lassen sich weder behalten noch schaerfen, kopieren oder stehlen
static func hindernis(id: String) -> bool: return D[id].art in ["staub", "fluch", "verdeckt"]
static func fluch(id: String) -> bool: return D[id].art == "fluch"
## Karten, die Karten erschaffen, zurueckholen oder das Licht ganz auffuellen. Sie lassen sich selbst nicht erschaffen oder zurueckholen, sonst entstuenden endlose Ketten.
const SCHAFFT := ["zwilling", "losglueck", "erinnern", "spaltblick", "bauplan", "stollen_echo", "grubenplan", "spiegelstollen", "asche_zu_glut", "noch_eine_sohle", "aus_der_asche", "kohlen_holen", "meisterstueck", "noch_ein_scheit", "nachtpeilung", "plan_des_berges", "berg_luegt", "freilassen"]
## Legendaere Karten gibt es nur einmal: Auch sie lassen sich nicht kopieren oder zurueckholen
static func schafft(id: String) -> bool: return id in SCHAFFT or legendaer(id)
static func legendaer(id: String) -> bool: return D[id].rang == "l"
static func werte(k: Dictionary) -> Dictionary:
	var pr: int = k.get("praeg", 0); var gl: int = k.get("glut", 0); var s: String = k.id + ("+" if k.plus else "") + "*".repeat(pr) + "^".repeat(gl); var sa: int = k.get("sang", 0); if sa > 0: s += "~%d" % sa
	if not _w.has(s):
		var w: Dictionary = D[k.id].w.merged(D[k.id].plus, true) if k.plus else D[k.id].w; var h := haupt(k)
		if (pr > 0 or gl > 0 or sa > 0) and h != "": w = w.duplicate(); w[h] = int(w[h]) + ceili(int(w[h]) * PRAEG[pr]); w[h] = int(w[h]) + ceili(int(w[h]) * GLUT_JE * gl) + sa      # sang: was ein Vogel auf der Karte ihr zugesungen hat (siehe schwarm.gd)
		_w[s] = w
	return _w[s]
## Der Wert, den eine Praegung verstaerkt: der erste ab 4. Karten ohne solchen Wert geben stattdessen Deckung.
static func haupt(k: Dictionary) -> String:
	var w: Dictionary = D[k.id].w
	for n: String in w: if n in ["s", "d", "n", "r"] and int(w[n]) >= 4 and D[k.id].art != "schicht": return n
	return ""
## Hedwig rechnet in Mass: Was alle finden koennen, hat bei ihr je Licht die Zahl 4 (wer = Figur, die sie in der Hand hat).
## -1 = nicht spielbar. eis = in diesem Zug gefroren, frei = kostet in diesem Kampf nichts, billig = so viel weniger, bis sie gespielt ist
static func kosten(k: Dictionary, wer := "") -> int:
	if wer == "hedwig" and held(k.id) != "hedwig": return kosten(k) * (Mass.LICHT if kosten(k) > 0 else 1)
	if k.has("eis"): return -1
	if k.has("frei") or k.has("geschenkt"): return 0
	var d: Dictionary = D[k.id]; var c: int = d.plus.get("kosten", d.kosten) if k.plus else d.kosten; if c <= 0: return c
	var ab := int(k.get("billig", 0)); if k.has("glut") and (d.get("waermer", false) or haupt(k) == ""): ab += int(k.glut)      # ohne Hauptwert macht Glut billiger
	return maxi(c - ab, 0)
static func einmalig(k: Dictionary) -> bool:
	var d: Dictionary = D[k.id]; return d.plus.get("einmalig", d.get("einmalig", false)) if k.plus else d.get("einmalig", false)
## Name ohne Uebersetzung, damit Regeln in jeder Sprache gleich ordnen
static func urname(k: Dictionary) -> String: return D[k.id].name + ("+" if k.plus else "")
static func name(k: Dictionary) -> String: return Sprache.t(D[k.id].name) + ("+" if k.plus else "")
## live = Werte, wie sie gerade wirken (aus Kampf.live). Sie stehen als [+7] oder [-7] im Text, stil.gd malt sie gruen oder rot
static func text(k: Dictionary, live := {}) -> String:
	var w := werte(k); if not live.is_empty(): w = w.duplicate(); for n: String in live: w[n] = "[%s%d]" % ["+" if live[n] > int(w[n]) else "-", live[n]]
	return _text(k, w)
## Deutscher Text, an dem Stil die Stichworte erkennt
static func urtext(k: Dictionary) -> String: return (D[k.id].text as String) + (" Einmalig." if einmalig(k) else "")
static func _text(k: Dictionary, w: Dictionary) -> String:
	var s := Sprache.fuelle(D[k.id].text, w).replace(" +0,", ",").replace(" +0 ×", " ×").replace("+0，", "，"); return s + (Sprache.t(" Bleibt auf der Hand.") if D[k.id].get("bleibt", false) else "") + (Sprache.t(" Einmalig.") if einmalig(k) else "")
## Text der geschaerften Karte, was sich dadurch aendert ist wie ein verstaerkter Wert markiert
static func text_neu(k: Dictionary) -> String:
	var alt := werte(k.merged({"plus": false}, true)); var w := werte(k).duplicate(); for n: String in w: if alt.get(n, w[n]) != w[n]: w[n] = "[+%s]" % w[n]
	return _text(k, w)
## Wem eine Karte gehoert, "" = allen
static var _von := {}
static func held(id: String) -> String:
	if _von.is_empty(): for h: String in EIGENE: for k: String in EIGENE[h]: _von[k] = h
	return _von.get(id, "")
## Alle Karten, die als Beute vorkommen koennen. held = nur was diese Figur findet, "" = von allen Figuren
static func pool(rang := "", wer := "marthe") -> Array[String]:
	var o: Array[String] = []
	for id: String in D: if D[id].rang in ["h", "s", "k"] and (rang == "" or D[id].rang == rang) and (wer == "" or held(id) in ["", wer]): o.append(id)
	return o
## Die legendaeren Karten einer Figur. Sie stehen in keinem anderen Vorrat
static func legenden(wer: String) -> Array[String]:
	var o: Array[String] = []; for id: String in EIGENE[wer]: if legendaer(id): o.append(id)
	return o
## Karten, die jede Figur finden kann
static func fuer_alle(id: String) -> bool: return Fuer_alle.KARTEN.has(id)
