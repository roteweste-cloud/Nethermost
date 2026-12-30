class_name Raenge
## Je Figur ein eigener Balken mit 20 Raengen. Jeder Rang oeffnet ein Paket: [Name, Karten, Relikte, Traenke]. Danach bringt jeder weitere Rang Erz.
## Dinge fuer alle Figuren sind auf die vier Balken verteilt. tests/fortschritt.gd prueft, dass jedes Ding genau einmal vorkommt.
const D := {
	"marthe": [
		["Schwarzer Staub", ["staubsichtung", "schraemen", "wetterzug", "schlagwetter", "aufwirbeln", "grober_hieb", "staubtuch", "funkenschlag", "kleine_flamme", "kohlensack", "verdaemmen", "kohlenstoss", "russbalken", "bohrmehl"], [], []],
		["Es zischt", ["flammenwahl", "roter_schal"], ["feuerstein"], ["zielwasser"]],
		["Feine Risse", ["spaltblick", "sollbruch"], ["stimmgabel", "filzhut"], []],
		["Gutes Holz", ["bauplan", "zimmerung", "gegenwehr"], ["zollstock"], []],
		["Stichflamme", ["staubteufel", "grubenbrand"], ["schaufel"], ["pressluft"]],
		["Nachhall", ["nachbeben", "ausbreiten", "anlauf"], ["bernstein"], []],
		["Fester Stand", ["umsetzen", "widerlager"], ["bleistift", "knochenwuerfel"], []],
		["Schwarze Hände", ["schwarze_faust", "russwolke"], ["halstuch"], ["kohlenwasser"]],
		["Mit dem Kopf voran", ["kopfnuss", "alles_geben"], ["kompass"], ["rissige_flasche"]],
		["Bohren und zünden", ["sprengloch", "zuendriss"], ["zunderdose", "stacheldraht"], []],
		["Junger Wald", ["junge_triebe", "flechtwerk"], ["diele"], ["leim"]],
		["Eins zündet das andere", ["asche_zu_glut", "kettenzuendung"], ["blasrohr", "oelkanne"], []],
		["Bis ins Mark", ["riss_ernte", "ins_mark"], ["kittmesser"], []],
		["Tief Luft holen", ["tief_einatmen", "erinnern", "zweiter_atem"], ["kanarienfeder"], []],
		["Unter Tage zu Hause", ["felsanker", "einspannen"], ["wasserwaage", "handschuh"], []],
		["Großputz", ["auskehren", "russlunge"], ["goldsieb", "visitenkarte"], []],
		["Hart wie Diamant", ["geistesgegenwart"], ["diamantspitze"], ["koenigswasser"]],
		["Sprengkammer", ["glutader", "sprengkammer"], ["russbrille"], ["blasebalg"]],
		["Eiche bricht nicht", ["ramme", "bollwerk"], ["nagelbrett", "korkenzieher"], []],
		["Drei kurz, einmal lang", ["drei_kurz"], ["echolot", "glocke"], []]],
	"jost": [
		["Das erste Feuer", ["kohlenbrenner", "brandgeruch", "zugedeckt", "abschrecken"], [], []],
		["Ofenwarm", ["geduld"], ["ofenkachel", "steppdecke"], []],
		["Gut geschichtet", ["breiter_grund", "holz_vor_huette", "vorrat"], ["holzkiepe"], []],
		["Asche im Bart", ["asche_im_bart"], ["fliegengitter"], ["funkenwasser"]],
		["Hand ins Feuer", ["hand_ins_feuer", "haken_ruck"], ["zunderschachtel", "waermflasche"], []],
		["Dicke Luft", ["raeuchern", "verdichten"], ["kaminbesen"], []],
		["Gute Kohle", ["langer_brand", "holzkohle"], ["kohlenkorb", "feldflasche"], []],
		["Nicht anfassen", ["nicht_anfassen", "schlussakkord"], ["kupferkessel"], []],
		["Es schwelt", ["schwelbrand", "umstossen"], ["kiefernzapfen"], ["terpentin"]],
		["Funkenregen", ["funkenregen", "funken_im_qualm"], ["russkruste"], []],
		["Zwei Eisen im Feuer", ["zwei_feuer"], ["glutschale", "zigarrenkiste"], ["loeschwasser"]],
		["Einmal lüften", ["frische_luft", "aschehaufen"], ["schnupftabak"], []],
		["Glutnest", ["glutnest", "heiss_einlegen"], ["windrad", "kesselstein"], []],
		["Doppelt hält besser", ["zwilling"], ["laternenglas"], ["schlafmohn"]],
		["Alles Asche", ["aus_der_asche"], ["aschekasten", "aschenbecher"], ["aschenlauge"]],
		["Alter Harnisch", ["festung"], ["wachskerze", "besen"], []],
		["Köhlerhütte", ["koehlerhuette"], ["strohballen"], ["holzessig"]],
		["Weißglut", ["ueberhitzt", "weissglut"], ["schwarze_kohle"], []],
		["Man sieht Jost nicht", ["stickluft", "schwefel"], [], ["lebenswasser"]],
		["Meisterstück", ["grubenlicht", "meilerbrand", "meisterstueck"], [], []]],
	"hedwig": [
		["Nachgemessen", ["kopfrechnen", "treffpunkt", "sichtlinie", "nachziehen"], [], []],
		["Kleine Steine", ["rest_verwerten"], ["zaehlsteine", "fernrohr"], []],
		["An der Schnur", ["kettenglieder", "grubenplan"], ["schnurrolle"], ["klarer"]],
		["Noch einmal", ["wiedervorlage", "vorschuss"], ["blaue_kreide"], []],
		["Rechthaberei", ["gegenprobe", "rechthaberei"], ["radiergummi", "sieb"], []],
		["Abgesteckt", ["dreiecksnetz", "eckpunkt"], ["glockendraht"], []],
		["Im Lot", ["lotrecht", "feinmass"], ["briefwaage", "notizbuch"], []],
		["Nachtpeilung", ["nachtpeilung", "ruecklage"], ["windrose"], []],
		["Grenzstein", ["grenzstein", "winkelmass"], ["messmarke"], ["ruhige_hand"]],
		["Klare Sicht", ["klare_sicht", "vorgezogen"], ["schnuersenkel"], []],
		["Ich weiß, was kommt", ["vorhergesehen", "ich_weiss"], ["kartenrolle"], ["flaschenpost"]],
		["Kariertes Papier", ["punktgenau", "feinschliff"], ["karoheft"], []],
		["Umgesteckt", ["umstecken", "sechster_punkt"], ["eisenstifte"], ["kettenfett"]],
		["Zeit genug", ["tiefe_luft"], ["murmel", "sanduhr"], []],
		["Goldener Schnitt", ["goldener_schnitt"], ["stechzirkel", "feile"], ["eichwasser"]],
		["Dreimal gemessen", ["dreimal_gemessen"], ["leuchtziffern"], ["spiritus"]],
		["Durchblick", ["durchblick"], ["spieluhr"], ["erinnerungstropfen"]],
		["Alles hängt zusammen", ["alles_haengt"], ["spannschloss"], ["lotoel"]],
		["Spiegelstollen", ["abrechnung", "spiegelstollen"], ["grubenbuch"], []],
		["Schlussrechnung", ["schlusspunkt", "schlussrechnung"], ["abakus"], []]],
	"pirmin": [
		["Alle wieder da", ["es_wird_dunkel", "wachabloesung", "noch_nicht", "hirsebrei"], [], []],
		["Neue Stimme", ["neue_stimme"], ["windfahne", "stoffpuppe"], []],
		["Köder", ["koeder", "losglueck"], ["eierkarton"], []],
		["Nachtgesang", ["nachtgesang"], ["zeitungspapier", "talisman"], []],
		["Scharfe Schnäbel", ["scharfe_schnaebel", "hegen"], ["spiegelchen"], ["eierlikoer"]],
		["Rein und raus", ["rein_raus"], ["futternapf"], ["tueroeffner"]],
		["Sturzflug", ["sturzflug", "aderlass"], ["gummiring"], []],
		["Heimkehr", ["wieder_da"], ["vogelkralle", "kartenspiel"], []],
		["Durcheinander", ["durcheinander"], ["notenblatt"], ["luftikus"]],
		["Große Pause", ["stollen_echo", "grosse_pause"], ["schaukel", "gluecksgroschen"], []],
		["Mauser", ["mauser"], ["beringungszange"], ["bernsteintropfen"]],
		["Kunstflug", ["kunstflug"], ["zugseil", "destille"], []],
		["Gute Pflege", ["gute_pflege", "freilassen"], ["spiegel"], []],
		["Leitvogel", ["leitvogel"], ["daunenkissen"], ["anisette"]],
		["Festessen", ["festessen"], ["leiterchen", "messbecher"], []],
		["Freier Himmel", ["freier_himmel"], ["steckbrief"], ["federwasser"]],
		["Langer Winter", ["langer_winter", "eine_karte"], [], ["schlummertrunk"]],
		["Ausbruch", ["ausbruch"], ["zweiter_boden", "schlagwetter_zeiger"], []],
		["Dirigent", ["schwarmflug", "dirigent"], ["wetterhahn"], ["steinsalz"]],
		["Der Himmel ist voll", ["volles_haus", "zorn", "himmel_voll"], [], []]],
}
const TEILE := ["karten", "relikte", "traenke"]
const ERZ_DANACH := 60                    # je Rang, wenn alle Pakete offen sind
const ERZ_DOPPELT := 12                   # je Ding, das schon bekannt war (aeltere Spielstaende)
## Was eine Schicht an Erfahrung bringt
const EP := {"etage": 4, "kampf": 5, "brocken": 15, "waechter": 40, "unversehrt": 5, "sohle": 30, "aufgefahren": 30, "erste": 60}
const DRUCK_P := 5                        # so viel Prozent mehr je Stufe Tiefendruck
## So viel Erfahrung kostet dieser Rang (1 = der erste)
static func kosten(rang: int) -> int: return 60 if rang <= 1 else mini(80 + rang * 50, 550)
static func zahl(held: String) -> int: return D[held].size()
static func paket(held: String, rang: int) -> Dictionary:
	if rang < 1 or rang > zahl(held): return {"name": "Noch eine Schicht", "karten": [], "relikte": [], "traenke": [], "erz": ERZ_DANACH}
	var p: Array = D[held][rang - 1]; return {"name": p[0], "karten": p[1], "relikte": p[2], "traenke": p[3], "erz": 0}
## Wo ein Ding liegt: [Figur, Rang], leer = in keinem Paket
static func wo(was: String, id: String) -> Array:
	var n := TEILE.find(was) + 1
	if n > 0: for h: String in D: for r in D[h].size(): if id in D[h][r][n]: return [h, r + 1]
	return []
## Dasselbe als Satz fuer die Sammlung
static func woher(was: String, id: String) -> String:
	var w := wo(was, id); return "Welche Fährte dorthin führt, steht am Brett." if w.is_empty() else Sprache.f("Kommt mit %s Rang %d: „%s“.", [Helden.D[w[0]].name + ("s" if not Sprache.fremd() and not (Helden.D[w[0]].name as String).ends_with("s") else ""), w[1], D[w[0]][w[1] - 1][0]])
