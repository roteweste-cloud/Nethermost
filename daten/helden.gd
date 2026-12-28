class_name Helden
## Wer hinabsteigt und womit. Ein Aspekt ist ein Startdeck derselben Figur: deck (ein + am Ende = geschaerft), leben, relikte.
## Weitere Figuren bekommen hier einen eigenen Eintrag mit eigenen Aspekten.
const D := {
	"marthe": {"name": "Marthe", "aspekte": ["hauerin", "sprengmeisterin", "zimmerfrau", "wettergaengerin"]},
}
const ASPEKTE := {
	"hauerin": {"name": "Hauerin", "ader": "", "leben": Marthe.LEBEN, "deck": Marthe.START, "relikte": [], "text": "Von allem ein wenig. Marthe, wie sie immer hinabsteigt."},
	"sprengmeisterin": {"name": "Sprengmeisterin", "ader": "risse", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "anreissen+", "haarriss", "teilbruch"], "relikte": ["meissel"], "text": "Risse vom ersten Schlag an."},
	"zimmerfrau": {"name": "Zimmerfrau", "ader": "stuetzen", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "durchatmen", "strebe", "strebe", "schulterstoss", "verzug"], "relikte": ["fichte"], "text": "Steht hinter eigenem Holz und schiebt."},
	"wettergaengerin": {"name": "Wettergängerin", "ader": "staub", "leben": 66, "deck": ["hauen", "hauen", "hauen", "ducken", "ducken", "ducken", "durchatmen", "schraemen", "aufwirbeln", "kleine_flamme"], "relikte": ["halstuch"], "text": "Wirbelt Staub auf und hält die Flamme bereit."},
}
