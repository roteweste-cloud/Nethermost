class_name Meer
## Dritte Zone: das Meer ohne Ufer. Wasser, wo keines sein kann, darueber eine Decke aus Fels wie ein Nachthimmel.
const GEGNER := {
	"leuchtqualle": {"name": "Leuchtqualle", "eigen": {"dornen": 2}, "leben": [18, 22], "zuege": {"nesseln": {"tun": [["zehrung", 2], ["hieb", 2]]}, "schweben": {"tun": [["panzer", 4], ["blendung", 1]]}, "schlag": {"tun": [["hieb", 5]]}}, "wahl": {"nesseln": 35, "schweben": 20, "schlag": 45}},
	"ankerkrebs": {"name": "Ankerkrebs", "eigen": {"kruste": 5}, "leben": [33, 38], "zuege": {"schere": {"tun": [["hieb", 10]]}, "anker": {"tun": [["klamm", 2], ["hieb", 5]]}, "eingraben": {"tun": [["panzer", 5], ["hieb", 3], ["wucht", 1]]}}, "folge": ["anker", "schere", "eingraben", "schere"]},
	"glockenfisch": {"name": "Glockenfisch", "leben": [29, 34], "zuege": {"laeuten": {"tun": [["hieb", 2], ["wucht_alle", 2]]}, "biss": {"tun": [["hieb", 9]]}, "droehnen": {"tun": [["hieb", 5], ["muerbe", 1]]}}, "wahl": {"laeuten": 25, "biss": 45, "droehnen": 30}},
	"treibholzmann": {"name": "Treibholzmann", "leben": [42, 47], "zuege": {"schwemmen": {"tun": [["schutt", 1], ["hieb", 7]]}, "keule": {"tun": [["hieb", 12]]}, "zusammenwachsen": {"tun": [["heilen", 6], ["panzer", 5], ["hieb", 3]]}}, "folge": ["schwemmen", "keule", "zusammenwachsen"]},
	"netzfrau": {"name": "Netzfrau", "leben": [34, 39], "zuege": {"netz": {"tun": [["nimmt"], ["klamm", 1], ["hieb", 3]]}, "haken": {"tun": [["hieb", 10]]}, "einholen": {"tun": [["saugt", 8]]}}, "folge": ["netz", "haken", "einholen"]},
	"flaschengeist": {"name": "Flaschenpostgeist", "tod": [["hieb", 4]], "leben": [19, 23], "zuege": {"post": {"tun": [["schutt", 1], ["hieb", 3]]}, "scherben": {"tun": [["hieb", 3, 2]]}, "korken": {"tun": [["panzer", 5], ["blendung", 1]]}}, "wahl": {"post": 35, "scherben": 45, "korken": 20}},
	"rohrmuraene": {"name": "Rohrmuräne", "leben": [32, 37], "zuege": {"lauern": {"tun": [["laedt"], ["panzer", 8]]}, "vorschnellen": {"tun": [["hieb", 17]]}, "winden": {"tun": [["hieb", 4, 2]]}}, "folge": ["winden", "lauern", "vorschnellen"]},
	"igel": {"name": "Morgensternigel", "eigen": {"dornen": 3}, "leben": [27, 31], "zuege": {"rollen": {"tun": [["hieb", 7]]}, "igeln": {"tun": [["panzer", 8], ["hieb", 2]]}, "stacheln": {"tun": [["hieb", 2, 4]]}}, "wahl": {"rollen": 40, "igeln": 25, "stacheln": 35}},
	"matrose": {"name": "Ertrunkener Matrose", "leben": [37, 42], "zuege": {"entern": {"tun": [["hieb", 5, 2]]}, "grog": {"tun": [["heilen", 5], ["wucht", 2]]}, "wuergen": {"tun": [["saugt", 9]]}}, "wahl": {"entern": 45, "grog": 20, "wuergen": 35}, "start": "entern"},
	"moewe": {"name": "Blinde Möwe", "leben": [12, 15], "zuege": {"picken": {"tun": [["hieb", 2, 2]]}, "schreien": {"tun": [["hieb", 2], ["muerbe", 1]]}, "stehlen": {"tun": [["stiehlt", 5], ["hieb", 3]]}}, "wahl": {"picken": 50, "schreien": 25, "stehlen": 25}},
	"hauskrabbe": {"name": "Hauskrabbe", "eigen": {"hoechstens": 36}, "leben": [37, 42], "zuege": {"scheren": {"tun": [["hieb", 5, 2]]}, "einziehen": {"tun": [["panzer", 9], ["hieb", 4]]}, "schornstein": {"tun": [["blendung", 1], ["zehrung", 2], ["hieb", 5]]}}, "folge": ["schornstein", "scheren", "einziehen", "scheren"]},
	"fangarm": {"name": "Fangarm", "leben": [15, 18], "zuege": {"klatschen": {"tun": [["hieb", 5]]}, "packen": {"tun": [["klamm", 1], ["hieb", 2]]}}, "wahl": {"klatschen": 65, "packen": 35}},
	# --- Brocken ---
	"leuchtturm": {"name": "Wandernder Leuchtturm", "leben": [82, 88], "zuege": {"strahl": {"tun": [["blendung", 2], ["hieb", 9]]}, "stampfen": {"tun": [["hieb", 16]]}, "nebelhorn": {"tun": [["frost", 1], ["hieb", 5], ["muerbe", 2]]}}, "folge": ["strahl", "nebelhorn", "stampfen"]},
	"galionsfigur": {"name": "Die Galionsfigur", "leben": [76, 82], "zuege": {"gesang": {"tun": [["frost", 2], ["hieb", 6]]}, "welle": {"tun": [["hieb", 5, 3]]}, "umarmung": {"tun": [["saugt", 13]]}}, "folge": ["gesang", "welle", "umarmung"]},
	"taucher": {"name": "Der Taucher", "eigen": {"schuppen": 2}, "leben": [68, 74], "zuege": {"sinken": {"tun": [["panzer", 9], ["klamm", 1], ["hieb", 5]]}, "schlauch": {"tun": [["saugt", 8], ["zehrung", 2]]}, "bleischuh": {"tun": [["hieb", 17]]}}, "folge": ["schlauch", "sinken", "bleischuh"]},
	# --- Waechter ---
	"krake": {"name": "Der Krake im Schacht", "leben": [108, 108], "zuege": {"greifen": {"tun": [["ruf", "fangarm"], ["ruf", "fangarm"], ["hieb", 5]]}, "tinte": {"tun": [["blendung", 2], ["dunkel", 1], ["hieb", 7]]}, "pressen": {"tun": [["hieb", 8, 2]]}, "schlag": {"tun": [["hieb", 18]]}},
		"folge": ["greifen", "pressen", "tinte", "schlag"], "wut": ["tinte", "schlag", "greifen", "pressen"]},
	"heimkehr": {"name": "Die Heimkehr", "eigen": {"kehrt_wieder": 20}, "leben": [116, 116], "zuege": {"breitseite": {"tun": [["hieb", 5, 4]]}, "laterne": {"tun": [["frost", 2], ["hieb", 9]]}, "mannschaft": {"tun": [["ruf", "moewe"], ["panzer", 9], ["hieb", 4]]}, "rammen": {"tun": [["hieb", 22]]}},
		"folge": ["laterne", "breitseite", "mannschaft", "rammen"], "wut": ["breitseite", "laterne", "rammen", "mannschaft"]},
	"wal": {"name": "Der Wal, der Hollern verschluckte", "eigen": {"hoechstens": 60}, "leben": [132, 132], "zuege": {"schlucken": {"tun": [["nimmt"], ["nimmt"], ["hieb", 8]]}, "gesang": {"tun": [["zehrung", 3], ["hieb", 4], ["muerbe", 2]]}, "fluke": {"tun": [["hieb", 21]]}, "fontaene": {"tun": [["schutt", 2], ["hieb", 4, 3]]}},
		"folge": ["schlucken", "fontaene", "gesang", "fluke"], "wut": ["fontaene", "fluke", "gesang", "fluke"]},
}
const LEICHT := [["leuchtqualle", "moewe"], ["glockenfisch"], ["matrose"], ["rohrmuraene"], ["igel"], ["moewe", "moewe"], ["flaschengeist", "leuchtqualle"], ["netzfrau"]]
const SCHWER := [["ankerkrebs", "leuchtqualle"], ["moewe", "moewe", "moewe", "moewe"], ["treibholzmann", "moewe"], ["netzfrau", "glockenfisch"], ["hauskrabbe"], ["matrose", "flaschengeist"], ["igel", "igel"], ["rohrmuraene", "leuchtqualle"], ["flaschengeist", "flaschengeist", "leuchtqualle"], ["ankerkrebs", "moewe"], ["treibholzmann", "flaschengeist"], ["hauskrabbe", "fangarm"]]
const BROCKEN := [["leuchtturm"], ["galionsfigur"], ["taucher"]]
const WAECHTER := [["krake"], ["heimkehr"], ["wal"]]
