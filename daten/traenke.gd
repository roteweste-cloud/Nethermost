class_name Traenke
## 56 Traenke. Man traegt sie am Guertel (anfangs 3 Plaetze) und trinkt sie im eigenen Zug, sooft man will, ohne Licht dafuer zu zahlen.
## ziel wie bei Karten. waechst = diese Werte nehmen mit der Sohle zu, damit ein Trank auch weit unten noch etwas ausrichtet.
## ader = nur fuer Decks mit dieser Ader. von_selbst = wirkt ohne Zutun. nur_relikt = kommt nie zufaellig. tun verweist wie bei Karten mit Namen auf w.
const PLAETZE := 3
const JE_SOHLE := 0.35
const D := {
	"feuerwasser": {"name": "Feuerwasser", "ziel": "alle", "w": {"s": 13}, "waechst": ["s"], "tun": [["schaden_alle", "s"]], "text": "{s} Schaden an alle Gegner."},
	"schlagpatrone": {"name": "Schlagpatrone", "ziel": "einer", "w": {"s": 24}, "waechst": ["s"], "tun": [["schade", "s"]], "text": "{s} Schaden."},
	"eisenbier": {"name": "Eisenbier", "ziel": "selbst", "w": {"d": 15}, "waechst": ["d"], "tun": [["deckung", "d"]], "text": "{d} Deckung."},
	"kraeuterbitter": {"name": "Kräuterbitter", "ziel": "selbst", "w": {"p": 20}, "tun": [["heile_p", "p"]], "text": "Heile {p} % deines höchsten Lebens."},
	"lampenoel": {"name": "Lampenöl", "ziel": "selbst", "w": {"n": 2}, "tun": [["licht", "n"]], "text": "{n} Licht."},
	"kaffee": {"name": "Starker Kaffee", "ziel": "selbst", "w": {"n": 3}, "tun": [["ziehen", "n"]], "text": "Ziehe {n} Karten."},
	"kraftbruehe": {"name": "Kraftbrühe", "ziel": "selbst", "w": {"n": 2}, "waechst": ["n"], "tun": [["wucht", "n"]], "text": "{n} Wucht für diesen Kampf."},
	"pressluft": {"name": "Pressluft", "ziel": "selbst", "w": {"n": 5}, "waechst": ["n"], "tun": [["wucht_zug", "n"]], "text": "{n} Wucht, aber nur in diesem Zug."},
	"zielwasser": {"name": "Zielwasser", "ziel": "selbst", "w": {"n": 1}, "tun": [["echo", "n"]], "text": "Dein nächster Angriff wirkt zweimal."},
	"nebel": {"name": "Flasche Nebel", "ziel": "alle", "w": {"n": 2}, "tun": [["g_blendung", "n"]], "text": "Blendet alle Gegner {n}-mal."},
	"quecksilber": {"name": "Quecksilber", "ziel": "alle", "w": {"n": 3}, "tun": [["g_muerbe", "n"]], "text": "Macht alle Gegner {n}-mal mürbe."},
	"stilles_wasser": {"name": "Stilles Wasser", "ziel": "selbst", "w": {"d": 8}, "waechst": ["d"], "tun": [["reinige"], ["deckung", "d"]], "text": "Nimmt alles Schlechte von dir. {d} Deckung."},
	"steinsalz": {"name": "Steinsalz", "ziel": "selbst", "w": {"n": 4}, "tun": [["max", "n"]], "text": "Dein höchstes Leben steigt für den ganzen Abstieg um {n}."},
	"flaschenpost": {"name": "Flaschenpost", "ziel": "selbst", "w": {"n": 2}, "tun": [["losglueck", "n"]], "text": "Nimm {n} zufällige Karten auf die Hand. Sie kosten in diesem Kampf nichts."},
	"schlafmohn": {"name": "Schlafmohn", "ziel": "einer", "w": {"n": 1}, "tun": [["g_starr", "n"]], "text": "Das Ziel setzt einen Zug aus."},
	"bernsteintropfen": {"name": "Bernsteintropfen", "ziel": "selbst", "w": {}, "tun": [["schaerfe_hand"]], "text": "Schärft alle Karten auf deiner Hand für diesen Kampf."},
	"goldrausch": {"name": "Goldrausch", "ziel": "selbst", "w": {"n": 45}, "waechst": ["n"], "tun": [["beute", "n"]], "text": "Nach dem Kampf {n} Lohn mehr."},
	"erinnerungstropfen": {"name": "Erinnerungstropfen", "ziel": "selbst", "w": {"n": 3}, "tun": [["erinnere", "n"]], "text": "Nimm {n} Karten von der Ablage zurück auf die Hand, die oberste zuerst."},
	"lebenswasser": {"name": "Lebenswasser", "ziel": "selbst", "von_selbst": true, "w": {}, "tun": [], "text": "Wirkt von selbst: Fällst du, stehst du mit einem Drittel deines Lebens wieder auf."},
	"streichholz": {"name": "Ein Streichholz", "nur_relikt": true, "ziel": "selbst", "w": {}, "tun": [["streichholz"]], "text": "Der Kampf ist vorbei. Nur ein Wächter pustet es aus."},
	# --- Risse ---
	"scheidewasser": {"name": "Scheidewasser", "ader": "risse", "ziel": "einer", "w": {"r": 9}, "waechst": ["r"], "tun": [["risse", "r"]], "text": "{r} Risse."},
	"rissige_flasche": {"name": "Rissige Flasche", "ader": "risse", "ziel": "alle", "w": {"r": 5}, "waechst": ["r"], "tun": [["risse_alle", "r"]], "text": "{r} Risse auf alle Gegner."},
	"koenigswasser": {"name": "Königswasser", "ader": "risse", "ziel": "einer", "w": {"j": 3}, "tun": [["koenigswasser", "j"]], "text": "Bruch: {j} Schaden je Riss. Die Risse bleiben."},
	# --- Stuetzen ---
	"baumharz": {"name": "Baumharz", "ader": "stuetzen", "ziel": "selbst", "w": {"n": 6}, "waechst": ["n"], "tun": [["harz", "n"]], "text": "Alle Stützen +{n}. Ohne Stütze entsteht eine, die doppelt so stark ist."},
	"fichtennadelsud": {"name": "Fichtennadelsud", "ader": "stuetzen", "ziel": "selbst", "w": {"n": 8, "m": 2}, "waechst": ["n"], "tun": [["stuetze", "n", "m"]], "text": "{m} Stützen mit {n}."},
	"leim": {"name": "Knochenleim", "ader": "stuetzen", "ziel": "selbst", "w": {"n": 3}, "waechst": ["n"], "tun": [["leim", "n"]], "text": "Alle Stützen +{n}. Sie splittern in diesem Kampf nicht mehr."},
	# --- Staub ---
	"kohlenwasser": {"name": "Kohlenwasser", "ader": "staub", "ziel": "selbst", "w": {"a": 3, "n": 1}, "tun": [["staub_hand", "a"], ["licht", "n"]], "text": "{a} Staub auf die Hand. {n} Licht."},
	"zuendpulver": {"name": "Zündpulver", "ader": "staub", "ziel": "alle", "w": {"f": 3}, "tun": [["schlagwetter", "f"]], "text": "Aller Staub auf der Hand verpufft: {f} × Staub × Staub Schaden an alle."},
	"blasebalg": {"name": "Blasebalg", "ader": "staub", "ziel": "selbst", "w": {}, "tun": [["blasebalg"]], "text": "Nimm allen Staub aus Ablage und Ziehstapel auf die Hand."},
	# --- Glut ---
	"gluehwein": {"name": "Glühwein", "ader": "glut", "ziel": "selbst", "w": {"g": 2}, "tun": [["fache_alle", "g"]], "text": "Alle Handkarten werden {g} Stufen heißer."},
	"loeschwasser": {"name": "Löschwasser", "ader": "glut", "ziel": "selbst", "w": {"n": 2, "j": 5}, "waechst": ["j"], "tun": [["abschrecken", "n", "j"]], "text": "Wähle {n} heiße Handkarten: Sie werden kalt. Je Stufe {j} Deckung."},
	"funkenwasser": {"name": "Funkenwasser", "ader": "glut", "ziel": "alle", "w": {"s": 5}, "waechst": ["s"], "tun": [["funkenwasser", "s"]], "text": "Je heiße Handkarte {s} Schaden an alle Gegner."},
	# --- Meiler ---
	"birkenpech": {"name": "Birkenpech", "ader": "meiler", "ziel": "selbst", "w": {"d": 8}, "waechst": ["d"], "tun": [["aufbrechen"], ["deckung", "d"]], "text": "Alles im Meiler ist jetzt fertig. {d} Deckung."},
	"terpentin": {"name": "Terpentin", "ader": "meiler", "ziel": "selbst", "w": {"n": 3}, "tun": [["nachtwache", "n"]], "text": "Die {n} obersten Karten deines Ziehstapels kommen in den Meiler."},
	"holzessig": {"name": "Holzessig", "ader": "meiler", "ziel": "einer", "w": {"s": 14, "j": 7}, "waechst": ["s", "j"], "tun": [["meilerstoss", "s", "j"]], "text": "{s} Schaden, +{j} je Karte im Meiler."},
	# --- Rauch ---
	"raeucherschnaps": {"name": "Räucherschnaps", "ader": "rauch", "ziel": "selbst", "w": {"q": 8}, "waechst": ["q"], "tun": [["rauch", "q"]], "text": "{q} Rauch."},
	"hustensaft": {"name": "Hustensaft", "ader": "rauch", "ziel": "alle", "w": {"s": 8, "j": 3}, "waechst": ["s", "j"], "tun": [["schaden_alle", "s"], ["husten", "j"]], "text": "{s} Schaden an alle. Aller Rauch ist weg: je Rauch noch {j}."},
	"aschenlauge": {"name": "Aschenlauge", "ader": "rauch", "ziel": "selbst", "w": {"n": 2}, "tun": [["aus_der_asche", "n"]], "text": "Hole bis zu {n} verbrannte Karten auf die Hand. Sie sind weißglühend."},
	# --- Mass ---
	"blaue_tinte": {"name": "Blaue Tinte", "ader": "mass", "ziel": "selbst", "w": {"m": 8}, "tun": [["soll", "m"]], "text": "Soll +{m}."},
	"ruhige_hand": {"name": "Zitterfrei", "ader": "mass", "ziel": "selbst", "w": {"n": 2}, "tun": [["sicher", "n"]], "text": "Deine nächsten {n} Karten sind auf jeden Fall Punktlandungen."},
	"eichwasser": {"name": "Eichwasser", "ader": "mass", "ziel": "alle", "w": {"s": 8, "j": 3}, "waechst": ["s", "j"], "tun": [["je_landung", "s", "j"]], "text": "{s} Schaden an alle, +{j} je Punktlandung in diesem Kampf."},
	# --- Peilung ---
	"augentropfen": {"name": "Augentropfen", "ader": "peilung", "ziel": "selbst", "w": {"n": 2, "p": 7}, "tun": [["ziehen", "n"], ["peilung", "p"]], "text": "Ziehe {n} Karten. Peilung {p}."},
	"klarer": {"name": "Ein Klarer", "ader": "peilung", "ziel": "selbst", "w": {"p": 5, "n": 2}, "tun": [["peilung", "p"], ["vormerken", "n"]], "text": "Peilung {p}. Wähle dann {n} offene Karten und nimm sie auf die Hand."},
	"spiritus": {"name": "Spiritus", "ader": "peilung", "ziel": "alle", "w": {"s": 7, "j": 3}, "waechst": ["s", "j"], "tun": [["offen_schaden", "s", "j"]], "text": "{s} Schaden an alle, +{j} je offene Karte."},
	# --- Festpunkte ---
	"signalfarbe": {"name": "Signalfarbe", "ader": "festpunkt", "ziel": "einer", "w": {"f": 4}, "tun": [["fest", "f"]], "text": "{f} Festpunkte."},
	"kettenfett": {"name": "Kettenfett", "ader": "festpunkt", "ziel": "alle", "w": {"f": 2}, "tun": [["fest_alle", "f"]], "text": "Jeder Gegner bekommt {f} Festpunkte."},
	"lotoel": {"name": "Lotöl", "ader": "festpunkt", "ziel": "alle", "w": {"j": 5}, "waechst": ["j"], "tun": [["dreiecksnetz", "j"]], "text": "Jeder Gegner bekommt {j} Schaden je Festpunkt, den er hat."},
	# --- Schwarm ---
	"vogelbeerschnaps": {"name": "Vogelbeerschnaps", "ader": "schwarm", "ziel": "selbst", "w": {"n": 2, "k": 2}, "waechst": ["k"], "tun": [["vogel", "n", "k"]], "text": "{n} neue Vögel mit Kraft {k}."},
	"eierlikoer": {"name": "Eierlikör", "ader": "schwarm", "ziel": "selbst", "w": {"n": 2}, "waechst": ["n"], "tun": [["futter_alle", "n"]], "text": "Alle Vögel: +{n} Kraft."},
	"anisette": {"name": "Anisette", "ader": "schwarm", "ziel": "alle", "w": {"n": 2, "s": 4}, "waechst": ["s"], "tun": [["schaden_alle", "s"], ["picke_alle", "n"]], "text": "{s} Schaden an alle. Jeder Vogel auf einem Gegner pickt sofort {n}-mal."},
	# --- Lockruf ---
	"pfefferminz": {"name": "Pfefferminzgeist", "ader": "lockruf", "ziel": "selbst", "w": {"f": 4, "n": 1}, "tun": [["lockruf", "f"], ["ziehen", "n"]], "text": "Lockruf {f}. Ziehe {n} Karte."},
	"federwasser": {"name": "Federwasser", "ader": "lockruf", "ziel": "einer", "w": {"s": 12, "j": 2}, "waechst": ["s", "j"], "tun": [["kunstflug", "s", "j"]], "text": "{s} Schaden, +{j} je Umsetzen in diesem Kampf."},
	"luftikus": {"name": "Luftikus", "ader": "lockruf", "ziel": "einer", "w": {"n": 2}, "tun": [["schwarmflug", "n"]], "text": "Alle Vögel fliegen auf das Ziel, nur die im Käfig nicht. Wer dafür umzieht, pickt sofort {n}-mal."},
	# --- Kaefig ---
	"lebertran": {"name": "Lebertran", "ader": "kaefig", "ziel": "selbst", "w": {"n": 3}, "waechst": ["n"], "tun": [["reife", "n"]], "text": "Vögel im Käfig: +{n} Kraft."},
	"tueroeffner": {"name": "Türöffner", "ader": "kaefig", "ziel": "einer", "w": {"n": 3}, "tun": [["tuer_auf", "n"]], "text": "Käfig auf: Alle fliegen auf das Ziel, und jeder pickt sofort {n}-mal."},
	"schlummertrunk": {"name": "Schlummertrunk", "ader": "kaefig", "ziel": "selbst", "w": {"d": 10}, "waechst": ["d"], "tun": [["nach_hause"], ["deckung", "d"]], "text": "Alle Vögel fliegen in den Käfig, soweit Platz ist. {d} Deckung."},
}
static var _w := {}
## Werte auf dieser Sohle. mehr = Zuschlag in Prozent aus Relikten
static func werte(id: String, sohle := 1, mehr := 0) -> Dictionary:
	var kn := "%s|%d|%d" % [id, sohle, mehr]
	if not _w.has(kn):
		var w: Dictionary = D[id].w.duplicate()
		for n: String in w: w[n] = roundi(w[n] * (1.0 + (JE_SOHLE * (sohle - 1) if n in D[id].get("waechst", []) else 0.0)) * (1.0 + mehr / 100.0))
		_w[kn] = w
	return _w[kn]
static func text(id: String, sohle := 1, mehr := 0) -> String: return Sprache.fuelle(D[id].text, werte(id, sohle, mehr))
