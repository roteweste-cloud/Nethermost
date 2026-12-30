extends Pruefer
## Aktualisierung: Versionsvergleich, Angebot lesen, entpacken, austauschen und zuruecknehmen
func _initialize() -> void: _los.call_deferred()
func _los() -> void:
	var u: Node = root.get_node("Update"); var nb: GDScript = load("res://ansicht/neuigkeiten.gd")
	for q: Array in [["v1.1.0", "1.0.0", true], ["1.0.0", "1.0.0", false], ["1.10.0", "1.9.9", true], ["1.0", "1.0.0", false], ["0.9.9", "1.0.0", false]]: ok(u.neuer(q[0], q[1]) == q[2], "Version %s neuer als %s: %s" % q)
	ok(u.teile("v1.x").is_empty() and u.teile("").is_empty(), "Keine Version"); var n := "Nethermost-Windows-x64.zip"
	var p := {"name": n, "browser_download_url": u.PAKETE + "v2.0.0/" + n, "digest": "sha256:" + "a".repeat(64), "size": 5}; var r: Dictionary = u.lies({"tag_name": "v2.0.0", "body": "## 2.0.0\r\n- Neu\r\n\r\n## Herunterladen\r\n| x |", "assets": [p]}, n)
	ok(r.get("version") == "2.0.0" and r.get("notizen") == "## 2.0.0\n- Neu", "Angebot gelesen"); ok(u.lies({"tag_name": "v2.0.0", "assets": [p]}, "Nethermost-SteamDeck.tar.gz").is_empty(), "Paket fehlt")
	for q: Array in [["browser_download_url", "https://example.com/x.zip"], ["digest", ""], ["size", 0]]: var k := p.duplicate(); k[q[0]] = q[1]; ok(u.lies({"tag_name": "v2.0.0", "assets": [k]}, n).is_empty(), "Abgelehnt bei falschem Feld " + q[0])
	ok((nb.chronik() as String).get_slice("\n## ", 1).begins_with(u.version() + " "), "CHANGELOG.md beginnt mit der aktuellen Version")
	for t: String in (nb.chronik() as String).split("\n## ").slice(1): var g: Dictionary = nb.zaehle(t); ok(not g.is_empty() and not g.has(""), "Punkt ohne Gruppe in Version " + t.get_slice(" ", 0))
	var bild: String = nb.gestalte("## 9.0.0\nText\n\n**Neu**\n- **A:** b [c]\n- d\n\n**Behoben**\n- e"); ok("2 neu" in bild and "1 behoben" in bild and not "angepasst" in bild and not "**" in bild and "[lb]c]" in bild, "Gruppen gezeigt: " + bild); ok(nb.zaehle("## 1\n- x").has(""), "Punkt ohne Gruppe erkannt")
	# Notizen und Neuigkeiten in jeder Sprache, auch mit Windows-Zeilenenden
	var vorher: String = Sprache.jetzt; var koerper := "## 2.0.0\r\nDeutsch\r\n\r\n## Herunterladen\r\n| x |\r\n\r\n<!-- notizen:en\r\n## 2.0.0\r\n**New**\r\n- English\r\n-->\r\n"
	for s: String in Sprache.LISTE:
		Sprache.stelle(s); var c: String = nb.chronik(); ok(c.get_slice("\n## ", 1).begins_with(u.version() + " "), "Neuigkeiten %s beginnen mit der aktuellen Version" % s); ok(c.split("\n## ").size() == FileAccess.get_file_as_string("res://CHANGELOG.md").split("\n## ").size(), "Neuigkeiten %s: alle Versionen da" % s)
		for t: String in c.split("\n## ").slice(1): var g: Dictionary = nb.zaehle(t); ok(not g.is_empty() and not g.has(""), "%s: Punkt ohne Gruppe in Version %s" % [s, t.get_slice(" ", 0)])
		ok(u.notizen(koerper) == ("## 2.0.0\n**New**\n- English" if s == "en" else "## 2.0.0\nDeutsch"), "Notizen in " + s)
	Sprache.stelle(vorher)
	var o := "user://test_%x_update" % ProjectSettings.globalize_path("res://").hash(); u.leere(o); DirAccess.make_dir_recursive_absolute(o + "/ziel"); DirAccess.make_dir_recursive_absolute(o + "/boese")
	for boese: bool in [false, true]:
		var z := ZIPPacker.new(); z.open(o + "/p.zip")
		for d: String in ["Nethermost/Nethermost.exe", "Nethermost/Nethermost.pck"] + (["Nethermost/../boese.txt"] if boese else []): z.start_file(d); z.write_file(d.to_utf8_buffer()); z.close_file()
		z.close(); var f: String = u._pruefe_und_entpacke(o + "/p.zip", FileAccess.get_sha256(o + "/p.zip"), o + ("/boese" if boese else "/neu"), true, "Nethermost.exe"); ok((f != "") == boese, "ZIP entpackt: %s" % f)
	ok(not FileAccess.file_exists(o + "/boese.txt"), "Kein Ausbruch aus dem Ordner"); ok(u._pruefe_und_entpacke(o + "/p.zip", "0", o + "/neu", true, "Nethermost.exe") != "", "Falsche Pruefsumme abgelehnt")
	for d: String in ["Nethermost.exe", "Nethermost.pck", "eigenes.txt"]: u._schreibe(o + "/ziel/" + d, "alt".to_utf8_buffer())
	# Ein Ordner auf dem Platz der gesicherten Datei laesst das Umbenennen mitten im Tausch scheitern
	var sperre: String = o + "/ziel/Nethermost.pck" + u.ALT; DirAccess.make_dir_recursive_absolute(sperre + "/x"); ok(not u.tausche(o + "/neu", o + "/ziel"), "Tausch scheitert")
	ok(FileAccess.get_file_as_string(o + "/ziel/Nethermost.exe") == "alt" and FileAccess.get_file_as_string(o + "/ziel/Nethermost.pck") == "alt", "Alter Stand ist zurueck"); u.leere(sperre)
	ok(u.tausche(o + "/neu", o + "/ziel"), "Tausch klappt"); ok(FileAccess.get_file_as_string(o + "/ziel/Nethermost.exe") == "Nethermost/Nethermost.exe" and FileAccess.get_file_as_string(o + "/ziel/eigenes.txt") == "alt", "Neue Dateien da, fremde unberuehrt"); u.leere(o); fertig("update")
