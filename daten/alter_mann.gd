class_name AlterMann
## Erste Zone. "Alter Mann" nennen Bergleute verlassene, zugesetzte Grubenbaue.
## prueft = welcher Ader dieser Gegner das Leben schwer macht
const GEGNER := {
	# --- gewoehnliche ---
	"tropfling": {"name": "Tropfling", "leben": [11, 14], "zuege": {"tropf": {"tun": [["hieb", 2, 2]]}, "platsch": {"tun": [["hieb", 4]]}, "klamm": {"tun": [["hieb", 2], ["klamm", 1]]}}, "wahl": {"tropf": 45, "platsch": 40, "klamm": 15}},
	"stuetzennager": {"name": "Stützennager", "prueft": "stuetzen", "leben": [34, 39], "zuege": {"nagen": {"tun": [["nagen", 7]]}, "biss": {"tun": [["hieb", 9]]}, "wetzen": {"tun": [["wucht", 2], ["panzer", 5]]}}, "wahl": {"nagen": 45, "biss": 35, "wetzen": 20}, "start": "nagen"},
	"sinterkriecher": {"name": "Sinterkriecher", "prueft": "risse", "kitten": 2, "leben": [31, 36], "zuege": {"ueberzug": {"tun": [["panzer", 8], ["hieb", 4]]}, "stich": {"tun": [["hieb", 8]]}, "kruste": {"tun": [["hieb", 6], ["kitten", 3]]}}, "wahl": {"ueberzug": 35, "stich": 40, "kruste": 25}},
	"balgtier": {"name": "Balgtier", "prueft": "staub", "leben": [38, 43], "zuege": {"saugen": {"tun": [["hieb", 5], ["frisst"]]}, "husten": {"tun": [["hieb", 7], ["staub", 1]]}, "pressen": {"tun": [["hieb", 2, 4]]}}, "folge": ["husten", "pressen", "saugen"]},
	"verirrter": {"name": "Verirrter Hauer", "leben": [39, 44], "zuege": {"schlag": {"tun": [["hieb", 10]]}, "murmeln": {"tun": [["muerbe", 2], ["hieb", 3]]}, "doppel": {"tun": [["hieb", 5, 2]]}}, "wahl": {"schlag": 40, "murmeln": 25, "doppel": 35}, "start": "murmeln"},
	"lampenmotte": {"name": "Lampenmotte", "leben": [15, 19], "zuege": {"flattern": {"tun": [["hieb", 2, 2]]}, "trinken": {"tun": [["dunkel", 1], ["hieb", 2]]}, "staub": {"tun": [["blendung", 1], ["hieb", 2]]}}, "wahl": {"flattern": 55, "trinken": 20, "staub": 25}},
	"wurzelgreifer": {"name": "Wurzelgreifer", "prueft": "staub", "leben": [36, 41], "zuege": {"umschlingen": {"tun": [["klamm", 2], ["hieb", 5]]}, "zug": {"tun": [["hieb", 11]]}, "ranken": {"tun": [["panzer", 6], ["heilen", 4]]}}, "folge": ["umschlingen", "zug", "ranken", "zug"]},
	"grubenpferd": {"name": "Blindes Grubenpferd", "prueft": "stuetzen", "leben": [49, 54], "zuege": {"scharren": {"tun": [["panzer", 5], ["hieb", 4]]}, "tritt": {"tun": [["hieb", 7]]}, "durchgehen": {"tun": [["nagen", 16]]}}, "folge": ["scharren", "tritt", "durchgehen"]},
	"russkind": {"name": "Rußkind", "leben": [21, 25], "zuege": {"greifen": {"tun": [["stiehlt", 12], ["hieb", 3]]}, "werfen": {"tun": [["staub", 2], ["hieb", 5]]}, "weg": {"tun": [["flieht"]]}}, "folge": ["greifen", "werfen", "greifen", "weg"]},
	# --- Brocken ---
	"foerdermann": {"name": "Der Fördermann", "leben": [78, 84], "zuege": {"schieben": {"tun": [["hieb", 9], ["wucht", 1]]}, "rammen": {"tun": [["hieb", 16]]}, "kippen": {"tun": [["hieb", 3, 3], ["staub", 2]]}}, "folge": ["schieben", "kippen", "rammen"]},
	"steiger": {"name": "Versteinerter Steiger", "prueft": "risse", "kitten": 3, "leben": [80, 87], "zuege": {"ruege": {"tun": [["muerbe", 2], ["dunkel", 1], ["hieb", 5]]}, "stock": {"tun": [["hieb", 7, 2]]}, "erstarren": {"tun": [["panzer", 14], ["hieb", 7]]}}, "folge": ["ruege", "stock", "erstarren", "stock"]},
	"mottenlampe": {"name": "Mutterlampe", "leben": [67, 74], "zuege": {"locken": {"tun": [["ruf", "lampenmotte"], ["hieb", 6]]}, "gleissen": {"tun": [["blendung", 2], ["hieb", 9]]}, "brennen": {"tun": [["hieb", 14]]}}, "folge": ["locken", "gleissen", "brennen"]},
	# --- Waechter ---
	"foerdermaschine": {"name": "Die Fördermaschine", "leben": [154, 154], "zuege": {"anlaufen": {"tun": [["panzer", 10], ["wucht", 1]]}, "kolben": {"tun": [["hieb", 6, 3]]}, "seil": {"tun": [["hieb", 11], ["klamm", 1]]}, "ueberlauf": {"tun": [["hieb", 22]]}, "dampf": {"tun": [["hieb", 8], ["blendung", 2], ["staub", 2]]}},
		"folge": ["anlaufen", "kolben", "seil", "ueberlauf"], "wut": ["dampf", "kolben", "ueberlauf", "anlaufen", "kolben"]},
	"alter_mann": {"name": "Der Alte Mann", "kitten": 2, "leben": [126, 126], "zuege": {"rufen": {"tun": [["ruf", "tropfling"], ["ruf", "tropfling"], ["hieb", 5]]}, "druck": {"tun": [["nagen", 13]]}, "setzen": {"tun": [["panzer", 12], ["hieb", 7]]}, "bruch": {"tun": [["hieb", 20]]}, "erinnern": {"tun": [["muerbe", 2], ["klamm", 1], ["hieb", 7]]}},
		"folge": ["rufen", "druck", "setzen", "bruch"], "wut": ["erinnern", "bruch", "rufen", "druck"]},
}
const LEICHT := [["tropfling", "tropfling"], ["stuetzennager"], ["sinterkriecher"], ["lampenmotte", "lampenmotte"], ["verirrter"], ["russkind", "tropfling"]]
const SCHWER := [["tropfling", "tropfling", "tropfling", "tropfling"], ["stuetzennager", "lampenmotte"], ["sinterkriecher", "sinterkriecher"], ["balgtier", "tropfling"], ["verirrter", "lampenmotte"], ["wurzelgreifer", "tropfling"], ["grubenpferd"], ["russkind", "stuetzennager"], ["balgtier", "russkind"], ["wurzelgreifer", "lampenmotte"]]
const BROCKEN := [["foerdermann"], ["steiger"], ["mottenlampe"]]
const WAECHTER := [["foerdermaschine"], ["alter_mann"]]
