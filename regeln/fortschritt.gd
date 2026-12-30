class_name Fortschritt
extends RefCounted
## Alles, was ueber einen Abstieg hinaus bleibt: Erz, Geaeder, Patina, Praegung, Faehrten, Schichtbuch und Erinnerungen.
## Dazu je Figur ein Rang (raenge.gd): Erfahrung fuellt den Balken, jeder Rang oeffnet ein Paket.
## ausbau() gibt daraus dem naechsten Lauf mit, verbuche() traegt einen beendeten Lauf ein.
const PRAEG := [8, 25, 60]              # so oft gespielt gibt Stufe 1, 2, 3
const PRAEGNAME := ["", "Eingegriffen", "Eingespielt", "Meisterhaft"]
const PLAETZE := 1
const PLAETZE_MAX := 4
## Ausbau der Kaue: einmal mit Erz bezahlt, wirkt immer
const KAUE := {
	"odilie_plus": {"name": "Odilies Großzügigkeit", "text": "Odilie bietet dir vor dem Abstieg auch ein Herzstück an.", "preis": 60, "bild": "relikt/herz_warm"},
	"laden_reroll": {"name": "Stammkundin", "text": "Krummholz legt gegen Lohn neue Ware aus, bis zu dreimal.", "preis": 90, "bild": "weg/troedler"},
	"fuellort_plus": {"name": "Werkzeug im Nachtlager", "text": "Im Nachtlager kannst du auch eine Karte entfernen oder dich stählen.", "preis": 120, "bild": "weg/fuellort"},
	"schrein_sinn": {"name": "Gespür für Schreine", "text": "Öfter ein Schrein auf dem Plan, und ein Brocken mehr brennt.", "preis": 150, "bild": "weg/schrein"},
}
const CHRONIK := 40                       # so viele Abstiege merkt sich die Chronik

var erz := 0
var gekauft: Array[String] = []           # Geaeder: Kaufkennungen
var held := "marthe"                      # mit wem sie zuletzt hinabgestiegen ist. Glut und Praegungen gelten je Figur
var glut_je := {}                         # Figur -> Adern, die gerade gluehen (nur sie wirken, dazu immer die Mitte)
var glut: Array:
	get: return _je(glut_je)
var reife := {}                           # Relikt -> gewonnene Kaempfe
var eigen := {}                           # Relikt -> gewaehlte Eigenheit
var gespielt := {}                        # Karte -> wie oft gespielt
var aktiv_je := {}                        # Figur -> Karten, deren Praegung wirkt
var aktiv: Array:
	get: return _je(aktiv_je)
func _je(d: Dictionary) -> Array:
	if not d.has(held): d[held] = []
	return d[held]
var gesamt := {}                          # Zaehler ueber alle Abstiege
var faehrten: Array[String] = []          # erledigte Faehrten
var abgeholt: Array[String] = []          # davon am Brett abgeholt. Gebucht ist alles schon vorher, hier geht es nur ums Sehen und um die Andenken
var aufgestellt: Array[String] = []       # Andenken, die in der Kaue schon an ihren Platz gefallen sind
var seiten: Array[String] = []            # gefundene Seiten in der Reihenfolge, in der sie kamen
var ungelesen: Array[String] = []
var merk := {}
var gesagt: Array[String] = []            # Gespraeche, die schon gefuehrt sind
var wesen := {}                           # Gesinde: Wesen -> gehoerte Kapitel, <Wesen>_z -> Zwischenworte, <Wesen>_<Figur> -> schon begruesst, fuenfte
var gesprochen := -9                      # bei welchem Abstieg Odilie zuletzt etwas Wichtiges gesagt hat
var kaue: Array[String] = []              # bezahlte Ausbauten
var chronik: Array = []                   # die letzten Abstiege, der neueste zuerst
var tage := {}                            # Tages-Abstieg: Datum -> tiefste Sohle, Etage und Erz
var ep_je := {}                           # Figur -> Erfahrung im laufenden Rang
var rang_je := {}                         # Figur -> erreichter Rang
var entdeckt := {"karten": [], "relikte": [], "traenke": []}      # aus Spielstaenden vor 0.8, damit nichts verloren geht
var wartend: Array = []                   # Kisten und neue Figuren, die noch keiner gesehen hat: {held, rang, ep, name, karten, relikte, traenke, erz} oder {figur}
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
	var da := eigene_adern(); for g: int in Geaeder.GLUT: if da >= g: n += 1
	return n
## Freigelegte Adern dieser Figur, Mitte und Lampe gehoeren allen
func eigene_adern() -> int: return gekauft.filter(func(q: String) -> bool: return Geaeder.passt(held, q)).size()
func _zwilling(id: String) -> String: return "" if not Geaeder.D[id].stufe in [2, 4] else id.left(-1) + ("a" if id.ends_with("b") else "b")
## Laesst eine Ader gluehen oder erloeschen. Die andere Seite einer Gabel wird getauscht. false = kein Platz
func schuere(id: String) -> bool:
	if not hat(id) or Geaeder.D[id].stufe == 0: return false
	if id in glut: glut.erase(id); return true
	if _zwilling(id) in glut: glut[glut.find(_zwilling(id))] = id; return true
	if glut.size() >= glut_max(): return false
	glut.append(id); return true
func aktiver(id: String) -> bool: return hat(id) and (Geaeder.D[id].stufe == 0 or id in glut)
func baue_aus(id: String) -> bool:
	if id in kaue or erz < int(KAUE[id].preis): return false
	erz -= int(KAUE[id].preis); kaue.append(id); return true
## Hoechste waehlbare Stufe. Wer Sohle 3 bezwingt, darf eine Stufe hoeher als zuvor
func druck_max() -> int: return clampi(maxi(wert("druck_frei_hoch"), 1 if wert("sohle_hoch") > 3 else 0), 0, Tiefe.DRUCK.size())
# --- Patina und Praegung ---
func patina(r: String) -> Array: return [Patina.stufe(int(reife.get(r, 0))), int(eigen.get(r, -1))]
## Legendaere Karten zeigt die Sammlung, sobald sie einmal gespielt sind
func kennt_karte(id: String) -> bool: return gespielt.has(id) if Blatt.legendaer(id) else id in frei("karten")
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
	var o := {}      # als Verzeichnis, damit nichts doppelt vorkommt
	for id: String in Faehrten.ANFANG[was]: o[id] = true
	for f in faehrten: for id: String in Faehrten.D[f].gibt.get(was, []): o[id] = true
	if was in Raenge.TEILE:
		for h: String in rang_je: for n in mini(rang(h), Raenge.zahl(h)): for id: String in Raenge.paket(h, n + 1)[was]: o[id] = true
		for id: String in entdeckt[was]: o[id] = true
	return o.keys()
# --- Erfahrung und Raenge ---
func rang(h := "") -> int: return int(rang_je.get(h if h != "" else held, 0))
func ep(h := "") -> int: return int(ep_je.get(h if h != "" else held, 0))
func bis_rang(h := "") -> int: return Raenge.kosten(rang(h) + 1) - ep(h)
## Traegt Erfahrung fuer die Figur ein, die gerade dran ist. Jeder neue Rang wird gleich gebucht, seine Kiste wartet in wartend.
func gib_ep(n: int) -> void:
	ep_je[held] = ep() + n
	while ep() >= Raenge.kosten(rang() + 1):
		var r := rang() + 1; var p := Raenge.paket(held, r); var e: int = p.erz; var kiste := {"held": held, "rang": r, "name": p.name}
		for was: String in Raenge.TEILE: var da := frei(was); kiste[was] = p[was].filter(func(id: String) -> bool: return not id in da); e += (p[was].size() - kiste[was].size()) * Raenge.ERZ_DOPPELT
		kiste["erz"] = e; erz += e; ep_je[held] = ep() - Raenge.kosten(r); rang_je[held] = r; wartend.append(kiste)
## Wofuer es in diesem Abstieg Erfahrung gibt: [[Aufschrift, wie oft, Erfahrung], ...]
func _ep_zeilen(l: Lauf) -> Array:
	var o := []; var neu := func(t: String, n: int, e: int) -> void: if n > 0 and e > 0: o.append([t, n, e])
	var etagen := (l.sohle - 1) * (Weg.ETAGEN + 1) + maxi(l.etage + 1, 0) - (Lauf.PROBE_AB if l.probe() else 0); neu.call("Etagen", etagen, etagen * Raenge.EP.etage)
	for q: Array in [["Kämpfe", "sieg_kampf", "kampf"], ["Brocken", "sieg_brocken", "brocken"], ["Wächter", "sieg_waechter", "waechter"], ["Ohne Kratzer", "unversehrt", "unversehrt"]]: var n: int = int(l.stat.get(q[1], 0)); neu.call(q[0], n, n * Raenge.EP[q[2]])
	if l.ausgang == "aufgefahren": neu.call("Lebend aufgefahren", 1, Raenge.EP.aufgefahren)
	if not l.probe(): var tiefer := l.sohle - maxi(wert("sohle_%s_hoch" % l.held()), 1); neu.call("Tiefer als je zuvor", tiefer, tiefer * Raenge.EP.sohle)
	if wert("runs_" + l.held()) == 0: neu.call(Sprache.f("Erste Schicht mit %s", Helden.D[l.held()].name), 1, Raenge.EP.erste)
	var summe := 0; for q: Array in o: summe += q[2]
	if l.druck() > 0: neu.call("Tiefendruck", l.druck(), summe * l.druck() * Raenge.DRUCK_P / 100)
	if l.probe(): for q: Array in o: q[2] = maxi(q[2] / 2, 1)
	return o
## Welche Figuren schon hinabsteigen duerfen
func figuren() -> Array: var a := frei("aspekte"); return Helden.D.keys().filter(func(h: String) -> bool: return Helden.D[h].aspekte.any(func(q: String) -> bool: return q in a))
func ausbau() -> Dictionary:
	var q := []; var scharf := []; var tausch := []
	for id: String in Geaeder.D:
		if not aktiver(id) or not Geaeder.passt(held, id): continue
		var d: Dictionary = Geaeder.D[id]; scharf.append_array(d.get("scharf", [])); tausch.append_array(d.get("tausch", []))
		if d.has("haken") or d.has("mod") or d.has("lauf"): q.append({"haken": d.get("haken", []), "mod": d.get("mod", {}), "lauf": d.get("lauf", {})})
	var pa := {}; for r: String in reife: if Patina.stufe(int(reife[r])) > 0: pa[r] = patina(r)
	var pr := {}; for k in aktiv.slice(0, plaetze()): if praegstufe(k) > 0: pr[k] = praegstufe(k)
	return {"quellen": q, "scharf": scharf, "tausch": tausch, "patina": pa, "praegung": pr, "karten": frei("karten"), "relikte": frei("relikte"), "funde": frei("funde"), "traenke": frei("traenke"), "schluss": frei("schluss"), "kaue": kaue.duplicate(), "merk": merk.duplicate()}

## Traegt einen beendeten Abstieg ein. Gibt zurueck, was neu ist: erz, faehrten, seiten, reif (Relikte), gepraegt (Karten),
## ep (Zeilen aus _ep_zeilen), vor = [Rang, Erfahrung] davor, rekorde (Zaehler). Kisten und neue Figuren stehen in wartend.
func verbuche(l: Lauf) -> Dictionary:
	var neu := {"erz": l.erz, "faehrten": [], "seiten": [], "reif": [], "gepraegt": [], "ep": _ep_zeilen(l), "vor": [rang(l.held()), ep(l.held())], "rekorde": []}; held = l.held(); var siege := l.kaempfe - (1 if l.ausgang == "gefallen" and l.letzter != "" else 0)
	erz += l.erz; l.zaehle("runs"); l.zaehle("runs_" + held); l.stat["sohle_%s_hoch" % held] = l.sohle; l.zaehle("erz", l.erz)
	if wert("runs") > 0: neu.rekorde = l.stat.keys().filter(func(n: String) -> bool: return n.ends_with("_hoch") and wert(n) > 0 and int(l.stat[n]) > wert(n))
	for n: String in l.stat: gesamt[n] = maxi(wert(n), l.stat[n]) if n.ends_with("_hoch") else wert(n) + int(l.stat[n])
	for r: String in l.relikte:
		if not Relikte.D.has(r): continue      # Herzstuecke reifen nicht
		var vor := Patina.stufe(int(reife.get(r, 0))); reife[r] = int(reife.get(r, 0)) + int(l.reife.get(r, 0))
		if Patina.stufe(reife[r]) > vor: neu.reif.append(r)
	for k: String in l.gespielt:
		if not Blatt.D.has(k) or Blatt.hindernis(k): continue
		var vor := praegstufe(k); gespielt[k] = int(gespielt.get(k, 0)) + int(l.gespielt[k])
		if praegstufe(k) > vor: neu.gepraegt.append(k)
		if vor == 0 and praegstufe(k) > 0 and aktiv.size() < plaetze(): aktiv.append(k)
	var tag := int(l.start.get("tag", 0)); if tag > 0: merk.merge(l.merk, true)      # der Tages-Abstieg kennt die alten Erinnerungen nicht
	else: merk = l.merk.duplicate()
	letzter = {"ausgang": l.ausgang, "sohle": l.sohle, "etage": l.etage, "gegner": l.letzter, "kaempfe": l.kaempfe, "siege": siege, "schluss": l.schluss}
	chronik.push_front({"datum": Time.get_date_string_from_system(), "saat": l.saat, "aspekt": l.aspekt(), "druck": l.druck(), "tag": tag, "sohle": l.sohle, "etage": l.etage, "ausgang": l.ausgang, "gegner": l.letzter, "erz": l.erz, "kaempfe": l.kaempfe, "schluss": l.steine(), "relikte": l.relikte.duplicate(), "deck": l.deck.map(func(c: Dictionary) -> Array: return [c.id, c.plus])}); chronik.resize(mini(chronik.size(), CHRONIK))
	if tag > 0 and (not tage.has(tag) or [l.sohle, l.etage, l.erz] > tage[tag]): tage[tag] = [l.sohle, l.etage, l.erz]
	for q: Array in neu.ep: gib_ep(q[2])
	neu.merge(pruefe(), true); return neu
## Was mitten im Abstieg gerade gelungen ist, jedes nur einmal: [["faehrte" | "patina" | "praegung", Kennung], ...]. Rechnet nur zusammen, gebucht wird erst in verbuche.
func pruefe_live(l: Lauf, k: Kampf = null) -> Array:
	var o := []; var zaehl: Dictionary = {} if k == null else k.zaehl; var verlauf: Dictionary = {} if k == null else k.verlauf
	var stand := func(n: String) -> int:
		var teile := [wert(n), int(l.stat.get(n, 0)), int(zaehl.get(n, 0)) if not n.ends_with("_zug") else 0]; return teile.max() if n.ends_with("_hoch") else teile[0] + teile[1] + teile[2]
	for f: String in Faehrten.D: if not f in faehrten and stand.call(Faehrten.D[f].was) >= int(Faehrten.D[f].n): o.append(["faehrte", f])
	for r: String in l.reife: if Relikte.D.has(r) and r in l.relikte and Patina.stufe(int(reife.get(r, 0)) + int(l.reife[r])) > Patina.stufe(int(reife.get(r, 0))): o.append(["patina", r])
	for c: String in Blatt.pool("", ""):
		var n: int = int(l.gespielt.get(c, 0)) + int(verlauf.get(c, 0)); if n == 0: continue
		var alt := int(gespielt.get(c, 0)); if PRAEG.any(func(g: int) -> bool: return alt < g and alt + n >= g): o.append(["praegung", c])
	o = o.filter(func(q: Array) -> bool: return not "%s %s" % q in l.gemeldet); for q: Array in o: l.gemeldet.append("%s %s" % q)
	return o
## Erledigt alle erfuellten Faehrten und findet Seiten. Auch nach Kaeufen im Geaeder aufrufen.
func pruefe() -> Dictionary:
	gesamt["geaeder"] = gekauft.size(); var o := {"faehrten": [], "seiten": []}; var da := figuren()
	for f: String in Faehrten.D: if not f in faehrten and wert(Faehrten.D[f].was) >= int(Faehrten.D[f].n): faehrten.append(f); o.faehrten.append(f); erz += int(Faehrten.D[f].gibt.get("erz", 0)); gib_ep(int(Faehrten.D[f].ep))
	for h: String in figuren(): if not h in da: wartend.append({"figur": h})
	for m: String in merk: gesamt["merk_" + m] = 1
	for s: String in Schichtbuch.D: if not s in seiten and wert(Schichtbuch.D[s].was) >= int(Schichtbuch.D[s].n): seiten.append(s); ungelesen.append(s); o.seiten.append(s)
	return o

## Faehrten, deren Belohnung noch am Brett haengt
func zu_holen() -> Array: return faehrten.filter(func(f: String) -> bool: return not f in abgeholt)
## Holt eine erledigte Faehrte ab. Gibt die Andenken zurueck, die dadurch dazukommen
func hole_ab(f: String) -> Array:
	if not f in faehrten or f in abgeholt: return []
	var vor := Andenken.da(abgeholt); abgeholt.append(f); return Andenken.da(abgeholt).filter(func(a: String) -> bool: return not a in vor)
## Andenken, die abgeholt sind, aber in der Kaue noch keiner gesehen hat
func neue_andenken() -> Array: return Andenken.da(abgeholt).filter(func(a: String) -> bool: return not a in aufgestellt)
## Merkt sich, was das Wesen gerade erzaehlt hat (Wesen.waehle). Ein neues Kapitel steht danach ungelesen im Schichtbuch
func hoere(wort: Dictionary) -> void:
	for k: String in wort.dazu: wesen[k] = maxi(int(wesen.get(k, 0)), int(wort.dazu[k]))
	if wort.dazu.has(wort.wer) and not "g_" + wort.wer in ungelesen: ungelesen.append("g_" + wort.wer)
const FELDER := ["erz", "gekauft", "held", "glut_je", "reife", "eigen", "gespielt", "aktiv_je", "gesamt", "faehrten", "seiten", "ungelesen", "merk", "gesagt", "letzter", "kaue", "chronik", "tage", "ep_je", "rang_je", "entdeckt", "wartend", "wesen", "gesprochen", "abgeholt", "aufgestellt"]
func sichern() -> Dictionary:
	var d := {}
	for f: String in FELDER: var v: Variant = get(f); d[f] = v.duplicate(true) if v is Array or v is Dictionary else v
	return d
static func laden(d: Dictionary) -> Fortschritt:
	var f := Fortschritt.new()
	for n: String in ["glut", "aktiv"]: if d.has(n): f.get(n + "_je")["marthe"] = Array(d[n]).duplicate()      # bis 0.4 gab es nur Marthe
	for n: String in FELDER:
		if not d.has(n): continue
		if f.get(n) is Array: (f.get(n) as Array).assign(d[n].duplicate(true))
		else: f.set(n, d[n].duplicate(true) if d[n] is Dictionary else d[n])
	if not d.has("rang_je"): f._aus_alt()
	if not d.has("abgeholt"): f.abgeholt.assign(f.faehrten)      # vor 1.0 gab es nichts abzuholen
	return f
## Spielstaende vor 0.8 kannten keine Raenge. Was offen war, bleibt offen, und jede Figur faengt mit dem Rang an, der dazu passt.
func _aus_alt() -> void:
	for f in faehrten: for was: String in Raenge.TEILE: entdeckt[was].append_array(Faehrten.ALT.get(f, {}).get(was, []))
	for h: String in Raenge.D:
		var da := 0; var alle := 0
		for r in range(2 if h == "marthe" else 1, Raenge.zahl(h) + 1):      # Marthes erster Rang ist gross und kam immer nach dem ersten Abstieg
			var p := Raenge.paket(h, r); for was: String in Raenge.TEILE: alle += p[was].size(); da += p[was].filter(func(id: String) -> bool: return id in entdeckt[was]).size()
		var eins := 1 if h == "marthe" else 0; var n := (Raenge.zahl(h) - eins) * da / alle
		if h == "marthe": n = n + 1 if "erste_fahrt" in faehrten else 0
		elif not h in figuren(): n = 0
		if n > 0: rang_je[h] = n
## Was eine Faehrte oeffnet, in Worten
static func lohn(f: String) -> String:
	var g: Dictionary = Faehrten.D[f].gibt; var t := [Sprache.f("%d Erfahrung", Faehrten.D[f].ep)]
	if g.has("funde"): t.append(Sprache.f("%d neue Funde", g.funde.size()) if g.funde.size() > 1 else Sprache.t("ein neuer Fund"))
	if g.has("schluss"): t.append(Sprache.f("Schlusssteine %s" if g.schluss.size() > 1 else "Schlussstein %s", Sprache.reihe(g.schluss.map(func(k: String) -> String: return Relikte.SCHLUSSSTEINE[k].name), ", ")))
	if g.has("aspekte"): t.append(Sprache.f("Aspekt %s", Sprache.reihe(g.aspekte.map(func(k: String) -> String: return Helden.ASPEKTE[k].name), ", ")))
	if g.has("plaetze"): t.append(Sprache.t("ein Platz mehr für Prägungen"))
	if g.has("erz"): t.append(Sprache.f("%d Erz", g.erz))
	return Sprache.reihe(t, ", ")
