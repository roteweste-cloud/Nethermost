class_name AlterMann
## Erste Zone. "Alter Mann" nennen Bergleute verlassene, zugesetzte Grubenbaue.
## prueft = welcher Ader dieser Gegner das Leben schwer macht
const GEGNER := {
	# --- gewoehnliche ---
	"tropfling": {"name": "Tropfling", "leben": [13, 17], "zuege": {"tropf": {"tun": [["hieb", 2, 2]]}, "platsch": {"tun": [["hieb", 5]]}, "klamm": {"tun": [["hieb", 2], ["klamm", 1]]}}, "wahl": {"tropf": 45, "platsch": 40, "klamm": 15}},
	"stuetzennager": {"name": "Stützennager", "prueft": "stuetzen", "leben": [42, 48], "zuege": {"nagen": {"tun": [["nagen", 8]]}, "biss": {"tun": [["hieb", 11]]}, "wetzen": {"tun": [["wucht", 2], ["panzer", 6]]}}, "wahl": {"nagen": 45, "biss": 35, "wetzen": 20}, "start": "nagen"},
	"sinterkriecher": {"name": "Sinterkriecher", "prueft": "risse", "kitten": 2, "leben": [38, 44], "zuege": {"ueberzug": {"tun": [["panzer", 9], ["hieb", 5]]}, "stich": {"tun": [["hieb", 10]]}, "kruste": {"tun": [["hieb", 7], ["kitten", 3]]}}, "wahl": {"ueberzug": 35, "stich": 40, "kruste": 25}},
	"balgtier": {"name": "Balgtier", "prueft": "staub", "leben": [46, 52], "zuege": {"saugen": {"tun": [["hieb", 6], ["frisst"]]}, "husten": {"tun": [["hieb", 8], ["staub", 1]]}, "pressen": {"tun": [["hieb", 3, 4]]}}, "folge": ["husten", "pressen", "saugen"]},
	"verirrter": {"name": "Verirrter Hauer", "leben": [48, 54], "zuege": {"schlag": {"tun": [["hieb", 12]]}, "murmeln": {"tun": [["muerbe", 2], ["hieb", 4]]}, "doppel": {"tun": [["hieb", 6, 2]]}}, "wahl": {"schlag": 40, "murmeln": 25, "doppel": 35}, "start": "murmeln"},
	"lampenmotte": {"name": "Lampenmotte", "leben": [18, 23], "zuege": {"flattern": {"tun": [["hieb", 3, 2]]}, "trinken": {"tun": [["dunkel", 1], ["hieb", 2]]}, "staub": {"tun": [["blendung", 1], ["hieb", 3]]}}, "wahl": {"flattern": 55, "trinken": 20, "staub": 25}},
	"wurzelgreifer": {"name": "Wurzelgreifer", "prueft": "staub", "leben": [44, 50], "zuege": {"umschlingen": {"tun": [["klamm", 2], ["hieb", 6]]}, "zug": {"tun": [["hieb", 13]]}, "ranken": {"tun": [["panzer", 7], ["heilen", 5]]}}, "folge": ["umschlingen", "zug", "ranken", "zug"]},
	"grubenpferd": {"name": "Blindes Grubenpferd", "prueft": "stuetzen", "leben": [60, 66], "zuege": {"scharren": {"tun": [["panzer", 6], ["hieb", 5]]}, "tritt": {"tun": [["hieb", 9]]}, "durchgehen": {"tun": [["nagen", 20]]}}, "folge": ["scharren", "tritt", "durchgehen"]},
	"russkind": {"name": "Rußkind", "leben": [26, 30], "zuege": {"greifen": {"tun": [["stiehlt", 12], ["hieb", 4]]}, "werfen": {"tun": [["staub", 2], ["hieb", 6]]}, "weg": {"tun": [["flieht"]]}}, "folge": ["greifen", "werfen", "greifen", "weg"]},
	# --- Brocken ---
	"foerdermann": {"name": "Der Fördermann", "leben": [104, 112], "zuege": {"schieben": {"tun": [["hieb", 11], ["wucht", 1]]}, "rammen": {"tun": [["hieb", 19]]}, "kippen": {"tun": [["hieb", 4, 3], ["staub", 2]]}}, "folge": ["schieben", "kippen", "rammen"]},
	"steiger": {"name": "Versteinerter Steiger", "prueft": "risse", "kitten": 3, "leben": [98, 106], "zuege": {"ruege": {"tun": [["muerbe", 2], ["dunkel", 1], ["hieb", 6]]}, "stock": {"tun": [["hieb", 9, 2]]}, "erstarren": {"tun": [["panzer", 16], ["hieb", 8]]}}, "folge": ["ruege", "stock", "erstarren", "stock"]},
	"mottenlampe": {"name": "Mutterlampe", "leben": [82, 90], "zuege": {"locken": {"tun": [["ruf", "lampenmotte"], ["hieb", 7]]}, "gleissen": {"tun": [["blendung", 2], ["hieb", 11]]}, "brennen": {"tun": [["hieb", 17]]}}, "folge": ["locken", "gleissen", "brennen"]},
	# --- Waechter ---
	"foerdermaschine": {"name": "Die Fördermaschine", "leben": [218, 218], "zuege": {"anlaufen": {"tun": [["panzer", 12], ["wucht", 1]]}, "kolben": {"tun": [["hieb", 7, 3]]}, "seil": {"tun": [["hieb", 14], ["klamm", 1]]}, "ueberlauf": {"tun": [["hieb", 27]]}, "dampf": {"tun": [["hieb", 10], ["blendung", 2], ["staub", 2]]}},
		"folge": ["anlaufen", "kolben", "seil", "ueberlauf"], "wut": ["dampf", "kolben", "ueberlauf", "anlaufen", "kolben"]},
	"alter_mann": {"name": "Der Alte Mann", "kitten": 2, "leben": [204, 204], "zuege": {"rufen": {"tun": [["ruf", "tropfling"], ["ruf", "tropfling"], ["hieb", 6]]}, "druck": {"tun": [["nagen", 16]]}, "setzen": {"tun": [["panzer", 14], ["hieb", 9]]}, "bruch": {"tun": [["hieb", 24]]}, "erinnern": {"tun": [["muerbe", 2], ["klamm", 1], ["hieb", 9]]}},
		"folge": ["rufen", "druck", "setzen", "bruch"], "wut": ["erinnern", "bruch", "rufen", "druck"]},
}
const LEICHT := [["tropfling", "tropfling"], ["stuetzennager"], ["sinterkriecher"], ["lampenmotte", "lampenmotte"], ["verirrter"], ["russkind", "tropfling"]]
const SCHWER := [["tropfling", "tropfling", "tropfling", "tropfling"], ["stuetzennager", "lampenmotte"], ["sinterkriecher", "sinterkriecher"], ["balgtier", "tropfling"], ["verirrter", "lampenmotte"], ["wurzelgreifer", "tropfling"], ["grubenpferd"], ["russkind", "stuetzennager"], ["balgtier", "russkind"], ["wurzelgreifer", "lampenmotte"]]
const BROCKEN := [["foerdermann"], ["steiger"], ["mottenlampe"]]
const WAECHTER := [["foerdermaschine"], ["alter_mann"]]
