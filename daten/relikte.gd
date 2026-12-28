class_name Relikte
## 106 Relikte (8 je Ader, 58 fuer alle), 12 Herzstuecke der Waechter, 6 stapelbare Tiefenherzen und sechs Schlusssteine je Figur.
## haken = [Ausloeser, Wirkungen], mod = Dauerwerte, beide liest kampf.gd. lauf = Wirkung ausserhalb des Kampfes, liest lauf.gd.
const D := {
	# --- Risse ---
	"meissel": {"name": "Meißel der Großmutter", "ader": "risse", "text": "Zu Kampfbeginn: 3 Risse auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 3]]]]},
	"stimmgabel": {"name": "Stimmgabel", "ader": "risse", "text": "Nach jedem Bruch: 6 Deckung.", "haken": [["bruch", [["deckung", 6]]]]},
	"lupe": {"name": "Angelaufene Lupe", "ader": "risse", "text": "Schon je 2 Risse geben deinen Treffern +1 Schaden.", "mod": {"risse_je": 2}},
	"bernstein": {"name": "Bernsteinsplitter", "ader": "risse", "text": "Fällt ein Gegner, springen seine Risse auf einen anderen über.", "mod": {"risse_erben": true}},
	"echolot": {"name": "Echolot", "ader": "risse", "text": "Nach jedem Bruch: 2 Risse auf alle Gegner.", "haken": [["bruch", [["risse_alle", 2]]]]},
	"diamantspitze": {"name": "Diamantspitze", "ader": "risse", "text": "Jeder Bruch macht 1 Schaden je Riss mehr.", "mod": {"bruch_je": 1}},
	"wuenschelrute": {"name": "Wünschelrute", "ader": "risse", "text": "In jedem dritten Zug: 5 Risse auf alle Gegner.", "haken": [["zugstart", [["zug_je", 3, ["risse_alle", 5]]]]]},
	"kittmesser": {"name": "Kittmesser", "ader": "risse", "text": "Löst ein Bruch mindestens 9 Risse aus: 1 Licht.", "haken": [["bruch", [["ab", 9, ["licht", 1]]]]]},
	# --- Stuetzen ---
	"fichte": {"name": "Harzige Fichte", "ader": "stuetzen", "text": "Zu Kampfbeginn: Stütze mit 7.", "haken": [["kampfstart", [["stuetze", 7]]]]},
	"eisenschuh": {"name": "Eiserner Schuh", "ader": "stuetzen", "text": "Neue Stützen sind um 2 stärker.", "mod": {"stuetze_plus": 2}},
	"zollstock": {"name": "Zollstock", "ader": "stuetzen", "text": "Platz für 6 Stützen statt 4.", "mod": {"stuetzen_max": 6}},
	"diele": {"name": "Knarrende Diele", "ader": "stuetzen", "text": "Verschwindet eine Stütze: 5 Schaden an alle.", "haken": [["stuetze_weg", [["schaden_alle", 5]]]]},
	"wasserwaage": {"name": "Wasserwaage", "ader": "stuetzen", "text": "Stehen am Zugende 3 Stützen: 5 Deckung.", "haken": [["zugende", [["wenn", "drei_stuetzen", ["deckung", 5]]]]]},
	"harztopf": {"name": "Harztopf", "ader": "stuetzen", "text": "In jedem dritten Zug: alle Stützen +5.", "haken": [["zugstart", [["zug_je", 3, ["staerke", 5]]]]]},
	"bleistift": {"name": "Zimmermannsbleistift", "ader": "stuetzen", "text": "Zu Beginn deines Zuges: deine schwächste Stütze +2.", "haken": [["zugstart", [["staerke_schwaechste", 2]]]]},
	"nagelbrett": {"name": "Nagelbrett", "ader": "stuetzen", "text": "Wer eine deiner Stützen trifft, nimmt 5 Schaden.", "haken": [["stuetze_getroffen", [["schade", 5]]]]},
	# --- Staub ---
	"halstuch": {"name": "Nasses Halstuch", "ader": "staub", "text": "Beim ersten Staub, den du im Zug ziehst: ziehe 1 Karte.", "haken": [["staub_gezogen", [["halstuch"]]]]},
	"feuerstein": {"name": "Feuerstein", "ader": "staub", "text": "Verpufft Staub, zählt 1 mehr.", "mod": {"staub_plus": 1}},
	"kanarienfeder": {"name": "Kanarienfeder", "ader": "staub", "text": "Beginnst du den Zug mit 2 oder mehr Staub auf der Hand: 1 Licht.", "haken": [["gezogen", [["kanarie", 1]]]]},
	"schaufel": {"name": "Kohlenschaufel", "ader": "staub", "text": "Zu Kampfbeginn: 1 Wucht, 2 Staub in den Ziehstapel.", "haken": [["kampfstart", [["wucht", 1], ["staub_zieh", 2]]]]},
	"blasrohr": {"name": "Blasrohr", "ader": "staub", "text": "Immer wenn du Staub ziehst: 3 Schaden an einem zufälligen Gegner.", "haken": [["staub_gezogen", [["spaene", 3]]]]},
	"russbrille": {"name": "Rußbrille", "ader": "staub", "text": "Verpuffen mindestens 3 Staub auf einmal: ziehe 2 Karten.", "haken": [["verpufft", [["ab", 3, ["ziehen", 2]]]]]},
	"goldsieb": {"name": "Goldsieb", "ader": "staub", "text": "Je verpufftem Staub: 2 Deckung.", "haken": [["verpufft", [["filter", 2]]]]},
	"zunderdose": {"name": "Zunderdose", "ader": "staub", "text": "In jedem dritten Zug: 2 Staub auf die Hand und 1 Licht.", "haken": [["zugstart", [["zug_je", 3, ["staub_hand", 2]], ["zug_je", 3, ["licht", 1]]]]]},
	# --- Glut (Jost) ---
	"topflappen": {"name": "Topflappen", "ader": "glut", "text": "Zu Beginn deines Zuges: Deine kälteste Handkarte wird 1 Stufe heißer.", "haken": [["gezogen", [["fache_heisseste", 1]]]]},
	"wetzstahl": {"name": "Wetzstahl", "ader": "glut", "text": "Spielst du eine weißglühende Karte: 4 Deckung.", "haken": [["weiss_gespielt", [["deckung", 4]]]]},
	"schmiedehammer": {"name": "Schmiedehammer", "ader": "glut", "text": "Spielst du eine weißglühende Karte gegen einen Gegner: 6 Schaden extra.", "haken": [["weiss_gespielt", [["schade", 6]]]]},
	"zunderschachtel": {"name": "Zunderschachtel", "ader": "glut", "text": "Spielst du eine weißglühende Karte: 3 Schaden an alle.", "haken": [["weiss_gespielt", [["schaden_alle", 3]]]]},
	"wachskerze": {"name": "Schiefe Kerze", "ader": "glut", "text": "Jede dritte weißglühende Karte eines Kampfes gibt 1 Licht.", "haken": [["weiss_gespielt", [["je", 3, ["licht", 1]]]]]},
	"ofenkachel": {"name": "Ofenkachel", "ader": "glut", "text": "Hast du am Zugende 3 heiße Handkarten: 5 Deckung.", "haken": [["zugende", [["wenn", "drei_heiss", ["deckung", 5]]]]]},
	"kupferkessel": {"name": "Kupferkessel", "ader": "glut", "text": "Deine Handkarten im ersten Zug glimmen schon.", "haken": [["erste_hand", [["fache_alle", 1]]]]},
	"glutschale": {"name": "Glutschale", "ader": "glut", "text": "In jedem dritten Zug: Alle Handkarten werden 1 Stufe heißer.", "haken": [["gezogen", [["zug_je", 3, ["fache_alle", 1]]]]]},
	# --- Meiler (Jost) ---
	"spaten": {"name": "Krummer Spaten", "ader": "meiler", "text": "Im ersten Zug: Die oberste Karte deines Ziehstapels kommt in den Meiler.", "haken": [["erster_zug", [["nachtwache", 1]]]]},
	"holzkiepe": {"name": "Holzkiepe", "ader": "meiler", "text": "In den Meiler passt 1 Karte mehr.", "mod": {"meiler_mehr": 1}},
	"moospolster": {"name": "Moospolster", "ader": "meiler", "text": "Kommt eine Karte in den Meiler: 3 Deckung.", "haken": [["eingelegt", [["deckung", 3]]]]},
	"koehlerglocke": {"name": "Köhlerglocke", "ader": "meiler", "text": "Kommt eine Karte aus dem Meiler: 5 Schaden an alle.", "haken": [["meiler_fertig", [["schaden_alle", 5]]]]},
	"kohlenkorb": {"name": "Kohlenkorb", "ader": "meiler", "text": "Kommt eine Karte aus dem Meiler: 4 Deckung.", "haken": [["meiler_fertig", [["deckung", 4]]]]},
	"kiefernzapfen": {"name": "Kiefernzapfen", "ader": "meiler", "text": "Jede dritte Karte, die aus dem Meiler kommt, gibt 1 Licht.", "haken": [["meiler_fertig", [["je", 3, ["licht", 1]]]]]},
	"windrad": {"name": "Windrad", "ader": "meiler", "text": "In jedem dritten Zug: Alles im Meiler ist 1 Zug früher fertig.", "haken": [["zugstart", [["zug_je", 3, ["luftloch", 1]]]]]},
	"strohballen": {"name": "Strohballen", "ader": "meiler", "text": "Liegen am Zugende 3 Karten im Meiler: 5 Deckung.", "haken": [["zugende", [["wenn", "drei_meiler", ["deckung", 5]]]]]},
	# --- Rauch (Jost) ---
	"raeucheraal": {"name": "Räucheraal", "ader": "rauch", "text": "Zu Kampfbeginn: 5 Rauch.", "haken": [["erster_zug", [["rauch", 5]]]]},
	"nasser_lappen": {"name": "Nasser Lappen", "ader": "rauch", "text": "Hast du am Zugende 4 Rauch: 4 Deckung.", "haken": [["zugende", [["wenn", "rauch4", ["deckung", 4]]]]]},
	"russkruste": {"name": "Rußkruste", "ader": "rauch", "text": "Jede verbrannte Karte gibt 1 Rauch mehr.", "mod": {"rauch_je_brand": 1}},
	"kaminbesen": {"name": "Kaminbesen", "ader": "rauch", "text": "Räumst du mindestens 4 Rauch auf einmal weg: ziehe 2 Karten.", "haken": [["rauch_weg", [["ab", 4, ["ziehen", 2]]]]]},
	"schnupftabak": {"name": "Schnupftabak", "ader": "rauch", "text": "Beginnst du den Zug mit mindestens 4 Rauch: 1 Licht.", "haken": [["zugstart", [["wenn", "rauch4", ["licht", 1]]]]]},
	"fliegengitter": {"name": "Fliegengitter", "ader": "rauch", "text": "Du siehst auch durch dichten Rauch, was Gegner vorhaben. Zu Kampfbeginn: 3 Rauch.", "mod": {"klarsicht": true}, "haken": [["erster_zug", [["rauch", 3]]]]},
	"aschekasten": {"name": "Aschekasten", "ader": "rauch", "text": "Für jede zweite verbrannte Karte: Ziehe im nächsten Zug 1 Karte mehr.", "haken": [["verbrannt", [["je", 2, ["morgen", 0, 1]]]]]},
	"zunderschwamm": {"name": "Zunderschwamm", "ader": "rauch", "text": "Verbrennt eine deiner Karten: 4 Schaden an alle.", "haken": [["verbrannt", [["schaden_alle", 4]]]]},
	# --- Allgemein ---
	"korb": {"name": "Henkelkorb", "ader": "", "text": "Heile nach jedem Kampf 4 Leben.", "lauf": {"heil_nach_kampf": 4}},
	"zweitlampe": {"name": "Zweite Lampe", "ader": "", "text": "Im ersten Zug: 1 Licht.", "haken": [["erster_zug", [["licht", 1]]]]},
	"sohlen": {"name": "Dicke Sohlen", "ader": "", "text": "Im ersten Zug: 9 Deckung.", "haken": [["erster_zug", [["deckung", 9]]]]},
	"lohnbeutel": {"name": "Lohnbeutel", "ader": "", "text": "Ein Viertel mehr Lohn.", "lauf": {"lohn_p": 25}},
	"pfeife": {"name": "Grubenpfeife", "ader": "", "text": "Im ersten Zug: ziehe 2 Karten mehr.", "mod": {"start_ziehen": 2}},
	"schleifstein": {"name": "Schleifstein", "ader": "", "text": "Jeder fünfte Angriff eines Kampfes: 10 Schaden extra.", "haken": [["angriff", [["schleifstein", 5, 10]]]]},
	"filzhut": {"name": "Verbeulter Filzhut", "ader": "", "text": "Der erste Treffer jedes Kampfes kostet höchstens 5 Leben.", "mod": {"erster_treffer": 5}},
	"hering": {"name": "Salzhering", "ader": "", "text": "Beim Fund: 10 Leben mehr, auch im Höchstwert.", "lauf": {"max": 10}},
	"knochenwuerfel": {"name": "Knochenwürfel", "ader": "", "text": "Nach Kämpfen eine Karte mehr zur Auswahl.", "lauf": {"auswahl": 1}},
	"taschenuhr": {"name": "Rostige Taschenuhr", "ader": "", "text": "In jedem dritten Zug: 1 Licht.", "haken": [["zugstart", [["jeder_dritte", 1]]]]},
	"oelkanne": {"name": "Ölkännchen", "ader": "", "text": "Jede Karte, die 0 kostet, gibt 3 Deckung.", "haken": [["gratis", [["deckung", 3]]]]},
	"handschuh": {"name": "Fremder Handschuh", "ader": "", "text": "Die Brusttasche fasst eine Karte mehr.", "mod": {"taschen": 1}},
	"grubenfahne": {"name": "Grubenfahne", "ader": "", "text": "Gegen Brocken und Wächter: 2 Wucht.", "haken": [["kampfstart", [["wenn", "gross", ["wucht", 2]]]]]},
	"hufeisen": {"name": "Verkehrtes Hufeisen", "ader": "", "text": "Zu Kampfbeginn: Alle Gegner sind 2-mal mürbe.", "haken": [["kampfstart", [["g_muerbe", 2]]]]},
	"spiegel": {"name": "Blinder Spiegel", "ader": "", "text": "Zu Kampfbeginn: Alle Gegner sind einmal geblendet.", "haken": [["kampfstart", [["g_blendung", 1]]]]},
	"wecker": {"name": "Lauter Wecker", "ader": "", "text": "Im zweiten Zug: 1 Licht, ziehe 1 Karte mehr.", "haken": [["zugstart", [["zug_genau", 2, ["licht", 1]], ["zug_genau", 2, ["ziehen", 1]]]]]},
	"sanduhr": {"name": "Sanduhr ohne Sand", "ader": "", "text": "Im fünften Zug: 3 Wucht.", "haken": [["zugstart", [["zug_genau", 5, ["wucht", 3]]]]]},
	"taschenmesser": {"name": "Taschenmesser", "ader": "", "text": "Dein erster Angriff in jedem Zug: 3 Schaden extra.", "haken": [["angriff", [["wenn", "angriff1", ["schade", 3]]]]]},
	"spieluhr": {"name": "Spieluhr", "ader": "", "text": "Jede neunte Karte eines Kampfes gibt 1 Licht.", "haken": [["karte", [["je", 9, ["licht", 1]]]]]},
	"schnuersenkel": {"name": "Rote Schnürsenkel", "ader": "", "text": "Nach der fünften Karte eines Zuges: ziehe 1 Karte.", "haken": [["karte_zug", [["genau", 5, ["ziehen", 1]]]]]},
	"fingerhut": {"name": "Fingerhut", "ader": "", "text": "Jeder vierte Handgriff eines Kampfes: 6 Deckung.", "haken": [["handgriff", [["je", 4, ["deckung", 6]]]]]},
	"glocke": {"name": "Kleine Glocke", "ader": "", "text": "Nach jedem achten Angriff eines Kampfes wirkt der nächste zweimal.", "haken": [["angriff", [["je", 8, ["echo", 1]]]]]},
	"kohlestift": {"name": "Kohlestift", "ader": "", "text": "Jede Karte, die 2 oder mehr kostet, gibt 4 Deckung.", "haken": [["teuer", [["deckung", 4]]]]},
	"notizbuch": {"name": "Notizbuch", "ader": "", "text": "Spielst du eine Schicht: ziehe 1 Karte.", "haken": [["schicht_gespielt", [["ziehen", 1]]]]},
	"zigarrenkiste": {"name": "Zigarrenkiste", "ader": "", "text": "Verbraucht sich eine einmalige Karte: 5 Deckung.", "haken": [["verbraucht", [["deckung", 5]]]]},
	"kartenspiel": {"name": "Speckiges Kartenspiel", "ader": "", "text": "Mischst du die Ablage neu: 6 Deckung.", "haken": [["gemischt", [["deckung", 6]]]]},
	"schutzbrief": {"name": "Schutzbrief", "ader": "", "text": "Kostet dich ein Hieb Leben: 4 Deckung.", "haken": [["verletzt", [["deckung", 4]]]]},
	"stacheldraht": {"name": "Stacheldraht", "ader": "", "text": "Wer dich angreift, nimmt je Hieb 2 Schaden.", "haken": [["angegriffen", [["schade", 2]]]]},
	"stoffpuppe": {"name": "Stoffpuppe", "ader": "", "text": "Fällt ein Gegner: 1 Licht, ziehe 1 Karte.", "haken": [["gegner_tot", [["licht", 1], ["ziehen", 1]]]]},
	"steppdecke": {"name": "Steppdecke", "ader": "", "text": "Beginnst du den Zug mit höchstens halbem Leben: 5 Deckung.", "haken": [["zugstart", [["wenn", "halb", ["deckung", 5]]]]]},
	"murmel": {"name": "Glasmurmel", "ader": "", "text": "Endet dein Zug mit leerer Hand: Ziehe im nächsten 1 Karte mehr.", "haken": [["zugende", [["wenn", "leere_hand", ["morgen", 0, 1]]]]]},
	"laternenglas": {"name": "Laternenglas", "ader": "", "text": "Bleibt am Zugende Licht übrig: 5 Deckung.", "haken": [["zugende", [["wenn", "licht_uebrig", ["deckung", 5]]]]]},
	"waermflasche": {"name": "Wärmflasche", "ader": "", "text": "Klamme Finger und Frost machen dir nichts aus.", "mod": {"warm": true}},
	"besen": {"name": "Reisigbesen", "ader": "", "text": "Ziehst du Schutt, verschwindet er, und du ziehst eine Karte nach.", "mod": {"schutt_weg": true}},
	"steckbrief": {"name": "Zerknitterter Steckbrief", "ader": "", "text": "Brocken haben ein Sechstel weniger Leben.", "mod": {"brocken_leben": -16}},
	"kompass": {"name": "Kompass ohne Norden", "ader": "", "text": "Jede unbeleuchtete Strecke: 20 Lohn.", "lauf": {"dunkel_lohn": 20}},
	"wanderstab": {"name": "Wanderstab", "ader": "", "text": "Am Füllort heilst du 10 Leben mehr.", "lauf": {"rast_plus": 10}},
	"blechschwein": {"name": "Blechschwein", "ader": "", "text": "Beim Fund: 130 Lohn.", "lauf": {"lohn_jetzt": 130}},
	"visitenkarte": {"name": "Krummholz’ Visitenkarte", "ader": "", "text": "Beim Trödler ist alles ein Fünftel billiger.", "lauf": {"preis_p": -20}},
	"feile": {"name": "Feine Feile", "ader": "", "text": "Beim Fund: Schärfe 3 zufällige Karten.", "lauf": {"schaerfe_jetzt": 3}},
	"goldzahn": {"name": "Goldzahn", "ader": "", "text": "Nach jedem Kampf: 7 Lohn mehr.", "lauf": {"lohn_nach_kampf": 7}},
	"schwarzbrot": {"name": "Schwarzbrot", "ader": "", "text": "Beim Fund: 6 höchstes Leben mehr, und du heilst 20.", "lauf": {"max": 6, "heile_jetzt": 20}},
	"gluecksgroschen": {"name": "Glücksgroschen", "ader": "", "text": "Bei jedem Fund am Weg: 15 Lohn, und du heilst 3 Leben.", "lauf": {"fund_lohn": 15, "fund_heil": 3}},
	# --- Traenke ---
	"guertel": {"name": "Breiter Gürtel", "ader": "", "text": "Am Gürtel ist Platz für 2 Tränke mehr. Beim Fund: 1 Trank.", "lauf": {"guertel": 2, "trank_jetzt": 1}},
	"destille": {"name": "Kleine Destille", "ader": "", "text": "Nach Kämpfen findest du viel öfter einen Trank.", "lauf": {"trank_p": 30}},
	"messbecher": {"name": "Messbecher", "ader": "", "text": "Tränke wirken um die Hälfte stärker.", "mod": {"trank_mehr": 50}},
	"korkenzieher": {"name": "Korkenzieher", "ader": "", "text": "Trinkst du einen Trank: 5 Deckung, ziehe 1 Karte.", "haken": [["trank", [["deckung", 5], ["ziehen", 1]]]]},
	"feldflasche": {"name": "Feldflasche", "ader": "", "text": "Trinkst du einen Trank: heile 4 Leben.", "haken": [["trank", [["heilen", 4]]]]},
	"streichholz": {"name": "Ein Streichholz", "ader": "", "text": "Beim Fund: Es steckt an deinem Gürtel und beendet einen Kampf. Nur gegen Wächter hilft es nicht.", "lauf": {"trank_fest": "streichholz"}},
	"loch_tasche": {"name": "Loch in der Tasche", "ader": "", "text": "Vor jedem Kampf auf dem Plan liegt ein Trank darin. Nach jedem Kampf: 5 Lohn weniger.", "lauf": {"trank_vor_kampf": 1, "lohn_nach_kampf": -5}},
	# --- Vorausschau, Entdecken, Flueche ---
	"fernrohr": {"name": "Fernrohr", "ader": "", "text": "Zu Beginn deines Zuges: Vorausschau 2.", "haken": [["zugstart", [["vorausschau", 2]]]]},
	"sieb": {"name": "Erzsieb", "ader": "", "text": "Für jede Karte, die du bei der Vorausschau ablegst: 3 Schaden an alle.", "haken": [["aussortiert", [["je_staub_schaden", 3]]]]},
	"grubenbuch": {"name": "Altes Grubenbuch", "ader": "", "text": "Beim Entdecken hast du eine Karte mehr zur Wahl.", "mod": {"entdecken_mehr": 1}},
	"kesselstein": {"name": "Kesselstein", "ader": "", "text": "Verbrauchst du eine Karte: 4 Deckung.", "haken": [["verbraucht", [["deckung", 4]]]]},
	"talisman": {"name": "Talisman", "ader": "", "text": "Wehrt die nächsten 2 Flüche ab.", "lauf": {"fluch_schutz": 2}},
	"aschenbecher": {"name": "Aschenbecher", "ader": "", "text": "Ziehst du einen Fluch oder Schutt: 1 Wucht.", "haken": [["last_gezogen", [["wucht", 1]]]]},
	"schwarze_kohle": {"name": "Schwarze Kohle", "ader": "", "text": "Flüche lassen sich für 1 Licht spielen: 8 Deckung, dann sind sie für diesen Kampf verbraucht.", "mod": {"fluch_spielbar": true}},
	"schlagwetter_zeiger": {"name": "Schlagwetterzeiger", "ader": "", "text": "Der erste Brocken jeder Sohle hat ein Fünftel weniger Leben.", "lauf": {"erster_brocken": 20}},
}
## Was die Waechter in der Brust tragen: sehr stark, aber jedes hat seinen Preis. Man bekommt sie nur beim Tiefergehen, sie reifen nicht.
const HERZ := {
	"herz_maschine": {"name": "Maschinenherz", "ader": "", "text": "In jedem Zug 1 Licht mehr. Alle Gegner beginnen mit 1 Wucht.", "mod": {"licht": 1, "gegner_wucht": 1}},
	"herz_ruhlos": {"name": "Ruheloses Herz", "ader": "", "text": "In jedem Zug 1 Licht mehr. Du kannst am Füllort nicht mehr rasten.", "mod": {"licht": 1}, "lauf": {"keine_rast": 1}},
	"herz_gold": {"name": "Goldenes Herz", "ader": "", "text": "In jedem Zug 1 Licht mehr. Nach Kämpfen gibt es keinen Lohn mehr.", "mod": {"licht": 1}, "lauf": {"lohn_p": -1000}},
	"herz_blind": {"name": "Blindes Herz", "ader": "", "text": "In jedem Zug 1 Licht mehr. Du siehst nicht mehr, was Gegner vorhaben.", "mod": {"licht": 1, "blind": true}},
	"herz_flink": {"name": "Flatterndes Herz", "ader": "", "text": "In jedem Zug 2 Karten mehr. Dafür 6 höchstes Leben weniger.", "mod": {"ziehen_mehr": 2}, "lauf": {"max": -6}},
	"herz_stein": {"name": "Steinernes Herz", "ader": "", "text": "30 höchstes Leben mehr. Am Füllort heilst du nur noch halb so viel.", "lauf": {"max": 30, "rast_p": -50}},
	"herz_wut": {"name": "Kochendes Herz", "ader": "", "text": "Zu Kampfbeginn: 3 Wucht, aber auch du bist 2-mal mürbe.", "haken": [["kampfstart", [["wucht", 3], ["zustand", "muerbe", 2]]]]},
	"herz_hohl": {"name": "Hohles Herz", "ader": "", "text": "Beim Fund: 3 Relikte. Dafür 14 höchstes Leben weniger.", "lauf": {"relikte_jetzt": 3, "max": -14}},
	"herz_warm": {"name": "Warmes Herz", "ader": "", "text": "Heile nach jedem Kampf 9 Leben. Der Trödler verlangt die Hälfte mehr.", "lauf": {"heil_nach_kampf": 9, "preis_p": 50}},
	"herz_feuer": {"name": "Brennendes Herz", "ader": "", "text": "Zu Beginn deines Zuges: 6 Schaden an alle. Zu Kampfbeginn: 4 Zehrung.", "haken": [["zugstart", [["schaden_alle", 6]]], ["kampfstart", [["zustand", "zehrung", 4]]]]},
	"herz_glatt": {"name": "Geschliffenes Herz", "ader": "", "text": "Beim Fund: Schärfe alle Karten. Zu Kampfbeginn: 3 Schutt in den Ziehstapel.", "haken": [["kampfstart", [["schutt_zieh", 3]]]], "lauf": {"schaerfe_jetzt": 99}},
	"herz_trunken": {"name": "Trunkenes Herz", "ader": "", "text": "Am Gürtel ist Platz für 3 Tränke mehr, und nach jedem Kampf findest du einen. Eine Karte weniger zur Wahl.", "lauf": {"guertel": 3, "trank_p": 100, "auswahl": -1}},
}
## Ganz unten schlagen aeltere Herzen. Ab Sohle 5 oder wenn die anderen vergeben sind. Man kann sie mehrfach tragen, dann wirken sie mehrfach.
const TIEFEN_HERZ := {
	"herz_zweiter_stein": {"name": "Herz aus zweitem Stein", "ader": "", "text": "Beim Fund: noch ein Schlussstein.", "lauf": {"schluss_jetzt": 1}},
	"herz_urlicht": {"name": "Urlicht", "ader": "", "text": "In jedem Zug 1 Licht mehr. Alle Gegner beginnen mit 2 Wucht mehr.", "mod": {"licht": 1, "gegner_wucht": 2}},
	"herz_bergecho": {"name": "Echo des Berges", "ader": "", "text": "Die erste Karte jedes Zuges wirkt zweimal. Beim Fund: 1 Fluch.", "mod": {"erste_doppelt": 1}, "lauf": {"fluch_jetzt": 1}},
	"herz_tiefengier": {"name": "Tiefengier", "ader": "", "text": "In jedem Zug 1 Karte mehr. Dafür 10 höchstes Leben weniger.", "mod": {"ziehen_mehr": 1}, "lauf": {"max": -10}},
	"herz_schachtkern": {"name": "Schachtkern", "ader": "", "text": "Zu Kampfbeginn: 3 Wucht. Alle Gegner haben 15 % mehr Leben.", "mod": {"gegner_leben": 15}, "haken": [["kampfstart", [["wucht", 3]]]]},
	"herz_erzherz": {"name": "Erzherz", "ader": "", "text": "Die Hälfte mehr Erz und Lohn. Der Trödler verlangt 30 % mehr.", "lauf": {"erz_p": 50, "lohn_p": 50, "preis_p": 30}},
}
const SCHLUSSSTEINE := {
	"risse": {"name": "Alter Bruch", "ader": "risse", "text": "Ein Bruch verbraucht nur die Hälfte der Risse.", "mod": {"bruch_halb": true}},
	"stuetzen": {"name": "Kernholz", "ader": "stuetzen", "text": "Deine Stützen splittern nicht mehr.", "mod": {"splittert_nie": true}},
	"staub": {"name": "Schwarze Schicht", "ader": "staub", "text": "Staub bleibt am Zugende auf der Hand.", "mod": {"staub_bleibt": true}},
	"risse2": {"name": "Feines Gehör", "ader": "risse", "text": "Dein erster Angriff in jedem Zug: 4 Risse auf das Ziel.", "haken": [["angriff", [["wenn", "angriff1", ["risse", 4]]]]]},
	"stuetzen2": {"name": "Lebendes Holz", "ader": "stuetzen", "text": "Was deine Stützen abfangen, trifft auch den Angreifer.", "mod": {"stuetze_schlaegt": true}},
	"staub2": {"name": "Tiefer Atem", "ader": "staub", "text": "Immer wenn du Staub ziehst: ziehe 1 Karte.", "haken": [["staub_gezogen", [["ziehen", 1]]]]},
	"glut": {"name": "Ruhige Hand", "ader": "glut", "text": "Weißglühende Karten verbrennen erst einen Zug später.", "mod": {"glut_laenger": 1}},
	"meiler": {"name": "Zwei Ernten", "ader": "meiler", "text": "Was aus dem Meiler kommt, kannst du zweimal spielen, bevor es verbraucht ist.", "mod": {"meiler_zweimal": true}},
	"rauch": {"name": "Stehende Luft", "ader": "rauch", "text": "Dein Rauch zieht nur noch um ein Viertel ab statt um die Hälfte.", "mod": {"rauch_haelt": true}},
	"glut2": {"name": "Offenes Feuer", "ader": "glut", "text": "Karten, die du zu Beginn deines Zuges ziehst, glimmen schon.", "mod": {"ziehen_glimmt": true}},
	"meiler2": {"name": "Schneller Brand", "ader": "meiler", "text": "Der Meiler ist 1 Zug früher fertig.", "mod": {"meiler_schnell": 1}},
	"rauch2": {"name": "Beißender Qualm", "ader": "rauch", "text": "Verbrennt eine Karte oder machst du Rauch: 3 Schaden an alle.", "haken": [["verbrannt", [["schaden_alle", 3]]], ["rauch", [["schaden_alle", 3]]]]},
}

## Relikt samt Patina. p = [Stufe 0 bis 3, gewaehlte Eigenheit 0 oder 1, -1 = noch keine]
static var _mit := {}
static func herz(id: String) -> bool: return HERZ.has(id) or TIEFEN_HERZ.has(id)
static func daten(id: String) -> Dictionary: return HERZ[id] if HERZ.has(id) else TIEFEN_HERZ[id] if TIEFEN_HERZ.has(id) else D[id]
static func gibt_es(id: String) -> bool: return D.has(id) or herz(id)
static func mit(id: String, p: Array, held := "marthe") -> Dictionary:
	if int(p[0]) <= 0 or herz(id): return daten(id)
	var kn := "%s%d%d%s" % [id, p[0], p[1], held]
	if not _mit.has(kn): _mit[kn] = Patina.reif(id, p[0], p[1], held)
	return _mit[kn]
