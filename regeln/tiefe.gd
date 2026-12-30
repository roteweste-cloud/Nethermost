class_name Tiefe
## Steigerung des endlosen Abstiegs. Sohle 1 bis 3 sind von Hand gestimmt, danach waechst alles gleichmaessig vervielfachend.
const LEBEN := [1.0, 1.55, 2.15]
const SCHADEN := [1.0, 1.3, 1.55]
const LEBEN_JE := 1.40
const SCHADEN_JE := 1.25
## Haerte je Kampfart: [Leben, Schaden]. Hier wird nachgestellt, wenn etwas zu leicht oder zu schwer ist. Die Werte in daten/ beschreiben nur, wie sich Gegner
## derselben Art zueinander verhalten. leicht = die ersten drei Etagen jeder Sohle, probe = Probeschicht, dort soll man die Figuren kennenlernen.
const ART := {"leicht": [1.188, 1.235], "kampf": [1.235, 1.33], "brocken": [1.663, 1.52], "waechter": [1.52, 1.425], "probe": [1.0, 1.0]}
static func art_leben(art: String) -> float: return ART[art][0]
static func art_schaden(art: String) -> float: return ART[art][1]
## Zusaetzlicher Faktor fuer Messungen: um wie viel darf der Gegner wachsen, bis die Siegquote wieder dieselbe ist
static var probe_leben := 1.0
static var probe_schaden := 1.0
static func leben(sohle: int) -> float: return probe_leben * _stufe(LEBEN, LEBEN_JE, sohle)
static func schaden(sohle: int) -> float: return probe_schaden * _stufe(SCHADEN, SCHADEN_JE, sohle)
static func _stufe(l: Array, je: float, sohle: int) -> float: return l[sohle - 1] if sohle <= 3 else l[2] * pow(je, sohle - 3)

## Ab Sohle 2 kommt je Sohle eine dazu, die Spielerin waehlt aus zweien. mod und haken wirken im Kampf, lauf ausserhalb.
## Auch hier gilt: nichts, was nur eine Figur oder eine Ader trifft.
const VERWERFUNGEN := {
	"harter_berg": {"name": "Harter Berg", "text": "Gegner beginnen mit 8 Deckung, tiefer unten mit mehr.", "mod": {"gegner_deckung": 8}},
	"wilder_berg": {"name": "Wilder Berg", "text": "Alle Gegner beginnen mit 1 Wucht.", "mod": {"gegner_wucht": 1}},
	"schwere_brocken": {"name": "Schwere Brocken", "text": "Brocken haben ein Viertel mehr Leben.", "mod": {"brocken_leben": 25}},
	"glimmende_brocken": {"name": "Glimmende Brocken", "text": "Alle Brocken brennen. Sie sind stärker, geben aber mehr Beute.", "lauf": {"alle_brennen": 1}},
	"schwere_waechter": {"name": "Schwere Wächter", "text": "Wächter beginnen mit 1 Wucht und einem Fünftel ihres Lebens als Deckung.", "mod": {"waechter_wucht": 1, "waechter_panzer": 20}},
	"loser_schutt": {"name": "Loser Schutt", "text": "Zu Kampfbeginn: 2 Schutt in den Ziehstapel.", "haken": [["kampfstart", [["schutt_zieh", 2]]]]},
	"giftige_wetter": {"name": "Giftige Wetter", "text": "Zu Kampfbeginn: 3 Zehrung.", "haken": [["kampfstart", [["zustand", "zehrung", 3]]]]},
	"kalte_sohle": {"name": "Kalte Sohle", "text": "Zu Kampfbeginn: 1 Frost.", "haken": [["kampfstart", [["zustand", "frost", 1]]]]},
	"rostige_nieten": {"name": "Rostige Nieten", "text": "Zu Kampfbeginn: 2 Rost.", "haken": [["kampfstart", [["zustand", "rost", 2]]]]},
	"enge_taschen": {"name": "Zugenähte Tasche", "text": "Die Brusttasche fasst eine Karte weniger.", "mod": {"taschen": -1}},
	"knappes_oel": {"name": "Knappes Öl", "text": "Im Nachtlager heilst du ein Drittel weniger.", "lauf": {"rast_p": -33}},
	"alte_rechnung": {"name": "Alte Rechnung", "text": "Der Trödler verlangt 40 % mehr.", "lauf": {"preis_p": 40}},
	"magerer_lohn": {"name": "Magerer Lohn", "text": "Ein Viertel weniger Lohn.", "lauf": {"lohn_p": -25}},
	"truebes_licht": {"name": "Trübes Licht", "text": "Nach Kämpfen eine Karte weniger zur Wahl.", "lauf": {"auswahl": -1}},
	"undichter_guertel": {"name": "Undichter Gürtel", "text": "Am Gürtel ist ein Platz weniger, und du findest seltener Tränke.", "lauf": {"guertel": -1, "trank_p": -15}},
}
## Sind alle anderen vergeben, drueckt der Berg mit diesen weiter. Sie duerfen mehrfach vorkommen.
const ENDLOS := {
	"tieferer_druck": {"name": "Tieferer Druck", "text": "Alle Gegner beginnen mit 1 Wucht mehr.", "mod": {"gegner_wucht": 1}},
	"rissiger_schacht": {"name": "Rissiger Schacht", "text": "Zu Kampfbeginn: 1 Schutt mehr in den Ziehstapel.", "haken": [["kampfstart", [["schutt_zieh", 1]]]]},
	"zaeher_berg": {"name": "Zäher Berg", "text": "Alle Gegner haben 10 % mehr Leben.", "mod": {"gegner_leben": 10}},
	"steigende_preise": {"name": "Steigende Preise", "text": "Der Trödler verlangt noch einmal 15 % mehr.", "lauf": {"preis_p": 15}},
}
## Tiefendruck: frei waehlbare Haerte. Stufe n enthaelt alles bis n, je Stufe gibt es 5 % mehr Erz. Alle Werte liest Lauf.lauf_wert.
const DRUCK := [
	{"text": "Ein Drittel mehr Brocken auf dem Plan.", "lauf": {"brocken_mehr": 35}},
	{"text": "Gegner machen 10 % mehr Schaden.", "lauf": {"schaden_p": 10}},
	{"text": "Brocken haben 12 % mehr Leben.", "lauf": {"brocken_p": 12}},
	{"text": "Wächter haben 15 % mehr Leben und machen 15 % mehr Schaden.", "lauf": {"waechter_p": 15}},
	{"text": "Im Nachtlager heilst du ein Sechstel weniger.", "lauf": {"rast_p": -17}},
	{"text": "Du beginnst mit 90 % deines Lebens.", "lauf": {"start_leben_p": -10}},
	{"text": "Alle Gegner haben 10 % mehr Leben.", "lauf": {"leben_p": 10}},
	{"text": "Der Trödler verlangt 10 % mehr.", "lauf": {"preis_p": 10}},
	{"text": "Du findest seltener Tränke.", "lauf": {"trank_p": -10}},
	{"text": "Im Startdeck liegt der Fluch Taubes Gestein.", "lauf": {"start_taub": 1}},
	{"text": "Am Gürtel ist ein Platz weniger.", "lauf": {"guertel": -1}},
	{"text": "Gefundene Karten sind nur halb so oft geschärft.", "lauf": {"scharf_p": -50}},
	{"text": "15 % weniger Lohn.", "lauf": {"lohn_p": -15}},
	{"text": "6 höchstes Leben weniger.", "lauf": {"max": -6}},
	{"text": "Jeder Fund am Weg kostet dich 3 Leben.", "lauf": {"fund_heil": -3}},
	{"text": "Gegner machen noch einmal 10 % mehr Schaden.", "lauf": {"schaden_p": 10}},
	{"text": "Brocken beginnen mit 1 Wucht.", "lauf": {"brocken_wucht": 1}},
	{"text": "Auf jeder Sohle brennt ein Brocken mehr.", "lauf": {"brenner": 1}},
	{"text": "Wächter beginnen mit 15 % ihres Lebens als Deckung.", "lauf": {"waechter_panzer": 15}},
	{"text": "Ab Sohle 3 warten zwei Wächter, einer nach dem anderen.", "lauf": {"zwei_waechter": 1}},
]
static func verwerfung(id: String) -> Dictionary: return VERWERFUNGEN[id] if VERWERFUNGEN.has(id) else ENDLOS[id]
static func gibt_es(id: String) -> bool: return VERWERFUNGEN.has(id) or ENDLOS.has(id)
