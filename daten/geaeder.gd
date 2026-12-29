class_name Geaeder
## Der Baum des dauerhaften Fortschritts: Mitte und je Figur vier Aeste zu sechs Knoten, die Lampe teilen sich alle, bezahlt mit Erz.
## Auf Stufe 2 und 4 gabelt sich jeder Ast, eine Gabel kauft man als Ganzes. Was gekauft ist, bleibt fuer immer, aber nur wenige Adern
## gluehen zugleich. Vor jedem Abstieg waehlt man, welche. So waechst die Auswahl schnell und die Staerke sanft.
const ASTNAME := {"risse": "Risse", "stuetzen": "Stützen", "staub": "Staub", "glut": "Glut", "meiler": "Meiler", "rauch": "Rauch", "mass": "Maß", "peilung": "Peilung", "festpunkt": "Festpunkte", "schwarm": "Schwarm", "lockruf": "Lockruf", "kaefig": "Käfig", "lampe": "Lampe"}
## Die vier Aeste einer Figur, die Lampe gehoert allen
static func aeste(held: String) -> Array: return Helden.D[held].adern + ["lampe"]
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

	"glut_1": {"ast": "glut", "stufe": 1, "name": "Warme Stube", "text": "Im ersten Zug: Deine kälteste Handkarte wird 2 Stufen heißer.", "haken": [["erste_hand", [["fache_heisseste", 2]]]]},
	"glut_2a": {"ast": "glut", "stufe": 2, "name": "Hitzeschild", "text": "Spielst du eine weißglühende Karte: 2 Deckung.", "haken": [["weiss_gespielt", [["deckung", 2]]]]},
	"glut_2b": {"ast": "glut", "stufe": 2, "name": "Funkenschlag", "text": "Spielst du eine weißglühende Karte: 3 Schaden an einem zufälligen Gegner.", "haken": [["weiss_gespielt", [["spaene", 3]]]]},
	"glut_3": {"ast": "glut", "stufe": 3, "name": "Langer Haken", "text": "Die Karte „Schürhaken“ in deinem Startdeck ist geschärft.", "scharf": ["schuerhaken"]},
	"glut_4a": {"ast": "glut", "stufe": 4, "name": "Zweite Zange", "text": "Die Brusttasche fasst eine Karte mehr.", "mod": {"taschen": 1}},
	"glut_4b": {"ast": "glut", "stufe": 4, "name": "Angeheizt", "text": "Deine Handkarten im ersten Zug glimmen schon.", "haken": [["erste_hand", [["fache_alle", 1]]]]},

	"meiler_1": {"ast": "meiler", "stufe": 1, "name": "Trockene Scheite", "text": "Kommt eine Karte in den Meiler: 2 Deckung.", "haken": [["eingelegt", [["deckung", 2]]]]},
	"meiler_2a": {"ast": "meiler", "stufe": 2, "name": "Guter Zug", "text": "Kommt eine Karte aus dem Meiler: 3 Deckung.", "haken": [["meiler_fertig", [["deckung", 3]]]]},
	"meiler_2b": {"ast": "meiler", "stufe": 2, "name": "Fliegende Späne", "text": "Kommt eine Karte aus dem Meiler: 4 Schaden an einem zufälligen Gegner.", "haken": [["meiler_fertig", [["spaene", 4]]]]},
	"meiler_3": {"ast": "meiler", "stufe": 3, "name": "Sauber geschichtet", "text": "Die Karte „Einschichten“ in deinem Startdeck ist geschärft.", "scharf": ["einschichten"]},
	"meiler_4a": {"ast": "meiler", "stufe": 4, "name": "Vierter Platz", "text": "In den Meiler passt 1 Karte mehr.", "mod": {"meiler_mehr": 1}},
	"meiler_4b": {"ast": "meiler", "stufe": 4, "name": "Vorgeschichtet", "text": "Im ersten Zug: Die oberste Karte deines Ziehstapels kommt in den Meiler.", "haken": [["erster_zug", [["nachtwache", 1]]]]},

	"rauch_1": {"ast": "rauch", "stufe": 1, "name": "Kalter Rauch", "text": "Im ersten Zug: 3 Rauch.", "haken": [["erster_zug", [["rauch", 3]]]]},
	"rauch_2a": {"ast": "rauch", "stufe": 2, "name": "Rußschicht", "text": "Verbrennt eine deiner Karten: 3 Deckung.", "haken": [["verbrannt", [["deckung", 3]]]]},
	"rauch_2b": {"ast": "rauch", "stufe": 2, "name": "Brennholz", "text": "Verbrennt eine deiner Karten: 2 Schaden an alle.", "haken": [["verbrannt", [["schaden_alle", 2]]]]},
	"rauch_3": {"ast": "rauch", "stufe": 3, "name": "Feuchtes Erbe", "text": "Ein „Mantel zu“ in deinem Startdeck wird zu „Nasses Laub“.", "tausch": [["mantel_zu", "nasses_laub"]]},
	"rauch_4a": {"ast": "rauch", "stufe": 4, "name": "Zäher Qualm", "text": "Machst du Rauch, ist es 1 mehr.", "mod": {"rauch_plus": 1}},
	"rauch_4b": {"ast": "rauch", "stufe": 4, "name": "Alte Asche", "text": "Verbrennt deine erste Karte im Kampf: im nächsten Zug 1 Licht und 1 Karte mehr.", "haken": [["verbrannt", [["genau", 1, ["morgen", 1, 1]]]]]},

	"mass_1": {"ast": "mass", "stufe": 1, "name": "Gute Schule", "text": "Im ersten Zug: Soll +3.", "haken": [["erster_zug", [["soll", 3]]]]},
	"mass_2a": {"ast": "mass", "stufe": 2, "name": "Sauberer Strich", "text": "Punktlandung: 2 Deckung.", "haken": [["landung", [["deckung", 2]]]]},
	"mass_2b": {"ast": "mass", "stufe": 2, "name": "Auf den Punkt", "text": "Punktlandung: 3 Schaden an einem zufälligen Gegner.", "haken": [["landung", [["spaene", 3]]]]},
	"mass_3": {"ast": "mass", "stufe": 3, "name": "Lieblingszahl", "text": "Die Karte „Krumme Sieben“ in deinem Startdeck ist geschärft.", "scharf": ["krumme_sieben"]},
	"mass_4a": {"ast": "mass", "stufe": 4, "name": "Großzügig gerechnet", "text": "In jedem Zug Soll +1.", "haken": [["zugstart", [["soll", 1]]]]},
	"mass_4b": {"ast": "mass", "stufe": 4, "name": "Aus dem Stand", "text": "Deine erste Karte im Kampf ist auf jeden Fall eine Punktlandung.", "haken": [["erster_zug", [["sicher", 1]]]]},

	"peilung_1": {"ast": "peilung", "stufe": 1, "name": "Erster Überblick", "text": "Vor dem ersten Zug: Peilung 4.", "haken": [["erster_zug", [["peilung", 4]]]]},
	"peilung_2a": {"ast": "peilung", "stufe": 2, "name": "Aus sicherer Ferne", "text": "Peilst du: 2 Deckung.", "haken": [["gepeilt", [["deckung", 2]]]]},
	"peilung_2b": {"ast": "peilung", "stufe": 2, "name": "Angepeilt", "text": "Peilst du: 3 Schaden an einem zufälligen Gegner.", "haken": [["gepeilt", [["spaene", 3]]]]},
	"peilung_3": {"ast": "peilung", "stufe": 3, "name": "Zweimal nachgerechnet", "text": "Die Karte „Nachrechnen“ in deinem Startdeck ist geschärft.", "scharf": ["nachrechnen"]},
	"peilung_4a": {"ast": "peilung", "stufe": 4, "name": "Fester Blick", "text": "Zu Beginn deines Zuges: Peilung 1.", "haken": [["zugstart", [["peilung", 1]]]]},
	"peilung_4b": {"ast": "peilung", "stufe": 4, "name": "Nichts Neues", "text": "Ziehst du eine offene Karte: 1 Deckung.", "haken": [["offen_gezogen", [["deckung", 1]]]]},

	"festpunkt_1": {"ast": "festpunkt", "stufe": 1, "name": "Erster Nagel", "text": "Dein erster Angriff im Kampf: 1 Festpunkt auf das Ziel.", "haken": [["angriff", [["erster_fest", 1]]]]},
	"festpunkt_2a": {"ast": "festpunkt", "stufe": 2, "name": "Gut verankert", "text": "Bekommt ein Gegner Festpunkte: 2 Deckung.", "haken": [["festpunkt", [["deckung", 2]]]]},
	"festpunkt_2b": {"ast": "festpunkt", "stufe": 2, "name": "Tief eingeschlagen", "text": "Bekommt ein Gegner Festpunkte: 2 Schaden an ihm.", "haken": [["festpunkt", [["schade", 2]]]]},
	"festpunkt_3": {"ast": "festpunkt", "stufe": 3, "name": "Eigenes Werkzeug", "text": "Ein „Lotschlag“ in deinem Startdeck wird zu „Pflock einschlagen“.", "tausch": [["lotschlag", "pflock"]]},
	"festpunkt_4a": {"ast": "festpunkt", "stufe": 4, "name": "Schon vermessen", "text": "Zu Kampfbeginn: 2 Festpunkte auf den stärksten Gegner.", "haken": [["kampfstart", [["fest_narbe", 2]]]]},
	"festpunkt_4b": {"ast": "festpunkt", "stufe": 4, "name": "Lange Nägel", "text": "Auf jeden Gegner passen 2 Festpunkte mehr.", "mod": {"fest_mehr": 2}},

	"schwarm_1": {"ast": "schwarm", "stufe": 1, "name": "Gut gefüttert", "text": "Zu Kampfbeginn: Dein schwächster Vogel bekommt +1 Kraft.", "haken": [["kampfstart", [["futter", 1]]]]},
	"schwarm_2a": {"ast": "schwarm", "stufe": 2, "name": "Dichtes Gefieder", "text": "Kommt ein neuer Vogel dazu: 3 Deckung.", "haken": [["neuer_vogel", [["deckung", 3]]]]},
	"schwarm_2b": {"ast": "schwarm", "stufe": 2, "name": "Hungrige Neue", "text": "Kommt ein neuer Vogel dazu: 4 Schaden an einem zufälligen Gegner.", "haken": [["neuer_vogel", [["spaene", 4]]]]},
	"schwarm_3": {"ast": "schwarm", "stufe": 3, "name": "Alte Bekannte", "text": "Die Karte „Neuzugang“ in deinem Startdeck ist geschärft.", "scharf": ["neuzugang"]},
	"schwarm_4a": {"ast": "schwarm", "stufe": 4, "name": "Noch ein Küken", "text": "Zu Kampfbeginn: 1 Vogel mehr mit Kraft 1.", "haken": [["kampfstart", [["vogel", 1, 1]]]]},
	"schwarm_4b": {"ast": "schwarm", "stufe": 4, "name": "Aasfresser", "text": "Fällt ein Gegner: Dein schwächster Vogel bekommt +1 Kraft.", "haken": [["gegner_tot", [["futter", 1]]]]},

	"lockruf_1": {"ast": "lockruf", "stufe": 1, "name": "Erster Pfiff", "text": "Im ersten Zug: 1 Flug mehr.", "haken": [["erster_zug", [["lockruf", 1]]]]},
	"lockruf_2a": {"ast": "lockruf", "stufe": 2, "name": "Leise Landung", "text": "Setzt sich ein Vogel auf einen Gegner: 1 Deckung.", "haken": [["gelandet", [["deckung", 1]]]]},
	"lockruf_2b": {"ast": "lockruf", "stufe": 2, "name": "Harte Landung", "text": "Setzt sich ein Vogel auf einen Gegner: 1 Schaden an ihm.", "haken": [["gelandet", [["schade", 1]]]]},
	"lockruf_3": {"ast": "lockruf", "stufe": 3, "name": "Zwei Finger im Mund", "text": "Die Karte „Pfiff“ in deinem Startdeck ist geschärft.", "scharf": ["pfiff"]},
	"lockruf_4a": {"ast": "lockruf", "stufe": 4, "name": "Guter Wind", "text": "In jedem dritten Zug: 2 Flüge mehr.", "haken": [["zugstart", [["zug_je", 3, ["lockruf", 2]]]]]},
	"lockruf_4b": {"ast": "lockruf", "stufe": 4, "name": "Sitz.", "text": "Bleibt am Zugende ein Flug übrig: 3 Deckung.", "haken": [["zugende", [["flug_uebrig", ["deckung", 3]]]]]},

	"kaefig_1": {"ast": "kaefig", "stufe": 1, "name": "Schon zugedeckt", "text": "Zu Kampfbeginn sitzt dein schwächster Vogel schon im Käfig und hat +1 Kraft.", "haken": [["kampfstart", [["frueh_rein", "schwach", 1]]]]},
	"kaefig_2a": {"ast": "kaefig", "stufe": 2, "name": "Dicke Stäbe", "text": "Fliegt ein Vogel in den Käfig: 2 Deckung.", "haken": [["eingesperrt", [["deckung", 2]]]]},
	"kaefig_2b": {"ast": "kaefig", "stufe": 2, "name": "Quietschende Tür", "text": "Geht der Käfig auf: 3 Schaden an alle.", "haken": [["kaefig_auf", [["schaden_alle", 3]]]]},
	"kaefig_3": {"ast": "kaefig", "stufe": 3, "name": "Loser Stab", "text": "Ein „Stockhieb“ in deinem Startdeck wird zu „Gitterstab“.", "tausch": [["stockhieb", "gitterstab"]]},
	"kaefig_4a": {"ast": "kaefig", "stufe": 4, "name": "Volle Näpfe", "text": "In jedem dritten Zug: Vögel im Käfig bekommen +1 Kraft.", "haken": [["zugstart", [["zug_je", 3, ["reife", 1]]]]]},
	"kaefig_4b": {"ast": "kaefig", "stufe": 4, "name": "Alle auf einmal", "text": "Geht der Käfig auf: ziehe 1 Karte.", "haken": [["kaefig_auf", [["ziehen", 1]]]]},

	"lampe_1": {"ast": "lampe", "stufe": 1, "name": "Langer Atem", "text": "Höchstes Leben +6.", "lauf": {"max": 6}},
	"lampe_2a": {"ast": "lampe", "stufe": 2, "name": "Dicker Docht", "text": "Im ersten Zug: 7 Deckung.", "haken": [["erster_zug", [["deckung", 7]]]]},
	"lampe_2b": {"ast": "lampe", "stufe": 2, "name": "Volle Lungen", "text": "Im ersten Zug: ziehe 1 Karte mehr.", "mod": {"start_ziehen": 1}},
	"lampe_3": {"ast": "lampe", "stufe": 3, "name": "Vorschuss", "text": "Du beginnst mit 80 Lohn mehr.", "lauf": {"start_lohn": 80}},
	"lampe_4a": {"ast": "lampe", "stufe": 4, "name": "Letzter Funke", "text": "Einmal je Abstieg: Ein tödlicher Treffer lässt dich mit 8 Leben stehen.", "mod": {"funke": 8}},
	"lampe_4b": {"ast": "lampe", "stufe": 4, "name": "Warme Glut", "text": "Schärfst du im Nachtlager eine Karte, heilst du 10 Leben.", "lauf": {"schaerf_heil": 10}},
}
static func knoten(ast: String, stufe: int) -> Array: return D.keys().filter(func(k: String) -> bool: return D[k].ast == ast and D[k].stufe == stufe)
## Kaufkennung: Gabeln kauft man als Ganzes, "risse_2" steht fuer beide Seiten
static func kauf(id: String) -> String: return id.trim_suffix("a").trim_suffix("b") if D[id].stufe in [2, 4] else id
static func davor(id: String) -> String: var d: Dictionary = D[id]; return "" if d.stufe == 0 else "mitte" if d.stufe == 1 else "%s_%d" % [d.ast, d.stufe - 1]
## Gehoert der Knoten (oder die Kaufkennung) zu dieser Figur? Mitte und Lampe gehoeren allen
static func passt(held: String, id: String) -> bool: var a := id.get_slice("_", 0); return a in ["mitte", "lampe"] or a in Helden.D[held].adern
