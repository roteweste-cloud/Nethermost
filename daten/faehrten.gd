class_name Faehrten
## Kleine Ziele, die nach und nach die Welt oeffnen. was = Zaehler aus Fortschritt.gesamt, n = so viel davon.
## gibt: karten, relikte, funde, schluss (Kennungen), plaetze (Zahl der aktiven Praegungen) oder erz.
const ANFANG := {
	"karten": ["anreissen", "haarriss", "durchbruch", "kurze_schlaege", "abklopfen", "keil", "nachsetzen", "absplittern", "klueftung", "bergschlag", "strebe", "nachkeilen", "rauben", "schulterstoss", "verzug", "tuerstock", "gewoelbe", "einsturz", "grundpfeiler", "gebirgsdruck", "setzriss", "lampe", "schichtwechsel", "henkelmann"],
	"relikte": ["meissel", "lupe", "fichte", "eisenschuh", "korb", "zweitlampe", "sohlen", "lohnbeutel", "pfeife", "hering", "taschenuhr", "schleifstein"],
	"funde": Funde.START, "schluss": ["risse", "stuetzen"],
}
const D := {
	"erste_fahrt": {"name": "Erste Fahrt", "text": "Beende einen Abstieg, egal wie.", "was": "runs", "n": 1, "gibt": {"karten": ["schraemen", "wetterzug", "schlagwetter", "aufwirbeln", "grober_hieb", "staubtuch", "funkenschlag", "kettenzuendung"], "schluss": ["staub"]}},
	"zehn_kaempfe": {"name": "Eingearbeitet", "text": "Bestreite 10 Kämpfe.", "was": "kaempfe", "n": 10, "gibt": {"relikte": ["filzhut"]}},
	"erster_waechter": {"name": "Der erste Wächter", "text": "Besiege einen Wächter.", "was": "sieg_waechter", "n": 1, "gibt": {"relikte": ["knochenwuerfel"]}},
	"tageslicht": {"name": "Tageslicht", "text": "Fahre einmal lebend auf.", "was": "aufgefahren", "n": 1, "gibt": {"funde": ["markentafel"]}},
	"zweite_sohle": {"name": "Zweite Sohle", "text": "Erreiche Sohle 2.", "was": "sohle_hoch", "n": 2, "gibt": {"karten": ["sollbruch", "zimmerung"]}},
	"dritte_sohle": {"name": "Dritte Sohle", "text": "Erreiche Sohle 3.", "was": "sohle_hoch", "n": 3, "gibt": {"karten": ["widerlager"]}},
	"vierte_sohle": {"name": "Wo die Karte aufhört", "text": "Erreiche Sohle 4.", "was": "sohle_hoch", "n": 4, "gibt": {"plaetze": 1}},
	"sechste_sohle": {"name": "Unter dem Unteren", "text": "Erreiche Sohle 6.", "was": "sohle_hoch", "n": 6, "gibt": {"karten": ["zweiter_atem"]}},
	"tiefe_risse": {"name": "Tiefe Risse", "text": "Sammle 20 Risse auf einem Gegner.", "was": "risse_hoch", "n": 20, "gibt": {"relikte": ["stimmgabel"]}},
	"dreissig_brueche": {"name": "Bruchmeisterin", "text": "Löse 30 Brüche aus.", "was": "brueche", "n": 30, "gibt": {"relikte": ["bernstein"]}},
	"vier_stuetzen": {"name": "Volle Zimmerung", "text": "Stelle 4 Stützen gleichzeitig auf.", "was": "stuetzen_hoch", "n": 4, "gibt": {"relikte": ["zollstock"]}},
	"vierzig_stuetzen": {"name": "Holzfällerin", "text": "Stelle insgesamt 40 Stützen auf.", "was": "stuetzen", "n": 40, "gibt": {"relikte": ["diele"]}},
	"vier_staub": {"name": "Zündfähig", "text": "Lass 4 Staub auf einmal verpuffen.", "was": "staub_hoch", "n": 4, "gibt": {"relikte": ["feuerstein"]}},
	"staublunge": {"name": "Schwarze Hände", "text": "Lass insgesamt 40 Staub verpuffen.", "was": "verpufft", "n": 40, "gibt": {"relikte": ["halstuch", "kanarienfeder"]}},
	"drei_schichten": {"name": "Drei Schichten", "text": "Habe 3 verschiedene Schichten in einem Kampf.", "was": "schichten_hoch", "n": 3, "gibt": {"karten": ["verdaemmen", "kohlenstoss"]}},
	"harter_schlag": {"name": "Ein einziger Schlag", "text": "Mach einem Gegner 50 Schaden auf einmal.", "was": "schlag_hoch", "n": 50, "gibt": {"karten": ["sprengloch", "bohrmehl"]}},
	"flinke_haende": {"name": "Flinke Hände", "text": "Spiele 9 Karten in einem Zug.", "was": "karten_hoch", "n": 9, "gibt": {"relikte": ["oelkanne"]}},
	"unversehrt": {"name": "Ohne Kratzer", "text": "Gewinne 6 Kämpfe, ohne Leben zu verlieren.", "was": "unversehrt", "n": 6, "gibt": {"relikte": ["handschuh"]}},
	"drei_brocken": {"name": "Brocken räumen", "text": "Besiege 3 Brocken.", "was": "sieg_brocken", "n": 3, "gibt": {"relikte": ["schaufel"]}},
	"ausgemistet": {"name": "Leichtes Gepäck", "text": "Entferne 3 Karten aus deinen Decks.", "was": "entfernt", "n": 3, "gibt": {"karten": ["auskehren", "russlunge"]}},
	"fuenf_funde": {"name": "Neugier", "text": "Erlebe 5 Funde.", "was": "funde", "n": 5, "gibt": {"funde": ["briefkasten"]}},
	"zwoelf_funde": {"name": "Wer sucht", "text": "Erlebe 12 Funde.", "was": "funde", "n": 12, "gibt": {"funde": ["kind", "tausch"]}},
	"im_dunkeln": {"name": "Im Dunkeln", "text": "Betritt 8 unbeleuchtete Strecken.", "was": "dunkel", "n": 8, "gibt": {"funde": ["draisine", "schlafender"]}},
	"sammlerin": {"name": "Schwere Taschen", "text": "Trage 8 Relikte in einem Abstieg.", "was": "relikte_hoch", "n": 8, "gibt": {"erz": 100}},
	"wurzelwerk": {"name": "Wurzelwerk", "text": "Lege 10 Adern im Geäder frei.", "was": "geaeder", "n": 10, "gibt": {"plaetze": 1}},
	"hundert": {"name": "Hundertmal hinab", "text": "Bestreite 250 Kämpfe.", "was": "kaempfe", "n": 250, "gibt": {"erz": 300}},
}
