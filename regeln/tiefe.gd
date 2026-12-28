class_name Tiefe
## Steigerung des endlosen Abstiegs. Sohle 1 bis 3 sind von Hand gestimmt, danach waechst alles gleichmaessig vervielfachend.
const LEBEN := [1.0, 1.5, 2.2]
const SCHADEN := [1.0, 1.22, 1.5]
const LEBEN_JE := 1.40
const SCHADEN_JE := 1.25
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
	"matte_wetter": {"name": "Matte Wetter", "text": "Dünne Luft beginnt schon nach 8 Karten im Zug.", "mod": {"duenne_luft": 8}},
	"unruhiger_berg": {"name": "Unruhiger Berg", "text": "Die Unruhe beginnt schon nach 7 Zügen.", "mod": {"unruhe": 7}},
	"loser_schutt": {"name": "Loser Schutt", "text": "Zu Kampfbeginn: 2 Schutt in den Ziehstapel.", "haken": [["kampfstart", [["schutt_zieh", 2]]]]},
	"giftige_wetter": {"name": "Giftige Wetter", "text": "Zu Kampfbeginn: 3 Zehrung.", "haken": [["kampfstart", [["zustand", "zehrung", 3]]]]},
	"kalte_sohle": {"name": "Kalte Sohle", "text": "Zu Kampfbeginn: 1 Frost.", "haken": [["kampfstart", [["zustand", "frost", 1]]]]},
	"rostige_nieten": {"name": "Rostige Nieten", "text": "Zu Kampfbeginn: 2 Rost.", "haken": [["kampfstart", [["zustand", "rost", 2]]]]},
	"enge_taschen": {"name": "Zugenähte Tasche", "text": "Die Brusttasche fasst eine Karte weniger.", "mod": {"taschen": -1}},
	"knappes_oel": {"name": "Knappes Öl", "text": "Am Füllort heilst du ein Drittel weniger.", "lauf": {"rast_p": -33}},
	"alte_rechnung": {"name": "Alte Rechnung", "text": "Der Trödler verlangt 40 % mehr.", "lauf": {"preis_p": 40}},
	"magerer_lohn": {"name": "Magerer Lohn", "text": "Ein Viertel weniger Lohn.", "lauf": {"lohn_p": -25}},
	"truebes_licht": {"name": "Trübes Licht", "text": "Nach Kämpfen eine Karte weniger zur Wahl.", "lauf": {"auswahl": -1}},
	"undichter_guertel": {"name": "Undichter Gürtel", "text": "Am Gürtel ist ein Platz weniger, und du findest seltener Tränke.", "lauf": {"guertel": -1, "trank_p": -15}},
}
