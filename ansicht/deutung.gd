class_name Deutung
## Uebersetzt, was Gegner vorhaben und was sie besonders macht, in Bilder und Saetze.
## Absicht: Kennung -> [Zeichen, Satz]
const ABSICHT := {
	"hieb": ["hieb", "Greift an"], "saugt": ["saugt", "Greift an und heilt sich um das, was durchkommt"], "platzt": ["platzt", "Platzt: trifft dich und geht dabei selbst drauf"],
	"starr": ["starr", "Setzt diesen Zug aus"], "laedt": ["laedt", "Holt weit aus. Der nächste Hieb wird schwer"], "panzer": ["panzer", "Gibt sich Deckung"], "panzer_alle": ["panzer", "Gibt allen Gegnern Deckung"],
	"wucht": ["wucht", "Wird stärker"], "wucht_alle": ["wucht", "Feuert alle an, danach schlagen sie härter zu"], "heilen": ["heilen", "Heilt sich"], "heilen_alle": ["heilen", "Heilt alle Gegner"],
	"schutt": ["schutt", "Wirft dir Schutt in die Ablage"], "zehrung": ["zehrung", "Lässt dich zehren"], "muerbe": ["muerbe", "Macht dich mürbe"], "blendung": ["blendung", "Blendet dich"], "klamm": ["klamm", "Macht dich klamm"],
	"dunkel": ["dunkel", "Nimmt dir Licht"], "frost": ["frost", "Friert Karten deiner nächsten Hand ein"], "rost": ["rost", "Lässt deine Deckung rosten"], "ruf": ["ruf", "Ruft Verstärkung"], "nimmt": ["nimmt", "Schnappt sich eine deiner Karten"],
	"flieht": ["flieht", "Will fliehen"], "stiehlt": ["stiehlt", "Will deinen Lohn"],
}
## Eigenheiten, die immer gelten: Kennung -> [Zeichen, Titel, Satz]
const EIGEN := {
	"dornen": ["dornen", "Dornen", "Jeder Treffer mit einer Angriffskarte trifft auch dich: {n} Schaden."],
	"schuppen": ["schuppen", "Schuppen", "Jeder Treffer macht {n} Schaden weniger, mindestens aber 1."],
	"kruste": ["kruste", "Kruste", "Gibt sich nach jedem Zug {n} Deckung."],
	"waechst": ["wucht", "Wächst", "Wird nach jedem Zug um {n} stärker."],
	"trauer": ["wucht", "Rudel", "Fällt ein anderer Gegner, wird dieser um {n} stärker."],
	"nebel": ["blendung", "Nebel", "Nimmt nur halben Schaden, solange noch ein anderer Gegner steht."],
	"hoechstens": ["panzer", "Zäh", "Verliert in jedem Zug höchstens {n} Leben. Heute noch {r}."],
	"kehrt_wieder": ["kehrt_wieder", "Kehrt wieder", "Steht nach dem ersten Fall mit {n} % seines Lebens noch einmal auf."],
}
## Zeichen neben dem Lebensbalken, Reihenfolge wie angezeigt. Ein eigenes Bild steht nur da, wo es nicht wie die Kennung heisst
const ZUSTAND := {"wucht": "", "wucht_zug": "zeichen/wucht", "echo": "", "geist": "", "muerbe": "", "blendung": "", "starr": "", "klamm": "", "dunkel": "", "zehrung": "", "frost": "", "rost": "", "morgen_licht": "ding/lampe_an", "morgen_karten": "ding/ziehstapel", "dieb": "ding/lohn"}
## Worauf man sich beim Waechter einstellen sollte, ein Satz
const WAECHTER := {
	"foerdermaschine": "Schlägt oft und schwer, dazwischen sammelt sie Wucht. Unter der Hälfte schüttet sie dir Schutt ins Deck.",
	"alter_mann": "Ruft Tropflinge herbei. Wer viele auf einmal trifft, hat es leichter.",
	"mundloch": "Nimmt dir Karten weg und saugt sich gesund. Lass ihm keine Zeit.",
	"turmuhr": "Zählt deine Karten: Bei jeder zwölften schlägt sie zu.",
	"buergermeister": "Versteckt sich hinter seinen Leuten und greift in deine Lohntüte.",
	"letzte_bahn": "Klingelt, bevor sie dich überfährt. Dann hilft nur dicke Deckung.",
	"krake": "Seine Fangarme wachsen nach, die Tinte nimmt dir die Sicht.",
	"heimkehr": "Steht nach dem Untergang noch einmal auf. Heb dir etwas auf.",
	"wal": "Verliert je Treffer höchstens 60 Leben. Viele Treffer schlagen einen großen.",
	"sonne": "Glüht nach dem Erlöschen noch einmal auf und lässt dich brennen.",
	"himmelsschmied": "Seine Schuppen schlucken kleine Treffer. Schlag hart zu.",
	"klopferin": "Dreimal kurz, dann einmal lang. Zähl mit.",
}
## Verwerfungen und ihre Zeichen
const VERWERFUNG := {"harter_berg": "zeichen/panzer", "wilder_berg": "zeichen/wucht", "schwere_brocken": "weg/brocken", "glimmende_brocken": "zeichen/brennend", "schwere_waechter": "weg/waechter", "loser_schutt": "zeichen/schutt", "giftige_wetter": "zeichen/zehrung", "kalte_sohle": "zeichen/frost", "rostige_nieten": "zeichen/rost", "enge_taschen": "ding/tasche",
	"knappes_oel": "ding/lampe_aus", "alte_rechnung": "weg/troedler", "magerer_lohn": "ding/lohn", "truebes_licht": "weg/dunkel", "undichter_guertel": "trank/scherben", "tieferer_druck": "zeichen/takt", "rissiger_schacht": "zeichen/nagen", "zaeher_berg": "zeichen/heilen", "steigende_preise": "ding/lohn"}
static func zeichen(n: String) -> String: return "zeichen/" + n if ZUSTAND.get(n, "") == "" else ZUSTAND[n]
## [Kennung, Zahl, Bild] fuer alles, was an einer Figur haengt. gegner = sie hat eine Kennung in Gegner.D
static func zustaende(w: Dictionary) -> Array:
	var o := []; for n: String in ZUSTAND: if int(w.get(n, 0)) != 0: o.append([n, str(int(w[n])), zeichen(n)])
	if not w.has("id"): return o
	var t: Array = Gegner.D[w.id].get("takt", []); if not t.is_empty(): o.append(["takt", str(int(t[0]) - int(w.takt)), "zeichen/takt"])
	if not (w.karten as Array).is_empty(): o.append(["karten", str(w.karten.size()), "zeichen/nimmt"])
	for n: String in Gegner.D[w.id].get("eigen", {}): if not (n == "kehrt_wieder" and w.wieder): o.append(["eigen_" + n, "", "zeichen/" + EIGEN[n][0]])
	return o
## Tafel [Titel, Text, Farbe, Bild] zu einem Eintrag aus zustaende()
static func tafel(q: Array, w: Dictionary, k: Kampf) -> Array:
	var f := Color("e6d9a8"); var n: String = q[0]
	if n == "dieb": return ["Diebesgut", "Trägt %s von deinem Lohn. Besiege ihn, bevor er flieht." % q[1], Stil.GOLD, q[2]]
	if n == "karten": return ["Hat %s von dir" % ("eine Karte" if q[1] == "1" else q[1] + " Karten"), "Du bekommst sie zurück, wenn er fällt.", Stil.GOLD, q[2]]
	if n == "takt": var t: Array = Gegner.D[w.id].takt; return ["Zählt mit", "Nach jeder %d. Karte, die du spielst, handelt er: %s. Noch %s." % [t[0], taten(t[1], w, k), q[1]], Color("ff9a86"), q[2]]
	if n.begins_with("eigen_"):
		var e := n.trim_prefix("eigen_"); var z: int = Gegner.D[w.id].eigen[e]; var g := z
		if e in ["dornen", "schuppen"]: g = roundi(z * k.f_schaden)
		elif e in ["kruste", "hoechstens"]: g = roundi(z * k.f_leben)
		return [EIGEN[e][1], EIGEN[e][2].format({"n": g, "r": maxi(g - int(w.get("heute", 0)), 0)}), Color("9fd4e6"), q[2]]
	return ["%s %s" % [Stil.STICHWORT[n][0], q[1]], Stil.STICHWORT[n][1], f, q[2]]
## Was beim Fallen geschieht, sonst eine leere Liste
static func tod(w: Dictionary, k: Kampf) -> Array:
	var t: Array = Gegner.D[w.id].get("tod", []); return [] if t.is_empty() else ["Wenn er fällt", taten(t, w, k) + ".", Color("ff9a86"), "zeichen/platzt"]
static func taten(l: Array, w: Dictionary, k: Kampf) -> String:
	var o := PackedStringArray()
	for t: Array in l:
		match t[0]:
			"hieb", "saugt", "platzt": var s := k.hieb(w, t[1]); o.append("%d Schaden" % s if t.size() < 3 else "%d-mal %d Schaden" % [t[2], s])
			"zehrung": o.append("%d Zehrung" % roundi(t[1] * k.f_schaden))
			"schutt": o.append("%d Schutt in die Ablage" % t[1])
			"ruf": o.append("ruft " + Gegner.D[t[1]].name)
			_: o.append(ABSICHT[t[0]][1])
	return " und ".join(o)
