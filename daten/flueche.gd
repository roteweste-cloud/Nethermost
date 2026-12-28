class_name Flueche
## 6 Flueche. Sie kommen aus gierigen Entscheidungen ins Deck und bleiben, bis man sie entfernt.
## zugende = was sie tun, wenn sie am Zugende auf der Hand liegen. beim_ziehen = was sie tun, sobald man sie zieht. Rang "f" kommt nie als Beute vor.
const D := {
	"grubenzweifel": {"name": "Grubenzweifel", "art": "fluch", "kosten": -1, "ader": [], "rang": "f", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "zugende": [["zustand", "muerbe", 1]], "text": "Nicht spielbar. Am Zugende auf der Hand: Du bist 1-mal mürbe."},
	"schachtschuld": {"name": "Schachtschuld", "art": "fluch", "kosten": -1, "ader": [], "rang": "f", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "zugende": [["schuld", 2]], "text": "Nicht spielbar. Am Zugende auf der Hand: Verliere 2 Leben."},
	"taubes_gestein": {"name": "Taubes Gestein", "art": "fluch", "kosten": -1, "ader": [], "rang": "f", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "text": "Nicht spielbar. Liegt nur im Weg."},
	"klamme_angst": {"name": "Klamme Angst", "art": "fluch", "kosten": -1, "ader": [], "rang": "f", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "zugende": [["zustand", "klamm", 1]], "text": "Nicht spielbar. Am Zugende auf der Hand: Ziehe im nächsten Zug 1 Karte weniger."},
	"gieriger_griff": {"name": "Gieriger Griff", "art": "fluch", "kosten": -1, "ader": [], "rang": "f", "ziel": "keins", "w": {}, "plus": {}, "tun": [], "beim_ziehen": [["beute", -10]], "text": "Nicht spielbar. Beim Ziehen: Verliere 10 Lohn."},
	"rostiger_nagel": {"name": "Rostiger Nagel", "art": "fluch", "kosten": 1, "ader": [], "rang": "f", "ziel": "selbst", "einmalig": true, "w": {"v": 1}, "plus": {}, "tun": [["aderlass", "v"]], "text": "Verliere {v} Leben."},
}
