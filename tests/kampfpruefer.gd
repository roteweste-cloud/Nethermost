class_name Kampfpruefer
extends Pruefer
## Gemeinsame Ausgangslagen fuer alle Kampftests: zwei Puppen mit 200 Leben, die nichts tun
func puppen() -> void: Gegner.D = Zonen.alle_gegner().merged({"puppe": {"name": "Puppe", "leben": [200, 200], "zuege": {"nix": {"tun": []}}, "folge": ["nix"]}, "schlaeger": {"name": "Schlaeger", "leben": [200, 200], "zuege": {"hieb": {"tun": [["hieb", 10]]}}, "folge": ["hieb"]}})
func kampf(o := {}) -> Kampf:
	var mit := {"haerte": o.haerte} if o.has("haerte") else {}      # ohne Angabe die blanken Zahlen aus daten/
	mit.merge({"held": o.get("held", "marthe"), "brand": o.get("brand", 0), "quellen": o.get("quellen", []), "leben": 50, "max": 72, "deck": o.get("deck", []), "relikte": o.get("relikte", []), "schluss": o.get("schluss", ""), "verwerfungen": o.get("verwerfungen", []), "gegner": o.get("gegner", ["puppe", "puppe"]), "sohle": o.get("sohle", 1), "traenke": o.get("traenke", []), "art": o.get("art", "kampf"), "saat": o.get("saat", 7)}); return Kampf.beginne(mit)
func lage(o := {}) -> Kampf:
	var k := kampf(o); k.gegner[0].risse = 9; k.stuetzen.assign([7, 4, 5]); k.h.licht = 3; k.h.deckung = 0
	k.hand = [Ader.STAUB, Ader.STAUB, Ader.STAUB]; k.ablage = [Ader.STAUB, Ader.STAUB]; k.zieh = []; k.raus = []
	for i in 12: k.zieh.append(Blatt.neu("ducken", 100 + i))
	return k
func karte(k: Kampf, id: String, plus := false, ziel := 0) -> bool:
	k.hand.append(Blatt.neu(id, 1, plus)); return k.spiele(k.hand.size() - 1, ziel)
func mess(k: Kampf) -> Dictionary:
	var hs := Ader.staub_in(k.hand)
	return {"s0": 200 - k.gegner[0].leben, "s1": 200 - k.gegner[1].leben, "r0": k.gegner[0].risse, "r1": k.gegner[1].risse, "st": k.stuetzen, "d": k.h.deckung, "l": k.h.licht, "hs": hs, "as": Ader.staub_in(k.ablage), "hk": k.hand.size() - hs, "raus": k.raus.size(), "hp": k.h.leben}
## Die legendaeren Karten haben eine eigene Pruefung (legenden.gd)
func ohne_l(karten: Dictionary) -> Dictionary:
	var o := {}; for id: String in karten: if karten[id].rang != "l": o[id] = karten[id]
	return o
