class_name Fortschritt
extends RefCounted
## Alles, was ueber einen Abstieg hinaus bleibt: Erz, Geaeder, Patina, Praegung, Faehrten, Schichtbuch und Erinnerungen.
## ausbau() gibt daraus dem naechsten Lauf mit, verbuche() traegt einen beendeten Lauf ein.
const PRAEG := [30, 120, 300]              # so oft gespielt gibt Stufe 1, 2, 3
const PRAEGNAME := ["", "Eingegriffen", "Eingespielt", "Meisterhaft"]
const PLAETZE := 1
const PLAETZE_MAX := 3

var erz := 0
var gekauft: Array[String] = []           # Geaeder: Kaufkennungen
var glut: Array[String] = []              # Adern, die gerade gluehen (nur sie wirken, dazu immer die Mitte)
var reife := {}                           # Relikt -> gewonnene Kaempfe
var eigen := {}                           # Relikt -> gewaehlte Eigenheit
var gespielt := {}                        # Karte -> wie oft gespielt
var aktiv: Array[String] = []             # Karten, deren Praegung wirkt
var gesamt := {}                          # Zaehler ueber alle Abstiege
var faehrten: Array[String] = []          # erledigte Faehrten
var seiten: Array[String] = []            # gefundene Seiten in der Reihenfolge, in der sie kamen
var ungelesen: Array[String] = []
var merk := {}
var gesagt: Array[String] = []            # Gespraeche, die schon gefuehrt sind
var letzter := {}                         # Kurzfassung des letzten Abstiegs fuer die Gespraeche

func wert(n: String) -> int: return int(gesamt.get(n, 0))
# --- Geaeder ---
func hat(id: String) -> bool: return Geaeder.kauf(id) in gekauft
func preis(id: String) -> int: return Geaeder.PREIS[Geaeder.D[id].stufe]
func offen(id: String) -> bool: var v := Geaeder.davor(id); return not hat(id) and (v == "" or v in gekauft) and (Geaeder.D[id].ast != "staub" or "erste_fahrt" in faehrten)
func kaufbar(id: String) -> bool: return offen(id) and erz >= preis(id)
func kaufe(id: String) -> bool:
	if not kaufbar(id): return false
	erz -= preis(id); gekauft.append(Geaeder.kauf(id)); if glut.size() < glut_max(): schuere(id)
	return true
## Wie viele Adern zugleich gluehen: waechst mit der Zahl der freigelegten
func glut_max() -> int:
	var n := 0
	for g: int in Geaeder.GLUT: if gekauft.size() >= g: n += 1
	return n
func _zwilling(id: String) -> String: return "" if not Geaeder.D[id].stufe in [2, 4] else id.left(-1) + ("a" if id.ends_with("b") else "b")
## Laesst eine Ader gluehen oder erloeschen. Die andere Seite einer Gabel wird getauscht. false = kein Platz
func schuere(id: String) -> bool:
	if not hat(id) or Geaeder.D[id].stufe == 0: return false
	if id in glut: glut.erase(id); return true
	if _zwilling(id) in glut: glut[glut.find(_zwilling(id))] = id; return true
	if glut.size() >= glut_max(): return false
	glut.append(id); return true
func aktiver(id: String) -> bool: return hat(id) and (Geaeder.D[id].stufe == 0 or id in glut)
# --- Patina und Praegung ---
func patina(r: String) -> Array: return [Patina.stufe(int(reife.get(r, 0))), int(eigen.get(r, -1))]
func praegstufe(k: String) -> int:
	var s := 0; if not Blatt.D.has(k) or not Blatt.D[k].rang in ["h", "s", "k"]: return 0      # Grundkarten nehmen keine Praegung an
	for g: int in PRAEG: if int(gespielt.get(k, 0)) >= g: s += 1
	return s
func plaetze() -> int: return mini(PLAETZE + _gaben("plaetze"), PLAETZE_MAX)
func _gaben(was: String) -> int:
	var n := 0
	for f in faehrten: n += int(Faehrten.D[f].gibt.get(was, 0))
	return n
func schalte(k: String) -> bool:
	if k in aktiv: aktiv.erase(k); return true
	if praegstufe(k) == 0 or aktiv.size() >= plaetze(): return false
	aktiv.append(k); return true
# --- Freigeschaltet ---
func frei(was: String) -> Array:
	var o: Array = Faehrten.ANFANG[was].duplicate()
	for f in faehrten: o.append_array(Faehrten.D[f].gibt.get(was, []))
	return o
func ausbau() -> Dictionary:
	var q := []; var scharf := []; var tausch := []
	for id: String in Geaeder.D:
		if not aktiver(id): continue
		var d: Dictionary = Geaeder.D[id]; scharf.append_array(d.get("scharf", [])); tausch.append_array(d.get("tausch", []))
		if d.has("haken") or d.has("mod") or d.has("lauf"): q.append({"haken": d.get("haken", []), "mod": d.get("mod", {}), "lauf": d.get("lauf", {})})
	var pa := {}; for r: String in reife: if Patina.stufe(int(reife[r])) > 0: pa[r] = patina(r)
	var pr := {}; for k in aktiv.slice(0, plaetze()): if praegstufe(k) > 0: pr[k] = praegstufe(k)
	return {"quellen": q, "scharf": scharf, "tausch": tausch, "patina": pa, "praegung": pr, "karten": frei("karten"), "relikte": frei("relikte"), "funde": frei("funde"), "traenke": frei("traenke"), "schluss": frei("schluss"), "merk": merk.duplicate()}

## Traegt einen beendeten Abstieg ein. Gibt zurueck, was neu ist: erz, faehrten, seiten, reif (Relikte), gepraegt (Karten)
func verbuche(l: Lauf) -> Dictionary:
	var neu := {"erz": l.erz, "faehrten": [], "seiten": [], "reif": [], "gepraegt": []}; var siege := l.kaempfe - (1 if l.ausgang == "gefallen" and l.letzter != "" else 0)
	erz += l.erz; l.zaehle("runs"); l.zaehle("erz", l.erz)
	for n: String in l.stat: gesamt[n] = maxi(wert(n), l.stat[n]) if n.ends_with("_hoch") else wert(n) + int(l.stat[n])
	for r: String in l.relikte:
		if not Relikte.D.has(r): continue      # Herzstuecke reifen nicht
		var vor := Patina.stufe(int(reife.get(r, 0))); reife[r] = int(reife.get(r, 0)) + int(l.reife.get(r, 0))
		if Patina.stufe(reife[r]) > vor: neu.reif.append(r)
	for k: String in l.gespielt:
		if k == "staub": continue
		var vor := praegstufe(k); gespielt[k] = int(gespielt.get(k, 0)) + int(l.gespielt[k])
		if praegstufe(k) > vor: neu.gepraegt.append(k)
		if vor == 0 and praegstufe(k) > 0 and aktiv.size() < plaetze(): aktiv.append(k)
	merk = l.merk.duplicate(); letzter = {"ausgang": l.ausgang, "sohle": l.sohle, "gegner": l.letzter, "kaempfe": l.kaempfe, "siege": siege, "schluss": l.schluss}
	neu.merge(pruefe(), true); return neu
## Erledigt alle erfuellten Faehrten und findet Seiten. Auch nach Kaeufen im Geaeder aufrufen.
func pruefe() -> Dictionary:
	gesamt["geaeder"] = gekauft.size(); var o := {"faehrten": [], "seiten": []}
	for f: String in Faehrten.D: if not f in faehrten and wert(Faehrten.D[f].was) >= int(Faehrten.D[f].n): faehrten.append(f); o.faehrten.append(f); erz += int(Faehrten.D[f].gibt.get("erz", 0))
	for m: String in merk: gesamt["merk_" + m] = 1
	for s: String in Schichtbuch.D: if not s in seiten and wert(Schichtbuch.D[s].was) >= int(Schichtbuch.D[s].n): seiten.append(s); ungelesen.append(s); o.seiten.append(s)
	return o

const FELDER := ["erz", "gekauft", "glut", "reife", "eigen", "gespielt", "aktiv", "gesamt", "faehrten", "seiten", "ungelesen", "merk", "gesagt", "letzter"]
func sichern() -> Dictionary:
	var d := {}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
static func laden(d: Dictionary) -> Fortschritt:
	var f := Fortschritt.new()
	for n: String in FELDER:
		if not d.has(n): continue
		if f.get(n) is Array: (f.get(n) as Array).assign(d[n].duplicate(true))
		else: f.set(n, d[n].duplicate(true) if d[n] is Dictionary else d[n])
	return f
