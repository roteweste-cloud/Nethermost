class_name AlterMann
## Erste Zone. "Alter Mann" nennen Bergleute verlassene, zugesetzte Grubenbaue. Aufbau der Eintraege: siehe regeln/gegner.gd
const GEGNER := {
	# --- gewoehnliche ---
	"tropfling": {"name": "Tropfling", "leben": [11, 14], "zuege": {"tropf": {"tun": [["hieb", 2, 2]]}, "platsch": {"tun": [["hieb", 4]]}, "klamm": {"tun": [["hieb", 2], ["klamm", 1]]}}, "wahl": {"tropf": 45, "platsch": 40, "klamm": 15}},
	"stuetzennager": {"name": "Grubennager", "leben": [34, 39], "zuege": {"nagen": {"tun": [["hieb", 6], ["rost", 1]]}, "biss": {"tun": [["hieb", 10]]}, "wetzen": {"tun": [["wucht", 2], ["panzer", 5]]}}, "wahl": {"nagen": 45, "biss": 35, "wetzen": 20}, "start": "nagen"},
	"sinterkriecher": {"name": "Sinterkriecher", "eigen": {"kruste": 4}, "leben": [28, 33], "zuege": {"ueberzug": {"tun": [["panzer", 5], ["hieb", 4]]}, "stich": {"tun": [["hieb", 9]]}, "kruste": {"tun": [["hieb", 5], ["muerbe", 1]]}}, "wahl": {"ueberzug": 35, "stich": 40, "kruste": 25}},
	"balgtier": {"name": "Balgtier", "leben": [38, 43], "zuege": {"saugen": {"tun": [["saugt", 8]]}, "husten": {"tun": [["hieb", 7], ["schutt", 1]]}, "pressen": {"tun": [["hieb", 2, 4]]}}, "folge": ["husten", "pressen", "saugen"]},
	"verirrter": {"name": "Verirrter Hauer", "leben": [39, 44], "zuege": {"schlag": {"tun": [["hieb", 10]]}, "murmeln": {"tun": [["hieb", 3], ["muerbe", 2]]}, "doppel": {"tun": [["hieb", 5, 2]]}}, "wahl": {"schlag": 40, "murmeln": 25, "doppel": 35}, "start": "murmeln"},
	"lampenmotte": {"name": "Lampenmotte", "leben": [15, 19], "zuege": {"flattern": {"tun": [["hieb", 2, 2]]}, "trinken": {"tun": [["dunkel", 1], ["hieb", 2]]}, "staub": {"tun": [["blendung", 1], ["hieb", 2]]}}, "wahl": {"flattern": 55, "trinken": 20, "staub": 25}},
	"wurzelgreifer": {"name": "Wurzelgreifer", "leben": [36, 41], "zuege": {"umschlingen": {"tun": [["klamm", 2], ["hieb", 5]]}, "zug": {"tun": [["hieb", 11]]}, "ranken": {"tun": [["panzer", 6], ["heilen", 4]]}}, "folge": ["umschlingen", "zug", "ranken", "zug"]},
	"grubenpferd": {"name": "Blindes Grubenpferd", "leben": [54, 59], "eigen": {"gehoer": 2}, "zuege": {"scharren": {"tun": [["panzer", 6], ["hieb", 3]]}, "tritt": {"tun": [["hieb", 5]]}, "durchgehen": {"tun": [["hieb", 14]]}}, "folge": ["scharren", "tritt", "durchgehen"]},
	"russkind": {"name": "Rußkind", "leben": [21, 25], "zuege": {"greifen": {"tun": [["stiehlt", 12], ["hieb", 3]]}, "werfen": {"tun": [["schutt", 1], ["hieb", 5]]}, "weg": {"tun": [["flieht"]]}}, "folge": ["greifen", "werfen", "greifen", "weg"]},
	"leerer_kittel": {"name": "Leerer Kittel", "eigen": {"kehrt_wieder": 40}, "leben": [23, 27], "zuege": {"aermel": {"tun": [["anprobe", 8, 14]]}, "umarmen": {"tun": [["klamm", 1], ["hieb", 8]]}, "haengen": {"tun": [["panzer", 6], ["hieb", 7]]}}, "wahl": {"aermel": 50, "umarmen": 30, "haengen": 20}, "start": "aermel"},
	"lorenspinne": {"name": "Lorenspinne", "leben": [35, 40], "zuege": {"netz": {"tun": [["klamm", 1], ["panzer", 5]]}, "biss": {"tun": [["hieb", 5], ["zehrung", 3]]}, "lauern": {"tun": [["laedt"], ["hieb", 3]]}, "sprung": {"tun": [["hieb", 15]]}}, "folge": ["biss", "netz", "lauern", "sprung"]},
	"sporenpilz": {"name": "Sporenpilz", "tod": [["zehrung", 2]], "leben": [17, 21], "zuege": {"sporen": {"tun": [["zehrung", 2], ["hieb", 1]]}, "stoss": {"tun": [["hieb", 5]]}, "wachsen": {"tun": [["heilen_alle", 4], ["hieb", 2]]}}, "wahl": {"sporen": 35, "stoss": 40, "wachsen": 25}},
	# --- Brocken ---
	"foerdermann": {"name": "Der Fördermann", "leben": [78, 84], "zuege": {"schieben": {"tun": [["hieb", 9], ["wucht", 1]]}, "rammen": {"tun": [["hieb", 16]]}, "kippen": {"tun": [["hieb", 3, 3], ["schutt", 2]]}}, "folge": ["schieben", "kippen", "rammen"]},
	"steiger": {"name": "Versteinerter Steiger", "eigen": {"schuppen": 2}, "leben": [70, 76], "zuege": {"ruege": {"tun": [["befehl", 10], ["muerbe", 2]]}, "stock": {"tun": [["befehl", 15]]}, "erstarren": {"tun": [["panzer", 12], ["hieb", 10]]}}, "folge": ["ruege", "stock", "erstarren", "stock"]},
	"mottenlampe": {"name": "Mutterlampe", "leben": [54, 60], "zuege": {"locken": {"tun": [["ruf", "lampenmotte"], ["hieb", 4]]}, "gleissen": {"tun": [["blendung", 2], ["hieb", 8]]}, "brennen": {"tun": [["hieb", 14]]}}, "folge": ["locken", "gleissen", "brennen"]},
	# --- Waechter ---
	"foerdermaschine": {"name": "Die Fördermaschine", "leben": [154, 154], "zuege": {"anlaufen": {"tun": [["panzer", 10], ["wucht", 1]]}, "kolben": {"tun": [["hieb", 6, 3]]}, "seil": {"tun": [["hieb", 11], ["klamm", 1]]}, "ueberlauf": {"tun": [["hieb", 22]]}, "dampf": {"tun": [["hieb", 8], ["blendung", 2], ["schutt", 2]]}},
		"folge": ["anlaufen", "kolben", "seil", "ueberlauf"], "wut": ["dampf", "kolben", "ueberlauf", "anlaufen", "kolben"]},
	"alter_mann": {"name": "Der Alte Mann", "leben": [124, 124], "zuege": {"rufen": {"tun": [["ruf", "tropfling"], ["ruf", "tropfling"], ["hieb", 5]]}, "druck": {"tun": [["hieb", 15]]}, "setzen": {"tun": [["panzer", 12], ["hieb", 7]]}, "bruch": {"tun": [["hieb", 20]]}, "erinnern": {"tun": [["klamm", 1], ["hieb", 7], ["muerbe", 2]]}},
		"folge": ["rufen", "druck", "setzen", "bruch"], "wut": ["erinnern", "bruch", "rufen", "druck"]},
	"mundloch": {"name": "Das Mundloch", "leben": [152, 152], "zuege": {"einatmen": {"tun": [["nimmt"], ["panzer", 12], ["hieb", 5]]}, "ausatmen": {"tun": [["hieb", 9], ["schutt", 2]]}, "kauen": {"tun": [["hieb", 5, 3]]}, "zubeissen": {"tun": [["hieb", 22]]}, "schlingen": {"tun": [["saugt", 12], ["klamm", 1]]}},
		"folge": ["ausatmen", "kauen", "einatmen", "zubeissen"], "wut": ["schlingen", "kauen", "zubeissen", "ausatmen"]},
}
const LEICHT := [["tropfling", "tropfling"], ["stuetzennager"], ["sinterkriecher"], ["lampenmotte", "lampenmotte"], ["verirrter"], ["russkind", "tropfling"], ["sporenpilz", "tropfling"], ["leerer_kittel"]]
const SCHWER := [["tropfling", "tropfling", "tropfling", "tropfling"], ["stuetzennager", "lampenmotte"], ["sinterkriecher", "sinterkriecher"], ["balgtier", "tropfling"], ["verirrter", "lampenmotte"], ["wurzelgreifer", "tropfling"], ["grubenpferd"], ["russkind", "stuetzennager"], ["balgtier", "russkind"], ["wurzelgreifer", "lampenmotte"],
	["leerer_kittel", "leerer_kittel"], ["lorenspinne", "tropfling"], ["sporenpilz", "sporenpilz"], ["lorenspinne", "sporenpilz"]]
const BROCKEN := [["foerdermann"], ["steiger"], ["mottenlampe"]]
const WAECHTER := [["foerdermaschine"], ["alter_mann"], ["mundloch"]]
