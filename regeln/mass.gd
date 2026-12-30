class_name Mass
extends Glut
## Hedwigs Regeln. Sie hat kein Licht: Ihre Karten tragen Zahlen, und jeder Zug hat ein Soll, das naechste ist schon zu sehen.
## h.soll = das Soll dieses Zuges, h.licht = was bis dahin noch fehlt. Gelegt ist also immer soll - licht. Was sonst 1 Licht waere, sind bei ihr 4 Mass.
## Geht die Summe genau auf, ist das eine Punktlandung: Die letzte Karte wirkt zweimal.
## Peilung: die obersten Karten ansehen, ordnen, offen liegen lassen (h.offene). Festpunkte (gegner.fest): Trifft eine Karte einen Markierten, trifft sie jeden Markierten noch einmal.
const LICHT := 4              # so viel Mass ist ein Licht
const SOLL := [10, 14]
const FEST_MAX := 5
const FEST_P := 20            # Prozent, die jeder Festpunkt von einem Treffer weitergibt
const ABW_MAX := 5
const ABW_SCHADEN := 2        # je Abweichung an alle, bei jeder Punktlandung

var landet := false           # die Karte, die gerade wirkt, ist eine Punktlandung
var bezahlt := 0              # Zahl, mit der sie gelegt wurde

func schnappschuss() -> Dictionary:
	var d := super()
	if misst(): d["obere"] = obere(); d["dann"] = naechstes_soll()
	return d
func misst() -> bool: return held == "hedwig"
func lichtwert() -> int: return LICHT if misst() else 1
func gelegt() -> int: return int(h.soll) - int(h.licht)
## Licht aus Karten, Relikten und Traenken. Bei Hedwig waechst dadurch das Soll
func mehr_licht(n: int) -> void:
	if misst(): soll_plus(n * LICHT)
	else: h.licht += n; e("licht", {"n": n})
func soll_plus(n: int) -> void:
	n = maxi(n, -int(h.licht)); if n == 0: return
	h.licht += n; h.soll += n; e("soll", {"n": n})
func _wuerfle_soll() -> int: return z.randi_range(SOLL[0] - int(h.abweichung), SOLL[1] + int(h.abweichung))
## Das Soll des naechsten Zuges, mit allem, was jetzt schon feststeht
func naechstes_soll() -> int: return maxi(int(h.soll_dann) + (int(h.lichtmax) - 3 - int(h.dunkel) + int(h.morgen_licht)) * LICHT + int(h.morgen_soll), 1)
func _neues_soll() -> void:
	if h.soll_dann == 0: h.soll_dann = _wuerfle_soll()
	h.soll = naechstes_soll(); h.licht = h.soll; h.morgen_soll = 0; h.soll_dann = _wuerfle_soll(); h.wieder = -2
## Liegt die Summe jetzt auf dem Soll? Umsonst Gespieltes landet nie, denn seine Zahl ist 0
func _landet(c: int) -> bool:
	if not misst() or c <= 0: return false
	if h.sicher > 0: h.sicher -= 1; return true
	return h.licht <= int(schichten.get("feinmass", 0)) + int(m("toleranz"))
func wuerde_landen(c: int) -> bool: return misst() and c > 0 and c <= h.licht and (h.sicher > 0 or h.licht - c <= int(schichten.get("feinmass", 0)) + int(m("toleranz")))
func _nach_landung(ziel: int) -> void:
	zaehl["landungen"] = int(zaehl.get("landungen", 0)) + 1; h.landungen += 1; zaehl["landung_hoch"] = maxi(int(zaehl.get("landung_hoch", 0)), h.landungen)
	if h.abweichung > 0: schade_alle(ABW_SCHADEN * int(h.abweichung))
	loese("landung", ziel, zaehl.landungen)
func abweichung(n: int) -> void:
	var neu: int = clampi(int(h.abweichung) + n, 0, ABW_MAX) - int(h.abweichung); if neu != 0: h.abweichung += neu; e("abweichung", {"n": neu})

# --- Peilung ---
## So viele Karten liegen oben auf dem Ziehstapel offen
func offen() -> int: return mini(maxi(int(h.offene), 1 if schichten.has("ich_weiss") else 0), zieh.size())
func obere() -> Array:
	var o := []; for i in offen(): o.append(zieh[-1 - i])
	return o
## Zahl der obersten offenen Karte, 0 = es liegt keine offen
func obere_zahl() -> int: return maxi(zahl(zieh[-1]), 0) if offen() > 0 else 0
func zahl(k: Dictionary) -> int: return Blatt.kosten(k, held)
## Eine Karte verlaesst den Ziehstapel, Stelle i
func _aus_dem_stapel(i: int) -> Dictionary:
	var k: Dictionary = zieh[i]; if h.offene > 0 and i >= zieh.size() - int(h.offene): h.offene -= 1
	zieh.remove_at(i); return k
func _obenauf(k: Dictionary) -> void: zieh.append(k); h.offene += 1; e("obenauf", {"karte": k})

# --- Festpunkte ---
func fest_max() -> int: return FEST_MAX + int(m("fest_mehr")) + int(schichten.get("sechster_punkt", 0))
func festpunkt(i: int, n: int) -> void:
	if not lebt(i): return
	n = mini(n, fest_max() - int(gegner[i].fest)); if n <= 0: return
	gegner[i].fest += n; zaehl["festpunkte"] = int(zaehl.get("festpunkte", 0)) + n; zaehl["fest_hoch"] = maxi(int(zaehl.get("fest_hoch", 0)), gegner[i].fest); e("festpunkt", {"ziel": i, "n": n}); loese("festpunkt", i, n)
func markierte() -> Array[int]:
	var o: Array[int] = []; for i in lebende(): if gegner[i].fest > 0: o.append(i)
	return o
func alle_festpunkte() -> int:
	var s := 0; for i in lebende(): s += int(gegner[i].fest)
	return s
func fest_anteil(i: int) -> int: return int(gegner[i].fest) * (FEST_P + int(schichten.get("alles_haengt", 0)) + int(m("fest_p")))
## Ein Treffer von n auf einen Markierten hallt auf allen Markierten nach
func _nachhall(war_fest: bool, n: int) -> void:
	if not war_fest: return
	for i in markierte(): if ausgang == "": schade(i, maxi(roundi(n * fest_anteil(i) / 100.0), 1))

# --- Auswahl ---
func _peile(q: Dictionary, karten: Array, platz: Array) -> void:
	for i: int in platz: zieh.remove_at(i)
	for i in range(karten.size() - 1, -1, -1): zieh.append(karten[i])
	h.offene = maxi(h.offene, mini(q.karten.size(), zieh.size())); zaehl["gepeilt"] = int(zaehl.get("gepeilt", 0)) + q.karten.size(); loese("gepeilt", -1, q.karten.size())

# --- Der Berg irrt sich: einmal je Kampf ist das Soll genau das, was schon daliegt. Ab da schwankt es fuer den ganzen Abstieg staerker. ---
func kann_irren() -> bool: return misst() and ausgang == "" and wahl.is_empty() and h.irrt_weg == 0 and h.abweichung < ABW_MAX and h.wieder > -2 and h.licht > 0 and not letzte.is_empty()

## Karten und Relikte fuer alle Figuren sprechen von Licht. Bei Hedwig steht dort das Soll
static var _licht := RegEx.create_from_string("(im nächsten Zug hast du |hast du )?(im nächsten Zug )?(\\d+|\\[[+-]\\d+\\]|\\{\\w+\\}) Licht( mehr| weniger)?")
## 2 wird 8, [+2] wird [+8]
static func mal_licht(z: String) -> String: var n := int(z.trim_prefix("[+").trim_prefix("[-").trim_suffix("]")) * LICHT; return "[%s%d]" % [z[1], n] if z.begins_with("[") else str(n)
static func sprich(s: String, wer: String) -> String: return s if wer != "hedwig" else sprich_vorlage(s)
## Dasselbe, auch fuer Vorlagen: {n} Licht wird Soll +{4n}, das Vierfache setzt Sprache.fuelle ein
static func sprich_vorlage(s: String) -> String:
	if not "Licht" in s: return s
	s = s.replace("Verbraucht alles Licht: je Licht", "Füllt das Soll auf: je %d Maß" % LICHT).replace("Licht übrig", "Maß übrig").replace("lassen sich für 1 Licht spielen", "lassen sich mit der Zahl %d spielen" % LICHT)
	var o := ""; var ab := 0
	for t: RegExMatch in _licht.search_all(s):
		var zahl_ := t.get_string(3); var z_ := "{4" + zahl_.substr(1) if zahl_.begins_with("{") else mal_licht(zahl_)
		o += s.substr(ab, t.get_start() - ab) + ("im nächsten Zug " if t.get_string(1) != "" or t.get_string(2) != "" else "") + ("Soll −" if t.get_string(4) == " weniger" else "Soll +") + z_; ab = t.get_end()
	return o + s.substr(ab)
