class_name Helden
## Wer hinabsteigt und womit. Ein Aspekt ist ein Startdeck derselben Figur: deck (ein + am Ende = geschaerft), leben, relikte.
## D: voll = ganzer Name, adern = die drei eigenen, aspekte = der erste ist der, mit dem man sie kennenlernt, anspruch = 1 bis 3 Punkte,
## kraft = Eigenkraft (arm oder feuer, siehe kampf.gd), start = der Aspekt, den jede Faehrte zuerst oeffnet.
## Eine weitere Figur braucht: einen Eintrag hier, ihre Karten (daten/<name>.gd, eingehaengt in blatt.gd), ihre Regeln und ihre Bilder.
const D := {
	"marthe": {"name": "Marthe", "voll": "Marthe Kolk", "beruf": "Hauerin", "anspruch": 1, "kraft": "arm", "adern": ["risse", "stuetzen", "staub"], "aspekte": ["hauerin", "sprengmeisterin", "zimmerfrau", "wettergaengerin"]},
}
const ASPEKTE := {
	"hauerin": {"name": "Hauerin", "held": "marthe", "ader": "", "leben": Marthe.LEBEN, "deck": Marthe.START, "relikte": [], "text": "Von allem ein wenig. Marthe, wie sie immer hinabsteigt."},
	"sprengmeisterin": {"name": "Sprengmeisterin", "held": "marthe", "ader": "risse", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "anreissen+", "haarriss", "teilbruch"], "relikte": ["meissel"], "text": "Risse vom ersten Schlag an."},
	"zimmerfrau": {"name": "Zimmerfrau", "held": "marthe", "ader": "stuetzen", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "durchatmen", "strebe", "strebe", "schulterstoss", "verzug"], "relikte": ["fichte"], "text": "Steht hinter eigenem Holz und schiebt."},
	"wettergaengerin": {"name": "Wettergängerin", "held": "marthe", "ader": "staub", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "schraemen", "aufwirbeln", "kleine_flamme"], "relikte": ["halstuch"], "text": "Wirbelt Staub auf und hält die Flamme bereit."},
}
static func von(aspekt: String) -> String: return ASPEKTE[aspekt].held if ASPEKTE.has(aspekt) else "marthe"
## Passt etwas mit dieser Ader zu der Figur? "" gehoert allen
static func passt(held: String, ader: String) -> bool: return ader == "" or ader in D[held].adern
## Wem eine Ader gehoert
static func ader_von(ader: String) -> String:
	for h: String in D: if ader in D[h].adern: return h
	return ""
