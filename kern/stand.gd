class_name Stand
extends RefCounted
## Alles, was ein Spielstand umfasst: Fortschritt, laufender Abstieg, laufender Kampf und Einstellungen.
## Geschrieben wird immer erst eine neue Datei, dann getauscht. Die vorige bleibt als .alt liegen und springt ein, wenn die neue nicht lesbar ist.
signal menue
const NAME := "stand.dat"
const OPTIONEN := {"musik": 70, "klang": 80, "vollbild": true, "bilder": 60, "schnell": 0, "ruettel": true, "buehne": true, "hand": true, "suchen": true, "erklaeren": true, "vogel_direkt": true, "vogel_kette": true, "gesehen": "", "sprache": ""}      # sprache leer = wie das Geraet
static var ordner := "user://"
var fort := Fortschritt.new()
var lauf: Lauf
var kampf := {}                       # gesicherter Kampf, leer = keiner
var opt := OPTIONEN.duplicate()
var kaputt := false                   # Spielstand war da, liess sich aber nicht lesen

func sichere() -> bool:
	DirAccess.make_dir_recursive_absolute(ordner); var d := {"form": 1, "version": ProjectSettings.get_setting("application/config/version"), "fort": fort.sichern(), "lauf": lauf.sichern() if lauf else {}, "kampf": kampf, "opt": opt}
	var f := FileAccess.open(ordner + NAME + ".neu", FileAccess.WRITE); if f == null: push_error("Spielstand nicht schreibbar: %d" % FileAccess.get_open_error()); return false
	f.store_var(d); f.close(); if _lies(ordner + NAME + ".neu").is_empty(): var q := FileAccess.open(ordner + NAME + ".neu", FileAccess.READ); push_error("Spielstand unlesbar geschrieben: da %s, oeffnen %d, Laenge %d, Kopf %d, soll %d" % [FileAccess.file_exists(ordner + NAME + ".neu"), FileAccess.get_open_error(), q.get_length() if q else -1, q.get_32() if q and q.get_length() > 3 else -1, var_to_bytes(d).size()]); return false
	var o := DirAccess.open(ordner)
	if o.file_exists(NAME):
		if o.file_exists(NAME + ".alt"): o.remove(NAME + ".alt")
		o.rename(NAME, NAME + ".alt")
	return o.rename(NAME + ".neu", NAME) == OK
## Alles auf Anfang, nur die Einstellungen bleiben. Zweimal gesichert, damit auch die Sicherheitskopie leer ist
func setze_zurueck() -> bool: fort = Fortschritt.new(); lauf = null; kampf = {}; return sichere() and sichere()
static func _lies(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var f := FileAccess.open(p, FileAccess.READ); if f == null or f.get_length() < 8: return {}
	var n := f.get_32(); if n + 4 != f.get_length(): return {}      # abgeschnittene Datei
	f.seek(0); var v: Variant = f.get_var(); return v if v is Dictionary and v.has("fort") else {}
static func lade() -> Stand:
	var s := Stand.new(); var da := false
	for n: String in [NAME, NAME + ".neu", NAME + ".alt"]:
		da = da or FileAccess.file_exists(ordner + n); var d := _lies(ordner + n); if d.is_empty(): continue
		s.fort = Fortschritt.laden(d.fort); s.opt.merge(d.get("opt", {}), true); s.opt.schnell = int(s.opt.schnell); if not d.get("lauf", {}).is_empty(): s.lauf = Lauf.laden(d.lauf); s.kampf = d.get("kampf", {}); if not s.kampf.has("traenke"): s.kampf = {}      # Kampf aus einer Fassung vor 0.2: Er beginnt von vorn
		return s
	s.kaputt = da; return s
func patina(r: String) -> Array: return fort.patina(r)
