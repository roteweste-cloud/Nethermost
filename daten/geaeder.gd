class_name Geaeder
## Der Baum des dauerhaften Fortschritts: Mitte und vier Aeste zu je sechs Knoten, bezahlt mit Erz.
## Auf Stufe 2 und 4 gabelt sich jeder Ast, eine Gabel kauft man als Ganzes. Was gekauft ist, bleibt fuer immer, aber nur wenige Adern
## gluehen zugleich. Vor jedem Abstieg waehlt man, welche. So waechst die Auswahl schnell und die Staerke sanft.
const AESTE := ["risse", "stuetzen", "staub", "lampe"]
const ASTNAME := {"risse": "Risse", "stuetzen": "Stützen", "staub": "Staub", "lampe": "Lampe"}
const PREIS := {0: 15, 1: 45, 2: 140, 3: 320, 4: 600}
const GLUT := [2, 8, 17]                  # so viele freigelegte Adern (mit der Mitte) geben Platz 1, 2 und 3
const D := {
	"mitte": {"ast": "", "stufe": 0, "name": "Zweiter Griff", "text": "Einmal je Sohle darfst du nach einem Kampf neue Karten aufdecken.", "lauf": {"wuehlen": 1}},

	"risse_1": {"ast": "risse", "stufe": 1, "name": "Gutes Gehör", "text": "Dein erster Angriff im Kampf: 3 Risse auf das Ziel.", "haken": [["angriff", [["erster_risse", 3]]]]},
	"risse_2a": {"ast": "risse", "stufe": 2, "name": "Splitterfang", "text": "Nach jedem Bruch: 3 Deckung.", "haken": [["bruch", [["deckung", 3]]]]},
	"risse_2b": {"ast": "risse", "stufe": 2, "name": "Nachhall", "text": "Nach einem Bruch mit mindestens 6 Rissen: ziehe 1 Karte.", "haken": [["bruch", [["nachhall", 6]]]]},
	"risse_3": {"ast": "risse", "stufe": 3, "name": "Geübter Griff", "text": "Die Karte „Anreißen“ in deinem Startdeck ist geschärft.", "scharf": ["anreissen"]},
	"risse_4a": {"ast": "risse", "stufe": 4, "name": "Haarfeine Spur", "text": "Zu Kampfbeginn: 2 Risse auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 2]]]]},
	"risse_4b": {"ast": "risse", "stufe": 4, "name": "Alte Narbe", "text": "Zu Kampfbeginn: 4 Risse auf den stärksten Gegner.", "haken": [["kampfstart", [["narbe", 4]]]]},

	"stuetzen_1": {"ast": "stuetzen", "stufe": 1, "name": "Trockenes Holz", "text": "Die erste Stütze jedes Kampfes ist um 4 stärker.", "mod": {"erste_stuetze": 4}},
	"stuetzen_2a": {"ast": "stuetzen", "stufe": 2, "name": "Querholz", "text": "Verschwindet eine Stütze: 2 Deckung.", "haken": [["stuetze_weg", [["deckung", 2]]]]},
	"stuetzen_2b": {"ast": "stuetzen", "stufe": 2, "name": "Scharfe Späne", "text": "Verschwindet eine Stütze: 2 Schaden an einem zufälligen Gegner.", "haken": [["stuetze_weg", [["spaene", 2]]]]},
	"stuetzen_3": {"ast": "stuetzen", "stufe": 3, "name": "Gerade Maserung", "text": "Die Karte „Strebe“ in deinem Startdeck ist geschärft.", "scharf": ["strebe"]},
	"stuetzen_4a": {"ast": "stuetzen", "stufe": 4, "name": "Fünfter Platz", "text": "Platz für eine Stütze mehr. Zu Kampfbeginn: Stütze mit 4.", "mod": {"stuetzen_mehr": 1}, "haken": [["kampfstart", [["stuetze", 4]]]]},
	"stuetzen_4b": {"ast": "stuetzen", "stufe": 4, "name": "Junges Harz", "text": "Deine Stützen splittern erst ab dem vierten Zug.", "mod": {"splittern_ab": 4}},

	"staub_1": {"ast": "staub", "stufe": 1, "name": "Feine Nase", "text": "Beim ersten Staub, den du im Kampf ziehst: 2 Licht.", "haken": [["staub_gezogen", [["nase", 2]]]]},
	"staub_2a": {"ast": "staub", "stufe": 2, "name": "Filter", "text": "Je verpufftem Staub: 2 Deckung.", "haken": [["verpufft", [["filter", 2]]]]},
	"staub_2b": {"ast": "staub", "stufe": 2, "name": "Funkenflug", "text": "Verpuffen mindestens 2 Staub auf einmal: ziehe 1 Karte.", "haken": [["verpufft", [["nachhall", 2]]]]},
	"staub_3": {"ast": "staub", "stufe": 3, "name": "Schwarzes Erbe", "text": "Ein „Hauen“ in deinem Startdeck wird zu „Schrämen“.", "tausch": [["hauen", "schraemen"]]},
	"staub_4a": {"ast": "staub", "stufe": 4, "name": "Kohlenkeller", "text": "Im ersten Zug: 1 Staub auf die Hand, ziehe 1 Karte mehr.", "haken": [["erster_zug", [["staub_hand", 1], ["ziehen", 1]]]]},
	"staub_4b": {"ast": "staub", "stufe": 4, "name": "Rußmantel", "text": "Am Zugende: 1 Deckung je Staub auf deiner Hand.", "haken": [["zugende", [["russmantel", 1]]]]},

	"lampe_1": {"ast": "lampe", "stufe": 1, "name": "Langer Atem", "text": "Höchstes Leben +6.", "lauf": {"max": 6}},
	"lampe_2a": {"ast": "lampe", "stufe": 2, "name": "Dicker Docht", "text": "Im ersten Zug: 7 Deckung.", "haken": [["erster_zug", [["deckung", 7]]]]},
	"lampe_2b": {"ast": "lampe", "stufe": 2, "name": "Volle Lungen", "text": "Im ersten Zug: ziehe 1 Karte mehr.", "mod": {"start_ziehen": 1}},
	"lampe_3": {"ast": "lampe", "stufe": 3, "name": "Vorschuss", "text": "Du beginnst mit 80 Lohn mehr.", "lauf": {"start_lohn": 80}},
	"lampe_4a": {"ast": "lampe", "stufe": 4, "name": "Letzter Funke", "text": "Einmal je Abstieg: Ein tödlicher Treffer lässt dich mit 8 Leben stehen.", "mod": {"funke": 8}},
	"lampe_4b": {"ast": "lampe", "stufe": 4, "name": "Warme Glut", "text": "Schärfst du am Füllort eine Karte, heilst du 10 Leben.", "lauf": {"schaerf_heil": 10}},
}
static func knoten(ast: String, stufe: int) -> Array: return D.keys().filter(func(k: String) -> bool: return D[k].ast == ast and D[k].stufe == stufe)
## Kaufkennung: Gabeln kauft man als Ganzes, "risse_2" steht fuer beide Seiten
static func kauf(id: String) -> String: return id.trim_suffix("a").trim_suffix("b") if D[id].stufe in [2, 4] else id
static func davor(id: String) -> String: var d: Dictionary = D[id]; return "" if d.stufe == 0 else "mitte" if d.stufe == 1 else "%s_%d" % [d.ast, d.stufe - 1]
## Gehoert der Knoten (oder die Kaufkennung) zu dieser Figur? Mitte und Lampe gehoeren allen
static func passt(held: String, id: String) -> bool: var a := id.get_slice("_", 0); return a in ["mitte", "lampe"] or a in Helden.D[held].adern
