class_name Patina
## Relikte reifen, je mehr gewonnene Kaempfe sie mitmachen. Stufe 1: ihr Wert steigt. Stufe 2: die Spielerin waehlt eine von zwei
## Eigenheiten. Stufe 3: die Eigenheit wirkt doppelt.
const SCHWELLE := [5, 18, 50]
const STUFENNAME := ["blank", "angelaufen", "gereift", "alt wie der Berg"]
## Was sich auf Stufe 1 aendert. Fehlende Felder bleiben wie im Relikt.
const EINS := {
	"meissel": {"text": "Zu Kampfbeginn: 4 Risse auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 4]]]]},
	"stimmgabel": {"text": "Nach jedem Bruch: 8 Deckung.", "haken": [["bruch", [["deckung", 8]]]]},
	"lupe": {"text": "Schon je 2 Risse geben deinen Treffern +1 Schaden. Zu Kampfbeginn: 1 Riss auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 1]]]]},
	"bernstein": {"text": "Fällt ein Gegner, springen seine Risse auf einen anderen über. Du heilst dabei 1 Leben.", "haken": [["gegner_tot", [["heilen", 1]]]]},
	"fichte": {"text": "Zu Kampfbeginn: Stütze mit 8.", "haken": [["kampfstart", [["stuetze", 8]]]]},
	"eisenschuh": {"text": "Neue Stützen sind um 2 stärker. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"zollstock": {"text": "Platz für 6 Stützen statt 4. Im ersten Zug: Stütze mit 3.", "haken": [["erster_zug", [["stuetze", 3]]]]},
	"diele": {"text": "Verschwindet eine Stütze: 7 Schaden an alle.", "haken": [["stuetze_weg", [["schaden_alle", 7]]]]},
	"halstuch": {"text": "Beim ersten Staub, den du im Zug ziehst: ziehe 1 Karte. Im ersten Zug: 3 Deckung.", "haken": [["staub_gezogen", [["halstuch"]]], ["erster_zug", [["deckung", 3]]]]},
	"feuerstein": {"text": "Verpufft Staub, zählt 1 mehr. Dabei 2 Deckung.", "haken": [["verpufft", [["deckung", 2]]]]},
	"kanarienfeder": {"text": "Beginnst du den Zug mit 2 oder mehr Staub auf der Hand: 1 Licht. Im ersten Zug: 1 Staub auf die Hand.", "haken": [["gezogen", [["kanarie", 1]]], ["erster_zug", [["staub_hand", 1]]]]},
	"schaufel": {"text": "Zu Kampfbeginn: 1 Wucht, 3 Deckung, 2 Staub in den Ziehstapel.", "haken": [["kampfstart", [["wucht", 1], ["staub_zieh", 2]]], ["erster_zug", [["deckung", 3]]]]},
	"korb": {"text": "Heile nach jedem Kampf 5 Leben.", "lauf": {"heil_nach_kampf": 5}},
	"zweitlampe": {"text": "Im ersten Zug: 1 Licht und 3 Deckung.", "haken": [["erster_zug", [["licht", 1], ["deckung", 3]]]]},
	"sohlen": {"text": "Im ersten Zug: 12 Deckung.", "haken": [["erster_zug", [["deckung", 12]]]]},
	"lohnbeutel": {"text": "Ein Drittel mehr Lohn.", "lauf": {"lohn_p": 33}},
	"pfeife": {"text": "Im ersten Zug: ziehe 2 Karten mehr und 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"schleifstein": {"text": "Jeder fünfte Angriff eines Kampfes: 13 Schaden extra.", "haken": [["angriff", [["schleifstein", 5, 13]]]]},
	"filzhut": {"text": "Der erste Treffer jedes Kampfes kostet höchstens 4 Leben.", "mod": {"erster_treffer": 4}},
	"hering": {"text": "Beim Fund: 13 Leben mehr, auch im Höchstwert.", "lauf": {"max": 13}},
	"knochenwuerfel": {"text": "Nach Kämpfen eine Karte mehr zur Auswahl und 3 Lohn.", "lauf": {"auswahl": 1, "lohn_nach_kampf": 3}},
	"taschenuhr": {"text": "In jedem dritten Zug: 1 Licht. Im ersten Zug: 3 Deckung.", "haken": [["zugstart", [["jeder_dritte", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"oelkanne": {"text": "Jede Karte, die 0 kostet, gibt 4 Deckung.", "haken": [["gratis", [["deckung", 4]]]]},
	"handschuh": {"text": "Die Brusttasche fasst eine Karte mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"echolot": {"text": "Nach jedem Bruch: 3 Risse auf alle Gegner.", "haken": [["bruch", [["risse_alle", 3]]]]},
	"diamantspitze": {"text": "Jeder Bruch macht 1 Schaden je Riss mehr. Zu Kampfbeginn: 1 Riss auf alle Gegner.", "haken": [["kampfstart", [["risse_alle", 1]]]]},
	"wuenschelrute": {"text": "In jedem dritten Zug: 7 Risse auf alle Gegner.", "haken": [["zugstart", [["zug_je", 3, ["risse_alle", 7]]]]]},
	"kittmesser": {"text": "Löst ein Bruch mindestens 7 Risse aus: 1 Licht.", "haken": [["bruch", [["ab", 7, ["licht", 1]]]]]},
	"wasserwaage": {"text": "Stehen am Zugende 3 Stützen: 7 Deckung.", "haken": [["zugende", [["wenn", "drei_stuetzen", ["deckung", 7]]]]]},
	"harztopf": {"text": "In jedem dritten Zug: alle Stützen +7.", "haken": [["zugstart", [["zug_je", 3, ["staerke", 7]]]]]},
	"bleistift": {"text": "Zu Beginn deines Zuges: deine schwächste Stütze +3.", "haken": [["zugstart", [["staerke_schwaechste", 3]]]]},
	"nagelbrett": {"text": "Wer eine deiner Stützen trifft, nimmt 7 Schaden.", "haken": [["stuetze_getroffen", [["schade", 7]]]]},
	"blasrohr": {"text": "Immer wenn du Staub ziehst: 4 Schaden an einem zufälligen Gegner.", "haken": [["staub_gezogen", [["spaene", 4]]]]},
	"russbrille": {"text": "Verpuffen mindestens 3 Staub auf einmal: ziehe 2 Karten, 3 Deckung.", "haken": [["verpufft", [["ab", 3, ["ziehen", 2]], ["ab", 3, ["deckung", 3]]]]]},
	"goldsieb": {"text": "Je verpufftem Staub: 3 Deckung.", "haken": [["verpufft", [["filter", 3]]]]},
	"zunderdose": {"text": "In jedem dritten Zug: 2 Staub auf die Hand und 1 Licht. Im ersten Zug: 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["staub_hand", 2]], ["zug_je", 3, ["licht", 1]]]], ["erster_zug", [["deckung", 3]]]]},
	"grubenfahne": {"text": "Gegen Brocken und Wächter: 3 Wucht.", "haken": [["kampfstart", [["wenn", "gross", ["wucht", 3]]]]]},
	"hufeisen": {"text": "Zu Kampfbeginn: Alle Gegner sind 3-mal mürbe.", "haken": [["kampfstart", [["g_muerbe", 3]]]]},
	"spiegel": {"text": "Zu Kampfbeginn: Alle Gegner sind einmal geblendet. Im ersten Zug: 3 Deckung.", "haken": [["kampfstart", [["g_blendung", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"wecker": {"text": "Im zweiten Zug: 1 Licht, ziehe 2 Karten mehr.", "haken": [["zugstart", [["zug_genau", 2, ["licht", 1]], ["zug_genau", 2, ["ziehen", 2]]]]]},
	"sanduhr": {"text": "Im vierten Zug: 3 Wucht.", "haken": [["zugstart", [["zug_genau", 4, ["wucht", 3]]]]]},
	"taschenmesser": {"text": "Dein erster Angriff in jedem Zug: 4 Schaden extra.", "haken": [["angriff", [["wenn", "angriff1", ["schade", 4]]]]]},
	"spieluhr": {"text": "Jede achte Karte eines Kampfes gibt 1 Licht.", "haken": [["karte", [["je", 8, ["licht", 1]]]]]},
	"schnuersenkel": {"text": "Nach der fünften Karte eines Zuges: ziehe 1 Karte, 2 Deckung.", "haken": [["karte_zug", [["genau", 5, ["ziehen", 1]], ["genau", 5, ["deckung", 2]]]]]},
	"fingerhut": {"text": "Jeder vierte Handgriff eines Kampfes: 8 Deckung.", "haken": [["handgriff", [["je", 4, ["deckung", 8]]]]]},
	"glocke": {"text": "Nach jedem siebten Angriff eines Kampfes wirkt der nächste zweimal.", "haken": [["angriff", [["je", 7, ["echo", 1]]]]]},
	"kohlestift": {"text": "Jede Karte, die 2 oder mehr kostet, gibt 5 Deckung.", "haken": [["teuer", [["deckung", 5]]]]},
	"notizbuch": {"text": "Spielst du eine Schicht: ziehe 1 Karte, 3 Deckung.", "haken": [["schicht_gespielt", [["ziehen", 1], ["deckung", 3]]]]},
	"zigarrenkiste": {"text": "Verbraucht sich eine einmalige Karte: 7 Deckung.", "haken": [["verbraucht", [["deckung", 7]]]]},
	"kartenspiel": {"text": "Mischst du die Ablage neu: 9 Deckung.", "haken": [["gemischt", [["deckung", 9]]]]},
	"schutzbrief": {"text": "Kostet dich ein Hieb Leben: 5 Deckung.", "haken": [["verletzt", [["deckung", 5]]]]},
	"stacheldraht": {"text": "Wer dich angreift, nimmt je Hieb 3 Schaden.", "haken": [["angegriffen", [["schade", 3]]]]},
	"stoffpuppe": {"text": "Fällt ein Gegner: 1 Licht, ziehe 1 Karte, 3 Deckung.", "haken": [["gegner_tot", [["licht", 1], ["ziehen", 1], ["deckung", 3]]]]},
	"steppdecke": {"text": "Beginnst du den Zug mit höchstens halbem Leben: 7 Deckung.", "haken": [["zugstart", [["wenn", "halb", ["deckung", 7]]]]]},
	"murmel": {"text": "Endet dein Zug mit leerer Hand: 3 Deckung, und ziehe im nächsten 1 Karte mehr.", "haken": [["zugende", [["wenn", "leere_hand", ["morgen", 0, 1]], ["wenn", "leere_hand", ["deckung", 3]]]]]},
	"laternenglas": {"text": "Bleibt am Zugende Licht übrig: 7 Deckung.", "haken": [["zugende", [["wenn", "licht_uebrig", ["deckung", 7]]]]]},
	"waermflasche": {"text": "Klamme Finger und Frost machen dir nichts aus. Im ersten Zug: 4 Deckung.", "haken": [["erster_zug", [["deckung", 4]]]]},
	"besen": {"text": "Ziehst du Schutt, verschwindet er, und du ziehst eine Karte nach. Im ersten Zug: 4 Deckung.", "haken": [["erster_zug", [["deckung", 4]]]]},
	"steckbrief": {"text": "Brocken haben ein Fünftel weniger Leben.", "mod": {"brocken_leben": -20}},
	"kompass": {"text": "Jede unbeleuchtete Strecke: 26 Lohn.", "lauf": {"dunkel_lohn": 26}},
	"wanderstab": {"text": "Im Nachtlager heilst du 13 Leben mehr.", "lauf": {"rast_plus": 13}},
	"blechschwein": {"text": "Beim Fund: 170 Lohn.", "lauf": {"lohn_jetzt": 170}},
	"visitenkarte": {"text": "Beim Trödler ist alles ein Viertel billiger.", "lauf": {"preis_p": -25}},
	"feile": {"text": "Beim Fund: Schärfe 4 zufällige Karten.", "lauf": {"schaerfe_jetzt": 4}},
	"goldzahn": {"text": "Nach jedem Kampf: 9 Lohn mehr.", "lauf": {"lohn_nach_kampf": 9}},
	"schwarzbrot": {"text": "Beim Fund: 8 höchstes Leben mehr, und du heilst 25.", "lauf": {"max": 8, "heile_jetzt": 25}},
	"gluecksgroschen": {"text": "Bei jedem Fund am Weg: 20 Lohn, und du heilst 4 Leben.", "lauf": {"fund_lohn": 20, "fund_heil": 4}},
	"guertel": {"text": "Am Gürtel ist Platz für 2 Tränke mehr. Beim Fund: 2 Tränke.", "lauf": {"guertel": 2, "trank_jetzt": 2}},
	"destille": {"text": "Nach Kämpfen findest du sehr viel öfter einen Trank.", "lauf": {"trank_p": 40}},
	"messbecher": {"text": "Tränke wirken um zwei Drittel stärker.", "mod": {"trank_mehr": 67}},
	"korkenzieher": {"text": "Trinkst du einen Trank: 8 Deckung, ziehe 1 Karte.", "haken": [["trank", [["deckung", 8], ["ziehen", 1]]]]},
	"feldflasche": {"text": "Trinkst du einen Trank: heile 5 Leben.", "haken": [["trank", [["heilen", 5]]]]},
	"fernrohr": {"text": "Zu Beginn deines Zuges: Vorausschau 3.", "haken": [["zugstart", [["vorausschau", 3]]]]},
	"sieb": {"text": "Für jede Karte, die du bei der Vorausschau ablegst: 4 Schaden an alle.", "haken": [["aussortiert", [["je_staub_schaden", 4]]]]},
	"grubenbuch": {"text": "Beim Entdecken hast du 2 Karten mehr zur Wahl.", "mod": {"entdecken_mehr": 2}},
	"kesselstein": {"text": "Verbrauchst du eine Karte: 5 Deckung.", "haken": [["verbraucht", [["deckung", 5]]]]},
	"talisman": {"text": "Wehrt die nächsten 3 Flüche ab.", "lauf": {"fluch_schutz": 3}},
	"aschenbecher": {"text": "Ziehst du einen Fluch oder Schutt: 1 Wucht und 2 Deckung.", "haken": [["last_gezogen", [["wucht", 1], ["deckung", 2]]]]},
	"schwarze_kohle": {"text": "Flüche lassen sich für 1 Licht spielen: 8 Deckung, dann sind sie für diesen Kampf verbraucht. Im ersten Zug: 4 Deckung.", "haken": [["erster_zug", [["deckung", 4]]]]},
	"schlagwetter_zeiger": {"text": "Der erste Brocken jeder Sohle hat ein Viertel weniger Leben.", "lauf": {"erster_brocken": 25}},
	"streichholz": {"text": "Beim Fund: Es steckt an deinem Gürtel und beendet einen Kampf. Nur gegen Wächter hilft es nicht. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"loch_tasche": {"text": "Vor jedem Kampf auf dem Plan liegt ein Trank darin. Nach jedem Kampf: 3 Lohn weniger.", "lauf": {"trank_vor_kampf": 1, "lohn_nach_kampf": -3}},
	"topflappen": {"text": "Zu Beginn deines Zuges: Deine kälteste Handkarte wird 1 Stufe heißer. Im ersten Zug: 3 Deckung.", "haken": [["gezogen", [["fache_heisseste", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"wetzstahl": {"text": "Spielst du eine weißglühende Karte: 5 Deckung.", "haken": [["weiss_gespielt", [["deckung", 5]]]]},
	"schmiedehammer": {"text": "Spielst du eine weißglühende Karte gegen einen Gegner: 8 Schaden extra.", "haken": [["weiss_gespielt", [["schade", 8]]]]},
	"zunderschachtel": {"text": "Spielst du eine weißglühende Karte: 4 Schaden an alle.", "haken": [["weiss_gespielt", [["schaden_alle", 4]]]]},
	"wachskerze": {"text": "Jede dritte weißglühende Karte eines Kampfes gibt 1 Licht und 3 Deckung.", "haken": [["weiss_gespielt", [["je", 3, ["licht", 1]], ["je", 3, ["deckung", 3]]]]]},
	"ofenkachel": {"text": "Hast du am Zugende 3 heiße Handkarten: 7 Deckung.", "haken": [["zugende", [["wenn", "drei_heiss", ["deckung", 7]]]]]},
	"kupferkessel": {"text": "Deine Handkarten im ersten Zug glimmen schon. Dazu 4 Deckung.", "haken": [["erste_hand", [["fache_alle", 1], ["deckung", 4]]]]},
	"glutschale": {"text": "In jedem dritten Zug: Alle Handkarten werden 1 Stufe heißer, 3 Deckung.", "haken": [["gezogen", [["zug_je", 3, ["fache_alle", 1]], ["zug_je", 3, ["deckung", 3]]]]]},
	"spaten": {"text": "Im ersten Zug: Die oberste Karte deines Ziehstapels kommt in den Meiler. 3 Deckung.", "haken": [["erster_zug", [["nachtwache", 1], ["deckung", 3]]]]},
	"holzkiepe": {"text": "In den Meiler passt 1 Karte mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"moospolster": {"text": "Kommt eine Karte in den Meiler: 4 Deckung.", "haken": [["eingelegt", [["deckung", 4]]]]},
	"koehlerglocke": {"text": "Kommt eine Karte aus dem Meiler: 7 Schaden an alle.", "haken": [["meiler_fertig", [["schaden_alle", 7]]]]},
	"kohlenkorb": {"text": "Kommt eine Karte aus dem Meiler: 5 Deckung.", "haken": [["meiler_fertig", [["deckung", 5]]]]},
	"kiefernzapfen": {"text": "Jede dritte Karte, die aus dem Meiler kommt, gibt 1 Licht und 3 Deckung.", "haken": [["meiler_fertig", [["je", 3, ["licht", 1]], ["je", 3, ["deckung", 3]]]]]},
	"windrad": {"text": "In jedem dritten Zug: Alles im Meiler ist 1 Zug früher fertig, 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["luftloch", 1]], ["zug_je", 3, ["deckung", 3]]]]]},
	"strohballen": {"text": "Liegen am Zugende 3 Karten im Meiler: 7 Deckung.", "haken": [["zugende", [["wenn", "drei_meiler", ["deckung", 7]]]]]},
	"raeucheraal": {"text": "Zu Kampfbeginn: 7 Rauch.", "haken": [["erster_zug", [["rauch", 7]]]]},
	"nasser_lappen": {"text": "Hast du am Zugende 4 Rauch: 5 Deckung.", "haken": [["zugende", [["wenn", "rauch4", ["deckung", 5]]]]]},
	"russkruste": {"text": "Jede verbrannte Karte gibt 1 Rauch mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"kaminbesen": {"text": "Räumst du mindestens 4 Rauch auf einmal weg: ziehe 2 Karten, 3 Deckung.", "haken": [["rauch_weg", [["ab", 4, ["ziehen", 2]], ["ab", 4, ["deckung", 3]]]]]},
	"schnupftabak": {"text": "Beginnst du den Zug mit mindestens 4 Rauch: 1 Licht, 2 Deckung.", "haken": [["zugstart", [["wenn", "rauch4", ["licht", 1]], ["wenn", "rauch4", ["deckung", 2]]]]]},
	"fliegengitter": {"text": "Du siehst auch durch dichten Rauch, was Gegner vorhaben. Zu Kampfbeginn: 5 Rauch.", "haken": [["erster_zug", [["rauch", 5]]]]},
	"aschekasten": {"text": "Für jede zweite verbrannte Karte: Ziehe im nächsten Zug 1 Karte mehr. Dazu 3 Deckung.", "haken": [["verbrannt", [["je", 2, ["morgen", 0, 1]], ["je", 2, ["deckung", 3]]]]]},
	"zunderschwamm": {"text": "Verbrennt eine deiner Karten: 6 Schaden an alle.", "haken": [["verbrannt", [["schaden_alle", 6]]]]},
	"rechenschieber": {"text": "Punktlandung: 5 Deckung.", "haken": [["landung", [["deckung", 5]]]]},
	"stechzirkel": {"text": "Die erste Punktlandung jedes Kampfes: ziehe 2 Karten, 4 Deckung.", "haken": [["landung", [["genau", 1, ["ziehen", 2]], ["genau", 1, ["deckung", 4]]]]]},
	"abakus": {"text": "Jede dritte Punktlandung eines Kampfes: Im nächsten Zug 1 Karte mehr und Soll +4. Dazu 4 Deckung.", "haken": [["landung", [["je", 3, ["morgen", 1, 1]], ["je", 3, ["deckung", 4]]]]]},
	"briefwaage": {"text": "Punktlandung: 8 Schaden an einem zufälligen Gegner.", "haken": [["landung", [["spaene", 8]]]]},
	"schieblehre": {"text": "In jedem Zug Soll +1. Im ersten Zug: 3 Deckung.", "haken": [["zugstart", [["soll", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"zaehlsteine": {"text": "Fehlen dir am Zugende 1 oder 2 bis zum Soll: 8 Deckung.", "haken": [["zugende", [["knapp", 2, ["deckung", 8]]]]]},
	"karoheft": {"text": "In jedem dritten Zug: Soll +5, 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["soll", 5]], ["zug_je", 3, ["deckung", 3]]]]]},
	"radiergummi": {"text": "Deine erste Karte im Kampf ist auf jeden Fall eine Punktlandung. Dazu 3 Deckung.", "haken": [["erster_zug", [["sicher", 1], ["deckung", 3]]]]},
	"senkblei": {"text": "Vor dem ersten Zug: Peilung 5. 3 Deckung.", "haken": [["erster_zug", [["peilung", 5], ["deckung", 3]]]]},
	"leselupe": {"text": "Ziehst du eine offene Karte: 1 Deckung. Im ersten Zug: 4 Deckung.", "haken": [["offen_gezogen", [["deckung", 1]]], ["erster_zug", [["deckung", 4]]]]},
	"stativ": {"text": "Zu Beginn deines Zuges: Peilung 3.", "haken": [["zugstart", [["peilung", 3]]]]},
	"blaue_kreide": {"text": "Peilst du: 5 Schaden an einem zufälligen Gegner.", "haken": [["gepeilt", [["spaene", 5]]]]},
	"brillenetui": {"text": "Peilst du: 4 Deckung.", "haken": [["gepeilt", [["deckung", 4]]]]},
	"kartenrolle": {"text": "Peilst du mindestens 5 weit: ziehe 1 Karte, 2 Deckung.", "haken": [["gepeilt", [["ab", 5, ["ziehen", 1]], ["ab", 5, ["deckung", 2]]]]]},
	"windrose": {"text": "In jedem dritten Zug: Peilung 4, und du ziehst 1 Karte mehr. Dazu 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["peilung", 4]], ["zug_je", 3, ["deckung", 3]]]], ["gezogen", [["zug_je", 3, ["ziehen", 1]]]]]},
	"leuchtziffern": {"text": "Liegt am Zugende eine Karte offen auf dem Ziehstapel: 5 Deckung.", "haken": [["zugende", [["wenn_offen", ["deckung", 5]]]]]},
	"hammerstiel": {"text": "Zu Kampfbeginn: Jeder Gegner bekommt 1 Festpunkt. 3 Deckung.", "haken": [["kampfstart", [["fest_alle", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"schnurrolle": {"text": "Bekommt ein Gegner Festpunkte: 4 Deckung.", "haken": [["festpunkt", [["deckung", 4]]]]},
	"eisenstifte": {"text": "Auf jeden Gegner passen 2 Festpunkte mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"spannschloss": {"text": "Jeder Festpunkt gibt 5 % mehr Schaden weiter. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"fluchtstab": {"text": "Dein erster Angriff in jedem Zug: 1 Festpunkt auf das Ziel, 1 Deckung.", "haken": [["angriff", [["wenn", "angriff1", ["fest", 1]], ["wenn", "angriff1", ["deckung", 1]]]]]},
	"grenzbuch": {"text": "Am Zugende: 5 Schaden an jedem markierten Gegner.", "haken": [["zugende", [["marken_schaden", 5]]]]},
	"glockendraht": {"text": "Bekommt ein Gegner Festpunkte: 5 Schaden an ihm.", "haken": [["festpunkt", [["schade", 5]]]]},
	"messmarke": {"text": "Fällt ein Gegner: Alle anderen bekommen 2 Festpunkte. 3 Deckung.", "haken": [["gegner_tot", [["fest_alle", 2], ["deckung", 3]]]]},
	"nistkasten": {"text": "Zu Kampfbeginn: 1 Vogel mehr mit Kraft 2.", "haken": [["kampfstart", [["vogel", 1, 2]]]]},
	"hirsekolben": {"text": "Zu Kampfbeginn: Dein schwächster Vogel bekommt +3 Kraft.", "haken": [["kampfstart", [["futter", 3]]]]},
	"sepiaschale": {"text": "Jeder Pick macht 1 Schaden mehr. Im ersten Zug: 3 Deckung.", "haken": [["erster_zug", [["deckung", 3]]]]},
	"eierkarton": {"text": "In jedem dritten Zug: 1 neuer Vogel mit Kraft 2.", "haken": [["zugstart", [["zug_je", 3, ["vogel", 1, 2]]]]]},
	"daunenkissen": {"text": "Sitzen am Zugende 3 Vögel auf Pirmin: 7 Deckung.", "haken": [["zugende", [["auf_pirmin", 3, ["deckung", 7]]]]]},
	"beringungszange": {"text": "Kommt ein neuer Vogel dazu: 6 Deckung.", "haken": [["neuer_vogel", [["deckung", 6]]]]},
	"vogelkralle": {"text": "Fällt ein Gegner: Dein schwächster Vogel bekommt +1 Kraft. 3 Deckung.", "haken": [["gegner_tot", [["futter", 1], ["deckung", 3]]]]},
	"spiegelchen": {"text": "Jeder achte Pick eines Kampfes: 8 Schaden an alle.", "haken": [["gepickt", [["je", 8, ["schaden_alle", 8]]]]]},
	"blechpfeife": {"text": "Im ersten Zug: 3 Flüge mehr.", "haken": [["erster_zug", [["lockruf", 3]]]]},
	"lockfeder": {"text": "Jedes Umsetzen: 1 Deckung. Im ersten Zug: 3 Deckung.", "haken": [["umgesetzt", [["deckung", 1]]], ["erster_zug", [["deckung", 3]]]]},
	"windfahne": {"text": "In jedem dritten Zug: 3 Flüge mehr und 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["lockruf", 3]], ["zug_je", 3, ["deckung", 3]]]]]},
	"gummiring": {"text": "Jedes dritte Umsetzen eines Kampfes: 8 Schaden an einem zufälligen Gegner.", "haken": [["umgesetzt", [["je", 3, ["spaene", 8]]]]]},
	"landekreuz": {"text": "Setzt sich ein Vogel auf einen Gegner: 3 Schaden an ihm.", "haken": [["gelandet", [["schade", 3]]]]},
	"zugseil": {"text": "Jedes sechste Umsetzen eines Kampfes: 1 Licht und 3 Deckung.", "haken": [["umgesetzt", [["je", 6, ["licht", 1]], ["je", 6, ["deckung", 3]]]]]},
	"notenblatt": {"text": "Beim dritten Umsetzen eines Zuges: 2 Deckung, ziehe 1 Karte.", "haken": [["umgesetzt_zug", [["genau", 3, ["deckung", 2]], ["genau", 3, ["ziehen", 1]]]]]},
	"wetterhahn": {"text": "Bleibt am Zugende ein Flug übrig: 5 Deckung.", "haken": [["zugende", [["flug_uebrig", ["deckung", 5]]]]]},
	"samtdecke": {"text": "Zu Kampfbeginn sitzt dein stärkster Vogel schon im Käfig und hat +3 Kraft.", "haken": [["kampfstart", [["frueh_rein", "stark", 3]]]]},
	"futternapf": {"text": "In jedem dritten Zug: Vögel im Käfig bekommen +2 Kraft, und du 3 Deckung.", "haken": [["zugstart", [["zug_je", 3, ["reife", 2]], ["zug_je", 3, ["deckung", 3]]]]]},
	"tuerglocke": {"text": "Geht der Käfig auf: 6 Schaden an alle.", "haken": [["kaefig_auf", [["schaden_alle", 6]]]]},
	"vorhaengeschloss": {"text": "Fliegt ein Vogel in den Käfig: 4 Deckung.", "haken": [["eingesperrt", [["deckung", 4]]]]},
	"zeitungspapier": {"text": "Sitzen am Zugende 3 Vögel im Käfig: 7 Deckung.", "haken": [["zugende", [["kaefig_voll", 3, ["deckung", 7]]]]]},
	"schaukel": {"text": "Sitzt am Zugende ein Vogel im Käfig: 5 Schaden an einem zufälligen Gegner.", "haken": [["zugende", [["kaefig_voll", 1, ["spaene", 5]]]]]},
	"leiterchen": {"text": "Kommen mindestens 3 Vögel zugleich aus dem Käfig: 1 Licht, ziehe 1 Karte. Im ersten Zug: 3 Deckung.", "haken": [["kaefig_auf", [["ab", 3, ["licht", 1]], ["ab", 3, ["ziehen", 1]]]], ["erster_zug", [["deckung", 3]]]]},
	"zweiter_boden": {"text": "Im Käfig ist Platz für 2 mehr. Vögel darin wachsen in jedem zweiten Zug um 1 mehr.", "haken": [["zugstart", [["zug_je", 2, ["reife", 1]]]]]},
}
## Eigenheiten: N steht fuer den Wert (-N fuer negativ), auf Stufe 3 verdoppelt er sich
const EIGEN := {
	# --- Universell: Kampf, Tempo, Spielstil ---
	"warm": {"name": "Handwarm", "text": "Im ersten Zug: {n} Deckung.", "n": 2, "haken": [["erster_zug", [["deckung", "N"]]]]},
	"scharf": {"name": "Scharf", "text": "Dein erster Angriff im Kampf: {n} Schaden extra.", "n": 2, "haken": [["angriff", [["erster_schaden", "N"]]]]},
	"zaeh": {"name": "Zäh", "text": "Endet dein Zug ohne Deckung: {n} Deckung.", "n": 2, "haken": [["zugende", [["nackt", "N"]]]]},
	"klingend": {"name": "Klingend", "text": "Nach jedem Kampf: {n} Lohn mehr.", "n": 4, "lauf": {"lohn_nach_kampf": "N"}},
	"lebendig": {"name": "Lebendig", "text": "Nach jedem Kampf: heile {n} Leben.", "n": 1, "lauf": {"heil_nach_kampf": "N"}},
	"hungrig": {"name": "Hungrig", "text": "Fällt ein Gegner: heile {n} Leben.", "n": 1, "haken": [["gegner_tot", [["heilen", "N"]]]]},
	"durstig": {"name": "Durstig", "text": "Trinkst du einen Trank: {n} Deckung.", "n": 3, "haken": [["trank", [["deckung", "N"]]]]},
	"schwer": {"name": "Erzschwer", "text": "{n} Erz mehr von Brocken und Wächtern.", "n": 3, "lauf": {"erz_brocken": "N"}},
	"wach": {"name": "Wachsam", "text": "Vor dem ersten Zug: Vorausschau {n}.", "n": 2, "haken": [["erster_zug", [["vorausschau", "N"]]]]},
	"blendend": {"name": "Blendend", "text": "Zu Kampfbeginn: Der stärkste Gegner ist {n}-mal geblendet.", "n": 1, "haken": [["kampfstart", [["blendung_stark", "N"]]]]},
	"morsch": {"name": "Brüchig", "text": "Dein erster Angriff im Kampf: Das Ziel wird {n}-mal mürbe.", "n": 1, "haken": [["angriff", [["erster_muerbe", "N"]]]]},
	"stachelig": {"name": "Stachelig", "text": "Wer dich angreift, nimmt je Hieb {n} Schaden.", "n": 1, "haken": [["angegriffen", [["schade", "N"]]]]},
	"tief": {"name": "Tiefgründig", "text": "Spielst du eine Schicht: {n} Deckung.", "n": 2, "haken": [["schicht_gespielt", [["deckung", "N"]]]]},
	"fluechtig": {"name": "Flüchtig", "text": "Verbraucht sich eine einmalige Karte: {n} Schaden an einem zufälligen Gegner.", "n": 3, "haken": [["verbraucht", [["spaene", "N"]]]]},
	"sparsam": {"name": "Sparsam", "text": "Jede Karte, die 0 kostet: {n} Schaden an einem zufälligen Gegner.", "n": 2, "haken": [["gratis", [["spaene", "N"]]]]},
	"wuchtig": {"name": "Wuchtig", "text": "Jede Karte, die 2 oder mehr kostet: {n} Deckung.", "n": 2, "haken": [["teuer", [["deckung", "N"]]]]},
	"taktvoll": {"name": "Im Takt", "text": "In jedem dritten Zug: {n} Deckung.", "n": 3, "haken": [["zugstart", [["zug_je", 3, ["deckung", "N"]]]]]},
	"beharrlich": {"name": "Beharrlich", "text": "Im vierten Zug: {n} Wucht.", "n": 1, "haken": [["zugstart", [["zug_genau", 4, ["wucht", "N"]]]]]},
	"flink": {"name": "Flink", "text": "Im ersten Zug: ziehe 1 Karte mehr und {n} Deckung.", "n": 1, "mod": {"start_ziehen": 1}, "haken": [["erster_zug", [["deckung", "N"]]]]},
	"leer": {"name": "Ausgeräumt", "text": "Endet dein Zug mit leerer Hand: {n} Deckung.", "n": 3, "haken": [["zugende", [["wenn", "leere_hand", ["deckung", "N"]]]]]},
	"hell": {"name": "Überschuss", "text": "Bleibt am Zugende Licht übrig: {n} Schaden an alle.", "n": 2, "haken": [["zugende", [["wenn", "licht_uebrig", ["schaden_alle", "N"]]]]]},
	"trotzig": {"name": "Trotzig", "text": "Beginnst du den Zug mit höchstens halbem Leben: {n} Deckung.", "n": 3, "haken": [["zugstart", [["wenn", "halb", ["deckung", "N"]]]]]},
	"gastlich": {"name": "Gastlich", "text": "Im Nachtlager heilst du {n} Leben mehr.", "n": 4, "lauf": {"rast_plus": "N"}},
	"feilschend": {"name": "Feilschend", "text": "Beim Trödler ist alles {n} % billiger.", "n": 5, "lauf": {"preis_p": "-N"}},
	"neugierig": {"name": "Neugierig", "text": "Bei jedem Fund am Weg: {n} Lohn.", "n": 8, "lauf": {"fund_lohn": "N"}},
	"dunkel": {"name": "Schattengänger", "text": "Jede unbeleuchtete Strecke: {n} Lohn.", "n": 10, "lauf": {"dunkel_lohn": "N"}},
	# --- Kantig (kleiner Preis fuer staerkeren Vorteil) ---
	"gierig": {"name": "Gierig", "text": "Nach jedem Kampf: {n} Lohn mehr. Beim Trödler ist alles 5 % teurer.", "n": 9, "lauf": {"lohn_nach_kampf": "N", "preis_p": 5}},
	"hastig": {"name": "Hastig", "text": "Im ersten Zug: {n} Wucht nur für diesen Zug. Kostet zu Kampfbeginn 2 Leben.", "n": 2, "haken": [["erster_zug", [["wucht_zug", "N"]]], ["kampfstart", [["aderlass", 2]]]]},
	"eigensinnig": {"name": "Eigensinnig", "text": "Im ersten Zug: {n} Schaden an alle. Dafür 1 Schutt in die Ablage.", "n": 4, "haken": [["erster_zug", [["schaden_alle", "N"]]], ["kampfstart", [["schutt_ablage", 1]]]]},
	"blutig": {"name": "Blutig", "text": "Fällt ein Gegner: {n} Deckung. Kostet zu Kampfbeginn 1 Leben.", "n": 4, "haken": [["gegner_tot", [["deckung", "N"]]], ["kampfstart", [["aderlass", 1]]]]},
	"ueberladen": {"name": "Überladen", "text": "Beim ersten Treffer, der dich Leben kostet: {n} Schaden zurück. Zu Kampfbeginn 1 Schutt in die Ablage.", "n": 4, "haken": [["verletzt", [["erster_gegen", "N"]]], ["kampfstart", [["schutt_ablage", 1]]]]},
	"waghalsig": {"name": "Waghalsig", "text": "Gegen Brocken und Wächter: {n} Wucht. Im Nachtlager heilst du 3 Leben weniger.", "n": 1, "haken": [["kampfstart", [["wenn", "gross", ["wucht", "N"]]]]], "lauf": {"rast_plus": -3}},
	# --- Figuren-Eigenheiten (3 je Figur) ---
	"spitz": {"name": "Spitz", "text": "Dein erster Angriff im Kampf: {n} Risse auf das Ziel.", "n": 1, "haken": [["angriff", [["erster_risse", "N"]]]]},
	"harzig": {"name": "Harzig", "text": "Im ersten Zug: Stütze mit {n}.", "n": 2, "haken": [["erster_zug", [["stuetze", "N"]]]]},
	"russig": {"name": "Rußig", "text": "Verpufft Staub: {n} Deckung.", "n": 2, "haken": [["verpufft", [["deckung", "N"]]]]},
	"glimmend": {"name": "Glimmend", "text": "Im ersten Zug: Deine kälteste Handkarte wird {n} heißer.", "n": 1, "haken": [["erste_hand", [["fache_heisseste", "N"]]]]},
	"qualmend": {"name": "Qualmend", "text": "Im ersten Zug: {n} Rauch.", "n": 2, "haken": [["erster_zug", [["rauch", "N"]]]]},
	"geschichtet": {"name": "Geschichtet", "text": "Kommt eine Karte aus dem Meiler: {n} Deckung.", "n": 2, "haken": [["meiler_fertig", [["deckung", "N"]]]]},
	"weitsichtig": {"name": "Weitsichtig", "text": "Vor dem ersten Zug: Peilung {n}.", "n": 2, "haken": [["erster_zug", [["peilung", "N"]]]]},
	"nagelfest": {"name": "Nagelfest", "text": "Dein erster Angriff im Kampf: {n} Festpunkt auf das Ziel.", "n": 1, "haken": [["angriff", [["erster_fest", "N"]]]]},
	"genau": {"name": "Punktgenau", "text": "Punktlandung: {n} Schaden an einem zufälligen Gegner.", "n": 2, "haken": [["landung", [["spaene", "N"]]]]},
	"zahm": {"name": "Zahm", "text": "Zu Kampfbeginn: Dein schwächster Vogel bekommt +{n} Kraft.", "n": 1, "haken": [["kampfstart", [["futter", "N"]]]]},
	"gefiedert": {"name": "Gefiedert", "text": "Im ersten Zug: {n} Flug mehr.", "n": 1, "haken": [["erster_zug", [["lockruf", "N"]]]]},
	"nestwarm": {"name": "Nestwarm", "text": "Fliegt ein Vogel in den Käfig: {n} Deckung.", "n": 2, "haken": [["eingesperrt", [["deckung", "N"]]]]},
}
## Relikte fuer alle koennen Eigenheiten haben, die nur Marthe nuetzen. Andere Figuren lesen dort ihre eigenen
const ERSATZ := {
	"jost": {"spitz": "glimmend", "harzig": "geschichtet", "russig": "qualmend"},
	"hedwig": {"spitz": "nagelfest", "harzig": "genau", "russig": "weitsichtig"},
	"pirmin": {"spitz": "zahm", "harzig": "nestwarm", "russig": "gefiedert"},
}
static func eigen_von(id: String, wahl: int, held: String) -> String: var q: String = ZWEI[id][wahl]; return ERSATZ.get(held, {}).get(q, q)
const ZWEI := {
	# --- Risse ---
	"meissel": ["spitz", "morsch"], "stimmgabel": ["taktvoll", "spitz"], "lupe": ["wach", "spitz"], "bernstein": ["blutig", "spitz"],
	"echolot": ["hell", "spitz"], "diamantspitze": ["hastig", "schwer"], "wuenschelrute": ["neugierig", "spitz"], "kittmesser": ["sparsam", "morsch"],
	# --- Stuetzen ---
	"fichte": ["harzig", "tief"], "eisenschuh": ["stachelig", "harzig"], "zollstock": ["taktvoll", "schwer"], "diele": ["eigensinnig", "harzig"],
	"wasserwaage": ["harzig", "tief"], "harztopf": ["harzig", "gastlich"], "bleistift": ["wach", "harzig"], "nagelbrett": ["stachelig", "ueberladen"],
	# --- Staub ---
	"halstuch": ["flink", "russig"], "feuerstein": ["eigensinnig", "russig"], "kanarienfeder": ["hell", "flink"], "schaufel": ["wuchtig", "russig"],
	"blasrohr": ["sparsam", "russig"], "russbrille": ["blendend", "russig"], "goldsieb": ["feilschend", "russig"], "zunderdose": ["fluechtig", "russig"],
	# --- Allgemein ---
	"korb": ["lebendig", "gastlich"], "zweitlampe": ["blendend", "hell"], "sohlen": ["zaeh", "warm"], "lohnbeutel": ["gierig", "feilschend"],
	"pfeife": ["flink", "spitz"], "schleifstein": ["hastig", "morsch"], "filzhut": ["trotzig", "ueberladen"], "hering": ["gastlich", "hungrig"],
	"knochenwuerfel": ["neugierig", "gierig"], "taschenuhr": ["taktvoll", "beharrlich"], "oelkanne": ["sparsam", "flink"], "handschuh": ["wuchtig", "zaeh"],
	"grubenfahne": ["waghalsig", "beharrlich"], "hufeisen": ["morsch", "neugierig"], "spiegel": ["blendend", "stachelig"], "wecker": ["flink", "hastig"],
	"sanduhr": ["beharrlich", "taktvoll"], "taschenmesser": ["scharf", "sparsam"], "spieluhr": ["taktvoll", "hell"], "schnuersenkel": ["leer", "flink"],
	"fingerhut": ["tief", "zaeh"], "glocke": ["beharrlich", "waghalsig"], "kohlestift": ["wuchtig", "tief"], "notizbuch": ["tief", "wach"],
	"zigarrenkiste": ["fluechtig", "durstig"], "kartenspiel": ["leer", "wach"], "schutzbrief": ["ueberladen", "trotzig"], "stacheldraht": ["stachelig", "ueberladen"],
	"stoffpuppe": ["blutig", "hungrig"], "steppdecke": ["trotzig", "gastlich"], "murmel": ["leer", "sparsam"], "laternenglas": ["hell", "dunkel"],
	"waermflasche": ["gastlich", "warm"], "besen": ["leer", "eigensinnig"], "steckbrief": ["waghalsig", "schwer"], "kompass": ["dunkel", "neugierig"],
	"wanderstab": ["gastlich", "dunkel"], "blechschwein": ["gierig", "schwer"], "visitenkarte": ["feilschend", "klingend"], "feile": ["morsch", "hastig"],
	"goldzahn": ["gierig", "blutig"], "schwarzbrot": ["gastlich", "lebendig"], "gluecksgroschen": ["neugierig", "feilschend"], "guertel": ["durstig", "wuchtig"],
	"destille": ["durstig", "fluechtig"], "messbecher": ["durstig", "hell"], "korkenzieher": ["durstig", "flink"], "feldflasche": ["durstig", "trotzig"],
	"fernrohr": ["wach", "dunkel"], "sieb": ["eigensinnig", "fluechtig"], "grubenbuch": ["wach", "tief"], "kesselstein": ["fluechtig", "trotzig"],
	"talisman": ["trotzig", "blendend"], "aschenbecher": ["ueberladen", "hungrig"], "schwarze_kohle": ["fluechtig", "russig"], "schlagwetter_zeiger": ["waghalsig", "morsch"],
	"streichholz": ["hastig", "fluechtig"], "loch_tasche": ["durstig", "gierig"],
	# --- Glut (Jost) ---
	"topflappen": ["glimmend", "trotzig"], "wetzstahl": ["morsch", "glimmend"], "schmiedehammer": ["hastig", "wuchtig"], "zunderschachtel": ["eigensinnig", "blutig"],
	"wachskerze": ["hell", "taktvoll"], "ofenkachel": ["tief", "warm"], "kupferkessel": ["durstig", "glimmend"], "glutschale": ["glimmend", "beharrlich"],
	# --- Meiler (Jost) ---
	"spaten": ["geschichtet", "schwer"], "holzkiepe": ["geschichtet", "wuchtig"], "moospolster": ["gastlich", "geschichtet"], "koehlerglocke": ["eigensinnig", "geschichtet"],
	"kohlenkorb": ["geschichtet", "zaeh"], "kiefernzapfen": ["hell", "geschichtet"], "windrad": ["flink", "taktvoll"], "strohballen": ["beharrlich", "trotzig"],
	# --- Rauch (Jost) ---
	"raeucheraal": ["qualmend", "gastlich"], "nasser_lappen": ["blendend", "qualmend"], "russkruste": ["qualmend", "stachelig"], "kaminbesen": ["flink", "qualmend"],
	"schnupftabak": ["durstig", "qualmend"], "fliegengitter": ["wach", "qualmend"], "aschekasten": ["fluechtig", "dunkel"], "zunderschwamm": ["blutig", "eigensinnig"],
	# --- Mass (Hedwig) ---
	"rechenschieber": ["genau", "taktvoll"], "stechzirkel": ["genau", "flink"], "abakus": ["genau", "feilschend"], "briefwaage": ["genau", "morsch"],
	"schieblehre": ["hell", "zaeh"], "zaehlsteine": ["trotzig", "genau"], "karoheft": ["taktvoll", "wach"], "radiergummi": ["fluechtig", "sparsam"],
	# --- Peilung (Hedwig) ---
	"senkblei": ["weitsichtig", "schwer"], "leselupe": ["weitsichtig", "neugierig"], "stativ": ["tief", "beharrlich"], "blaue_kreide": ["eigensinnig", "weitsichtig"],
	"brillenetui": ["blendend", "weitsichtig"], "kartenrolle": ["weitsichtig", "flink"], "windrose": ["weitsichtig", "dunkel"], "leuchtziffern": ["hell", "taktvoll"],
	# --- Festpunkt (Hedwig) ---
	"hammerstiel": ["nagelfest", "hastig"], "schnurrolle": ["nagelfest", "stachelig"], "eisenstifte": ["waghalsig", "nagelfest"], "spannschloss": ["wuchtig", "nagelfest"],
	"fluchtstab": ["nagelfest", "morsch"], "grenzbuch": ["blutig", "dunkel"], "glockendraht": ["stachelig", "nagelfest"], "messmarke": ["blutig", "hungrig"],
	# --- Schwarm (Pirmin) ---
	"nistkasten": ["zahm", "tief"], "hirsekolben": ["zahm", "gastlich"], "sepiaschale": ["morsch", "zahm"], "eierkarton": ["taktvoll", "zahm"],
	"daunenkissen": ["trotzig", "warm"], "beringungszange": ["feilschend", "zahm"], "vogelkralle": ["blutig", "hastig"], "spiegelchen": ["blendend", "sparsam"],
	# --- Lockruf (Pirmin) ---
	"blechpfeife": ["gefiedert", "flink"], "lockfeder": ["gefiedert", "leer"], "windfahne": ["gefiedert", "dunkel"], "gummiring": ["sparsam", "gefiedert"],
	"landekreuz": ["morsch", "stachelig"], "zugseil": ["beharrlich", "gefiedert"], "notenblatt": ["taktvoll", "gefiedert"], "wetterhahn": ["hell", "gefiedert"],
	# --- Kaefig (Pirmin) ---
	"samtdecke": ["nestwarm", "trotzig"], "futternapf": ["nestwarm", "gastlich"], "tuerglocke": ["eigensinnig", "nestwarm"], "vorhaengeschloss": ["nestwarm", "stachelig"],
	"zeitungspapier": ["beharrlich", "nestwarm"], "schaukel": ["taktvoll", "nestwarm"], "leiterchen": ["flink", "nestwarm"], "zweiter_boden": ["nestwarm", "wuchtig"],
}
static func stufe(n: int) -> int:
	var s := 0
	for g: int in SCHWELLE: if n >= g: s += 1
	return s
static func _setze_n(x: Variant, n: int) -> Variant:
	if x is String:
		if x == "N": return n
		if x == "-N": return -n
	if x is Array: return x.map(func(y: Variant) -> Variant: return _setze_n(y, n))
	return x
static func eigen_text(id: String, st: int) -> String: var q: Dictionary = EIGEN[id]; return Sprache.fuelle(q.text, {"n": q.n * (2 if st >= 3 else 1)})
static func reif(id: String, st: int, wahl: int, held := "marthe") -> Dictionary:
	var d: Dictionary = Relikte.D[id].merged(EINS[id], true).duplicate(true)
	if st < 2 or wahl < 0: return d
	var welche := eigen_von(id, wahl, held); var q: Dictionary = EIGEN[welche]; var n: int = q.n * (2 if st >= 3 else 1); d.text = Sprache.t(d.text) + "\n" + Sprache.f("%s: %s", [q.name, eigen_text(welche, st)])
	if q.has("haken"):
		var l: Array = d.get("haken", [])
		for h: Array in q.haken: l.append([h[0], _setze_n(h[1], n)])
		d["haken"] = l
	if q.has("mod"):
		var l: Dictionary = d.get("mod", {})
		for k: String in q.mod:
			var v: Variant = _setze_n(q.mod[k], n)
			l[k] = v if v is bool else int(l.get(k, 0)) + int(v)
		d["mod"] = l
	if q.has("lauf"):
		var l: Dictionary = d.get("lauf", {})
		for k: String in q.lauf: l[k] = int(l.get(k, 0)) + int(_setze_n(q.lauf[k], n))
		d["lauf"] = l
	return d
