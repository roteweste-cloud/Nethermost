class_name Helden
## Wer hinabsteigt und womit. Ein Aspekt ist ein Startdeck derselben Figur: deck (ein + am Ende = geschaerft), leben, relikte.
## D: voll = ganzer Name, adern = die drei eigenen, aspekte = der erste ist der, mit dem man sie kennenlernt, anspruch = 1 bis 3 Punkte,
## kopf = [x, y, Breite] des Gesichts im Standbild, als Anteil an Breite und Hoehe, schrift = Farbe des Namens im Gespraech,
## kraft = Eigenkraft (arm, feuer, irrtum oder kaefig, siehe kampf.gd), start = der Aspekt, den jede Faehrte zuerst oeffnet.
## Eine weitere Figur braucht: einen Eintrag hier, ihre Karten (daten/<name>.gd, eingehaengt in blatt.gd), ihre Regeln und ihre Bilder.
const D := {
	"marthe": {"name": "Marthe", "voll": "Marthe Kolk", "beruf": "Hauerin", "kopf": [0.28, 0.0, 0.40], "schrift": "ff9a78", "wer": "sie", "anspruch": 1, "kraft": "arm", "adern": ["risse", "stuetzen", "staub"], "aspekte": ["hauerin", "sprengmeisterin", "zimmerfrau", "wettergaengerin"]},
	"jost": {"name": "Jost", "voll": "Jost Aschenbrenner", "beruf": "Köhler", "kopf": [0.408, 0.34, 0.224], "schrift": "ffc070", "wer": "er", "anspruch": 1, "kraft": "feuer", "adern": ["glut", "meiler", "rauch"], "aspekte": ["koehler", "glutwaechter", "meilerbauer", "rauchfaenger"]},
	"hedwig": {"name": "Hedwig", "voll": "Hedwig Lot", "beruf": "Markscheiderin", "kopf": [0.494, 0.114, 0.288], "schrift": "9fc4ff", "wer": "sie", "anspruch": 2, "kraft": "irrtum", "adern": ["mass", "peilung", "festpunkt"], "aspekte": ["markscheiderin", "rechnerin", "weitseherin", "absteckerin"]},
	"pirmin": {"name": "Pirmin", "voll": "Pirmin Zeisig", "beruf": "Vogelwart", "kopf": [0.43, 0.215, 0.33], "schrift": "f6e07a", "wer": "er", "anspruch": 3, "kraft": "kaefig", "adern": ["schwarm", "lockruf", "kaefig"], "aspekte": ["vogelwart", "brueter", "lockpfeifer", "kaefigbauer"]},
}
## Wie sich eine Figur vorstellt: satz = Spielgefuehl, kraft = ihre Eigenkraft, zeig = je eine Beispielkarte zu ihren drei adern, in derselben Reihenfolge
const VORSTELLUNG := {
	"marthe": {"satz": "Schlägt Risse in alles, was sich ihr in den Weg stellt, und lässt sie auf einmal brechen.", "kraft": ["Der Felsarm", "Einmal je Kampf fängt sie einen Hieb ab, egal wie schwer. Danach sitzt ein Stein mehr im Arm: härtere Angriffe, schwächere Heilung."], "zeig": ["haarriss", "strebe", "schlagwetter"]},
	"jost": {"satz": "Lässt Karten auf der Hand liegen, bis sie glühen. Wer warten kann, schlägt bei ihm am härtesten zu.", "kraft": ["Ins Feuer", "Einmal je Kampf wirft er eine Karte ins Feuer. Sie wirkt sofort, umsonst und zweimal. Danach ist sie für den ganzen Abstieg weg."], "zeig": ["anfachen", "holzstoss", "nasses_laub"]},
	"hedwig": {"satz": "Rechnet statt zu raten. Geht die Summe ihrer Karten genau auf, wirkt die letzte zweimal.", "kraft": ["Der Berg irrt sich", "Einmal je Kampf wird das Soll genau das, was schon daliegt. Also sofort eine Punktlandung."], "zeig": ["passstueck", "kimme_korn", "pflock"]},
	"pirmin": {"satz": "Kommt nie allein. Seine Vögel picken Gegner, bewachen ihn oder machen Karten stärker, je nachdem, wo sie sitzen.", "kraft": ["Käfig zu", "Einmal je Kampf sperrt er einen fast besiegten Gegner ein. Der schlägt fortan für ihn zu und frisst ihm die Haare vom Kopf."], "zeig": ["neuzugang", "abflug", "hinter_gittern"]},
}
## Die zwoelf Faehigkeiten in je einem Satz, fuer Leute, die das Spiel noch nie gesehen haben
const ADERSATZ := {
	"risse": "Sammeln sich auf dem Gegner. Ein Bruch löst alle auf einmal aus: je mehr, desto härter.",
	"stuetzen": "Balken, die vor dir stehen und Schaden abfangen. Bleiben mehrere Züge, werden aber morsch.",
	"staub": "Verstopft die Hand, bis du ihn verpuffen lässt. Dann macht er deine Karten stark.",
	"glut": "Was du nicht spielst, wird auf der Hand jeden Zug heißer und stärker. Nur nicht zu lange warten.",
	"meiler": "Leg eine Karte hinein. Zwei Züge später kommt sie umsonst und so heiß wie möglich zurück.",
	"rauch": "Entsteht, wenn Karten verbrennen, und macht jeden Hieb der Gegner schwächer.",
	"mass": "Jede Karte hat eine Zahl. Trifft die Summe genau das Soll, wirkt die letzte Karte zweimal.",
	"peilung": "Schau dir die nächsten Karten an und leg sie so, wie du sie brauchst.",
	"festpunkt": "Markiert Gegner. Triffst du einen Markierten, bekommen alle Markierten etwas ab.",
	"schwarm": "Vögel picken Gegner, beschützen Pirmin oder machen Karten stärker. Es kommt darauf an, wo sie sitzen.",
	"lockruf": "Gibt dir Flüge. Mit jedem Flug setzt du einen Vogel woandershin.",
	"kaefig": "Darin werden Vögel jeden Zug stärker. Auch besiegte Gegner passen hinein und kämpfen dann für dich.",
}
const ASPEKTE := {
	"hauerin": {"name": "Hauerin", "held": "marthe", "ader": "", "leben": Marthe.LEBEN, "deck": Marthe.START, "relikte": [], "text": "Von allem ein wenig. Marthe, wie sie immer hinabsteigt."},
	"sprengmeisterin": {"name": "Sprengmeisterin", "held": "marthe", "ader": "risse", "leben": 70, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "anreissen+", "haarriss", "teilbruch"], "relikte": ["meissel"], "text": "Risse vom ersten Schlag an."},
	"zimmerfrau": {"name": "Zimmerfrau", "held": "marthe", "ader": "stuetzen", "leben": 70, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "durchatmen", "strebe", "strebe", "schulterstoss", "verzug"], "relikte": ["fichte"], "text": "Steht hinter eigenem Holz und schiebt."},
	"wettergaengerin": {"name": "Wettergängerin", "held": "marthe", "ader": "staub", "leben": 70, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "schraemen", "aufwirbeln", "kleine_flamme"], "relikte": ["halstuch"], "text": "Wirbelt Staub auf und hält die Flamme bereit."},
	"koehler": {"name": "Köhler", "held": "jost", "ader": "", "leben": Jost.LEBEN, "deck": Jost.START, "relikte": [], "text": "Von allem ein wenig. Jost, wie er immer am Feuer sitzt."},
	"glutwaechter": {"name": "Glutwächter", "held": "jost", "ader": "glut", "leben": 68, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "mantel_zu", "abwarten", "schuerhaken+", "anfachen", "schmieden"], "relikte": ["topflappen"], "text": "Hält alles heiß und schlägt erst dann zu."},
	"meilerbauer": {"name": "Meilerbauer", "held": "jost", "ader": "meiler", "leben": 68, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "abwarten", "einschichten", "holzstoss", "kienholz", "stammholz"], "relikte": ["spaten"], "text": "Schichtet heute, was er übermorgen braucht."},
	"rauchfaenger": {"name": "Rauchfänger", "held": "jost", "ader": "rauch", "leben": 68, "deck": ["stochern", "stochern", "stochern", "mantel_zu", "mantel_zu", "mantel_zu", "abwarten", "nasses_laub", "verheizen", "husten"], "relikte": ["raeucheraal"], "text": "Steht im eigenen Qualm und hustet zurück."},
	"markscheiderin": {"name": "Markscheiderin", "held": "hedwig", "ader": "", "leben": Hedwig.LEBEN, "deck": Hedwig.START, "relikte": [], "text": "Von allem ein wenig. Hedwig, wie sie immer nachmisst."},
	"rechnerin": {"name": "Rechnerin", "held": "hedwig", "ader": "mass", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "krumme_sieben", "passstueck", "eins_dazu"], "relikte": ["rechenschieber"], "text": "Bei ihr geht jeder Zug auf. Fast jeder."},
	"weitseherin": {"name": "Weitseherin", "held": "hedwig", "ader": "peilung", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "kimme_korn", "augenmass", "vorausberechnet"], "relikte": ["senkblei"], "text": "Weiß heute schon, was sie morgen zieht."},
	"absteckerin": {"name": "Absteckerin", "held": "hedwig", "ader": "festpunkt", "leben": 56, "deck": ["lotschlag", "lotschlag", "lotschlag", "abstand", "abstand", "abstand", "nachrechnen", "pflock", "zwei_naegel", "schnurschlag"], "relikte": ["hammerstiel"], "text": "Wer markiert ist, wird mitgetroffen."},
	"vogelwart": {"name": "Vogelwart", "held": "pirmin", "ader": "", "leben": Pirmin.LEBEN, "deck": Pirmin.START, "relikte": [], "text": "Von allem ein wenig. Pirmin, wie er immer hinabsteigt: nie allein."},
	"brueter": {"name": "Brüter", "held": "pirmin", "ader": "schwarm", "leben": 52, "deck": ["stockhieb", "stockhieb", "stockhieb", "kragen_hoch", "kragen_hoch", "kragen_hoch", "pfiff", "neuzugang", "hackordnung", "federkleid"], "relikte": ["nistkasten"], "text": "Bei ihm bleibt es nie bei dreien."},
	"lockpfeifer": {"name": "Lockpfeifer", "held": "pirmin", "ader": "lockruf", "leben": 52, "deck": ["stockhieb", "stockhieb", "stockhieb", "kragen_hoch", "kragen_hoch", "kragen_hoch", "pfiff+", "abflug", "landeplatz", "hin_und_her"], "relikte": ["blechpfeife"], "text": "Bei ihm sitzt keiner lange still."},
	"kaefigbauer": {"name": "Käfigbauer", "held": "pirmin", "ader": "kaefig", "leben": 52, "deck": ["stockhieb", "stockhieb", "stockhieb", "kragen_hoch", "kragen_hoch", "kragen_hoch", "pfiff", "napf_fuellen", "hinter_gittern", "tuer_auf"], "relikte": ["samtdecke"], "text": "Hält die Tür zu, bis es sich lohnt."},
}
static func von(aspekt: String) -> String: return ASPEKTE[aspekt].held if ASPEKTE.has(aspekt) else "marthe"
## Passt etwas mit dieser Ader zu der Figur? "" gehoert allen
static func passt(held: String, ader: String) -> bool: return ader == "" or ader in D[held].adern
## Wem eine Ader gehoert
static func ader_von(ader: String) -> String:
	for h: String in D: if ader in D[h].adern: return h
	return ""
