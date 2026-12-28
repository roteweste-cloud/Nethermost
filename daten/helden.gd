class_name Helden
## Wer hinabsteigt und womit. Ein Aspekt ist ein Startdeck derselben Figur: deck (ein + am Ende = geschaerft), leben, relikte.
## D: voll = ganzer Name, adern = die drei eigenen, aspekte = der erste ist der, mit dem man sie kennenlernt, anspruch = 1 bis 3 Punkte,
## kopf = [x, y, Breite] des Gesichts im Standbild, als Anteil an Breite und Hoehe, schrift = Farbe des Namens im Gespraech,
## kraft = Eigenkraft (arm oder feuer, siehe kampf.gd), start = der Aspekt, den jede Faehrte zuerst oeffnet.
## Eine weitere Figur braucht: einen Eintrag hier, ihre Karten (daten/<name>.gd, eingehaengt in blatt.gd), ihre Regeln und ihre Bilder.
const D := {
	"marthe": {"name": "Marthe", "voll": "Marthe Kolk", "beruf": "Hauerin", "kopf": [0.28, 0.0, 0.40], "schrift": "ff9a78", "wer": "sie", "anspruch": 1, "kraft": "arm", "adern": ["risse", "stuetzen", "staub"], "aspekte": ["hauerin", "sprengmeisterin", "zimmerfrau", "wettergaengerin"]},
	"jost": {"name": "Jost", "voll": "Jost Aschenbrenner", "beruf": "Köhler", "kopf": [0.408, 0.34, 0.224], "schrift": "ffc070", "wer": "er", "anspruch": 1, "kraft": "feuer", "adern": ["glut", "meiler", "rauch"], "aspekte": ["koehler", "glutwaechter", "meilerbauer", "rauchfaenger"]},
	"hedwig": {"name": "Hedwig", "voll": "Hedwig Lot", "beruf": "Markscheiderin", "kopf": [0.494, 0.114, 0.288], "schrift": "9fc4ff", "wer": "sie", "anspruch": 2, "kraft": "irrtum", "adern": ["mass", "peilung", "festpunkt"], "aspekte": ["markscheiderin", "rechnerin", "weitseherin", "absteckerin"]},
}
const ASPEKTE := {
	"hauerin": {"name": "Hauerin", "held": "marthe", "ader": "", "leben": Marthe.LEBEN, "deck": Marthe.START, "relikte": [], "text": "Von allem ein wenig. Marthe, wie sie immer hinabsteigt."},
	"sprengmeisterin": {"name": "Sprengmeisterin", "held": "marthe", "ader": "risse", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "anreissen+", "haarriss", "teilbruch"], "relikte": ["meissel"], "text": "Risse vom ersten Schlag an."},
	"zimmerfrau": {"name": "Zimmerfrau", "held": "marthe", "ader": "stuetzen", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "durchatmen", "strebe", "strebe", "schulterstoss", "verzug"], "relikte": ["fichte"], "text": "Steht hinter eigenem Holz und schiebt."},
	"wettergaengerin": {"name": "Wettergängerin", "held": "marthe", "ader": "staub", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "schraemen", "aufwirbeln", "kleine_flamme"], "relikte": ["halstuch"], "text": "Wirbelt Staub auf und hält die Flamme bereit."},
	"koehler": {"name": "Köhler", "held": "jost", "ader": "", "leben": Jost.LEBEN, "deck": Jost.START, "relikte": [], "text": "Von allem ein wenig. Jost, wie er immer am Feuer sitzt."},
	"glutwaechter": {"name": "Glutwächter", "held": "jost", "ader": "glut", "leben": 62, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "mantel_zu", "abwarten", "schuerhaken+", "anfachen", "schmieden"], "relikte": ["topflappen"], "text": "Hält alles heiß und schlägt erst dann zu."},
	"meilerbauer": {"name": "Meilerbauer", "held": "jost", "ader": "meiler", "leben": 62, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "abwarten", "einschichten", "holzstoss", "kienholz", "stammholz"], "relikte": ["spaten"], "text": "Schichtet heute, was er übermorgen braucht."},
	"rauchfaenger": {"name": "Rauchfänger", "held": "jost", "ader": "rauch", "leben": 62, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "mantel_zu", "abwarten", "nasses_laub", "verheizen", "husten"], "relikte": ["raeucheraal"], "text": "Steht im eigenen Qualm und hustet zurück."},
	"markscheiderin": {"name": "Markscheiderin", "held": "hedwig", "ader": "", "leben": Hedwig.LEBEN, "deck": Hedwig.START, "relikte": [], "text": "Von allem ein wenig. Hedwig, wie sie immer nachmisst."},
	"rechnerin": {"name": "Rechnerin", "held": "hedwig", "ader": "mass", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "krumme_sieben", "passstueck", "eins_dazu"], "relikte": ["rechenschieber"], "text": "Bei ihr geht jeder Zug auf. Fast jeder."},
	"weitseherin": {"name": "Weitseherin", "held": "hedwig", "ader": "peilung", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "kimme_korn", "augenmass", "vorausberechnet"], "relikte": ["senkblei"], "text": "Weiß heute schon, was sie morgen zieht."},
	"absteckerin": {"name": "Absteckerin", "held": "hedwig", "ader": "festpunkt", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "pflock", "zwei_naegel", "schnurschlag"], "relikte": ["hammerstiel"], "text": "Wer markiert ist, wird mitgetroffen."},
}
static func von(aspekt: String) -> String: return ASPEKTE[aspekt].held if ASPEKTE.has(aspekt) else "marthe"
## Passt etwas mit dieser Ader zu der Figur? "" gehoert allen
static func passt(held: String, ader: String) -> bool: return ader == "" or ader in D[held].adern
## Wem eine Ader gehoert
static func ader_von(ader: String) -> String:
	for h: String in D: if ader in D[h].adern: return h
	return ""
