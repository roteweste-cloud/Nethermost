class_name Bot
## Spielt ganze Runs ohne Anzeige. art: "zufall", "gierig" (eine Karte voraus), "plan" (Strahlsuche ueber den ganzen Zug), "meister" (dieselbe Suche, viel breiter)
## oder "experte" (spielt seine besten Zuege dazu zwei Runden weiter durch, mit neu gemischtem Stapel, und nimmt den, der im Schnitt am besten ausgeht).
## vorliebe: Adern, aus denen er Karten nimmt. Leer = wahllos.
const STRAHL := {"gierig": 1, "plan": 6, "meister": 20, "experte": 20}
## experte: so viele Zuege vergleicht er, so oft spielt er jeden durch, so viele Runden weit
const PROBEN := [4, 3, 2]
const PROBEN_PIRMIN := [3, 2, 1]      # seine Fluege machen jeden Zug zehnmal so teuer
const TIEFE := 9
## Grobe Einschaetzung fuer die Kartenwahl, 0 bis 10
const WERT := {
	"berg_bricht": 9.5, "kathedrale": 9, "grosser_atem": 9, "felsherz": 8, "alles_ins_feuer": 8.5, "ewiges_feuer": 8.5, "koehlerfest": 9, "blosse_haende": 8.5, "nullpunkt": 9, "grosses_lot": 9.5, "berg_im_kopf": 8, "recht_behalten": 8, "neunter_vogel": 9.5, "ueberall": 9, "freiheit": 9, "platz_fuer_alle": 7.5,      # legendaer
	"anreissen": 5, "haarriss": 6, "durchbruch": 6, "kurze_schlaege": 4, "abklopfen": 5, "keil": 6, "nachsetzen": 6, "klueftung": 8, "absplittern": 6, "sollbruch": 6, "bergschlag": 7, "spaltkeil": 5, "horchen": 6, "feine_spalten": 6, "teilbruch": 6, "ausbreiten": 5, "nachbeben": 6, "ins_mark": 7.5,
	"strebe": 5, "nachkeilen": 5, "rauben": 6, "schulterstoss": 6, "verzug": 6, "tuerstock": 7, "gewoelbe": 6, "zimmerung": 5, "einsturz": 7, "grundpfeiler": 9, "widerlager": 7, "schwerer_stempel": 5.5, "balkenwurf": 5.5, "umsetzen": 5.5, "flechtwerk": 5.5, "junge_triebe": 6, "ramme": 6.5, "bollwerk": 6.5,
	"schraemen": 6, "wetterzug": 6, "schlagwetter": 7, "aufwirbeln": 5, "grober_hieb": 5, "staubtuch": 6, "funkenschlag": 7, "auskehren": 5, "russlunge": 6, "kettenzuendung": 8, "zweiter_atem": 8, "kleine_flamme": 5.5, "kohlensack": 5.5, "schwarze_faust": 5.5, "tief_einatmen": 6, "russwolke": 5.5, "staubteufel": 6.5, "grubenbrand": 7.5,
	"gebirgsdruck": 7, "setzriss": 7, "verdaemmen": 6, "kohlenstoss": 5, "bohrmehl": 5, "sprengloch": 8, "felsanker": 6, "kerbschlag": 6, "russbalken": 6, "sprengkammer": 7.5, "glutader": 6, "zuendriss": 6, "lampe": 5, "schichtwechsel": 4, "henkelmann": 6, "felsfaust": 4.5, "roter_schal": 5.5, "drei_kurz": 7, "hauen": 1, "ducken": 2, "durchatmen": 3,
	"steinwurf": 3.5, "rundschlag": 4.5, "ausholen": 4, "schienbein": 5, "sand": 4.5, "wegducken": 4.5, "schulterpolster": 4.5, "wachsam": 5.5, "griff_tasche": 4.5, "vorarbeit": 5, "atempause": 5, "doppelhieb": 4, "ausnutzen": 4, "hinterhalt": 5.5, "brotzeit": 5, "knauf": 5.5, "kaltes_wasser": 3.5,
	"echo": 5.5, "kalte_wut": 6.5, "anlauf": 4, "alles_geben": 5, "einigeln": 5, "schlussakkord": 5.5, "lehrgeld": 5, "aderlass": 6, "zwilling": 5, "losglueck": 5.5, "feinschliff": 4.5, "erinnern": 4, "kopfnuss": 6, "kettenhemd": 6.5, "ruecklage": 5, "gegenwehr": 5.5, "vorrat": 3, "festung": 7, "geistesgegenwart": 7, "tiefe_luft": 8, "grubenlicht": 8, "zorn": 8.5, "eine_karte": 6,
	"berg_nein": 6.5, "kopf_wand": 5.5, "noch_eine_sohle": 7, "schicht_schacht": 5.5,
	"gesteinsprobe": 6, "spaltblick": 5.5, "riss_ernte": 6, "richtschnur": 6, "bauplan": 5.5, "einspannen": 4, "staubsichtung": 5, "flammenwahl": 5.5, "asche_zu_glut": 5.5, "wuenschelblick": 5, "stollen_echo": 5.5, "ausmisten": 5, "grubenplan": 4.5, "spiegelstollen": 6,
	# --- Jost ---
	"stochern": 1, "mantel_zu": 2, "abwarten": 3, "schuerhaken": 5.5, "anfachen": 5, "heisses_eisen": 5.5, "schmieden": 6, "gluehender_nagel": 6, "ofentuer": 6, "zange": 4.5, "nachlegen": 6.5, "abschrecken": 5, "blasebalg_treten": 6, "funkenregen": 7, "amboss": 7, "durchgebrannt": 6, "nicht_anfassen": 6.5, "geduld": 6, "feuerprobe": 7, "weissglut": 7.5, "zwei_feuer": 8.5, "handwaerme": 5.5,
	"einschichten": 6, "holzstoss": 6, "erdmantel": 5.5, "meilerstoss": 5.5, "kienholz": 6.5, "nachtwache": 6, "stammholz": 5.5, "dicke_rinde": 5.5, "luftloch": 5, "aufbrechen": 5, "umstossen": 5, "holz_vor_huette": 6.5, "langer_brand": 6, "grasnarbe": 5.5, "breiter_grund": 5, "holzkohle": 7.5, "koehlerhuette": 8.5, "meisterstueck": 7.5,
	"nasses_laub": 5.5, "husten": 6, "pfeife_stopfen": 5.5, "aus_dem_qualm": 5.5, "verheizen": 5, "rauchwand": 5.5, "rauchfahne": 5.5, "brandschlag": 5.5, "was_ich_nicht_sehe": 5.5, "aschehaufen": 6, "raeuchern": 5.5, "verdichten": 5, "frische_luft": 5, "stickluft": 6.5, "dicke_luft": 7, "asche_im_bart": 6, "schwefel": 8, "aus_der_asche": 7,
	"glutnest": 7, "offener_meiler": 6.5, "heiss_einlegen": 6, "kohlenbrenner": 6.5, "feuerschlucker": 6, "ueberhitzt": 5, "funken_im_qualm": 6, "brandgeruch": 6, "schwelbrand": 6.5, "rauchfang": 6.5, "zugedeckt": 6, "meilerbrand": 7,
	"kienspan": 5.5, "weg_da": 5, "zweiter_mantel": 5.5, "suppe": 6, "haken_ruck": 6.5, "hand_ins_feuer": 5.5, "brandnarbe": 5.5, "noch_ein_scheit": 6.5, "zu_asche": 5.5, "kohlen_holen": 5,
	# --- Hedwig ---
	"lotschlag": 1, "abstand": 2, "nachrechnen": 3, "krumme_sieben": 5.5, "passstueck": 6, "eins_dazu": 5, "zwei_finger": 5, "massband": 6, "satte_sechs": 5.5, "achtkant": 5, "nachmessen": 6, "abrunden": 5.5, "aufrunden": 6, "gegenprobe": 6.5, "rest_verwerten": 4.5, "runde_sache": 7, "lotrecht": 8, "quersumme": 6.5, "goldener_schnitt": 8, "feinmass": 7, "schlussrechnung": 6.5,
	"kimme_korn": 6, "augenmass": 6, "feldstecher": 5, "abgreifen": 5.5, "vorausberechnet": 6, "lot_haengt": 6, "vormerken": 5.5, "kreuzblick": 7, "nummer_sicher": 6.5, "vorgriff": 5.5, "wiedervorlage": 5, "nachtpeilung": 5, "fluchtlinie": 6.5, "karte_lesen": 6, "klare_sicht": 7, "ich_weiss": 7.5, "plan_des_berges": 5.5, "dreimal_gemessen": 7.5,
	"pflock": 6, "abstecken": 6.5, "zwei_naegel": 6, "hier_nach_dort": 6, "schnurschlag": 5.5, "toter_winkel": 6, "ankerpunkt": 6, "geblendet": 5.5, "dreiecksnetz": 6.5, "umstecken": 4, "nachziehen": 5, "rueckblick": 7, "eckpunkt": 7, "stehende_messung": 7.5, "kettenglieder": 6, "alles_haengt": 8, "schlusspunkt": 6, "sechster_punkt": 5.5,
	"kopfrechnen": 5.5, "vorschuss": 6.5, "punktgenau": 6.5, "genau_hingesehen": 7, "treffpunkt": 7, "winkelmass": 6.5, "grenzstein": 7.5, "abrechnung": 6.5, "visier": 6.5, "vorhergesehen": 6.5, "sichtlinie": 6.5, "durchblick": 7,
	"volle_neun": 5, "stahllineal": 6, "klapptisch": 5.5, "radieren": 4, "vorgezogen": 4, "kalter_tee": 6, "rechthaberei": 8, "schiefes_lot": 5.5, "haengt_schief": 5.5, "berg_luegt": 6.5, "libelle": 6.5,
	# --- Pirmin ---
	"stockhieb": 1, "kragen_hoch": 2, "pfiff": 3, "neuzugang": 6.5, "alle_auf_ihn": 5.5, "spitzer_schnabel": 5.5, "federkleid": 5.5, "hackordnung": 6, "futterneid": 6, "geflatter": 5.5, "kommt_noch_einer": 6, "brutzeit": 6.5, "aufgeplustert": 5.5, "scharfe_schnaebel": 7.5, "alle_mann": 7, "leckerbissen": 6.5, "es_wird_dunkel": 6.5, "kuekenschar": 7, "hegen": 7.5, "himmel_voll": 7.5, "leitvogel": 7, "hin_und_her": 4.5, "herpfeifen": 5.5, "zungenschnalzen": 4.5, "abflug": 6, "landeplatz": 6, "aufscheuchen": 5, "schnell_weg": 6, "federball": 5.5, "trillerpfeife": 6, "aufwind": 6.5, "sturzflug": 7.5, "zugvoegel": 6, "durcheinander": 5.5, "wachabloesung": 5.5, "fliegender_wechsel": 6, "dirigent": 7, "kunstflug": 7, "freier_himmel": 6, "tuer_auf": 6.5, "decke_drueber": 6, "napf_fuellen": 5, "gitterstab": 6, "hinter_gittern": 6, "nach_hause": 5, "kaefigstoss": 5.5, "freigang": 5.5, "eingewoehnt": 7, "goldener_kaefig": 6.5, "nachtgesang": 6.5, "losgelassen": 6.5, "mauser": 6.5, "gut_verschlossen": 6, "noch_nicht": 5.5, "ausbruch": 7.5, "langer_winter": 7, "festessen": 7, "formation": 6, "platzwechsel": 6, "neue_stimme": 6.5, "schwarmflug": 7, "nestlinge": 7, "alte_freunde": 6.5, "wieder_da": 6.5, "volles_haus": 7, "drehtuer": 5.5, "luftpost": 6, "rein_raus": 6.5, "grosse_pause": 6, "schwere_stange": 5.5, "lederhandschuh": 5.5, "feder_am_hut": 6, "von_oben": 5.5, "leimrute": 6, "hirsebrei": 6, "fuetterung": 5.5, "los_fass": 6, "koeder": 5, "gute_pflege": 5.5, "freilassen": 6,
	"grubenzweifel": -4, "schachtschuld": -5, "taubes_gestein": -3, "klamme_angst": -4, "gieriger_griff": -4, "rostiger_nagel": -2}
const QUELLE := {"risse": ["anreissen", "haarriss", "abklopfen", "klueftung", "setzriss", "gebirgsdruck", "keil", "spaltkeil", "horchen", "feine_spalten", "ausbreiten", "kerbschlag", "zuendriss", "glutader", "gesteinsprobe", "riss_ernte"], "stuetzen": ["strebe", "verzug", "tuerstock", "grundpfeiler", "schwerer_stempel", "russbalken", "felsanker", "junge_triebe", "richtschnur"], "staub": ["schraemen", "aufwirbeln", "grober_hieb", "zweiter_atem", "bohrmehl", "kohlenstoss", "kohlensack", "russwolke", "tief_einatmen", "staubsichtung", "flammenwahl"],
	"glut": ["anfachen", "schmieden", "nachlegen", "blasebalg_treten", "handwaerme", "hand_ins_feuer", "weissglut", "zange", "funken_im_qualm", "glutnest", "kohlenbrenner"], "meiler": ["einschichten", "holzstoss", "nachtwache", "kienholz", "holz_vor_huette", "langer_brand", "koehlerhuette", "meisterstueck", "rauchfang", "heiss_einlegen"],
	"rauch": ["nasses_laub", "pfeife_stopfen", "rauchwand", "rauchfahne", "raeuchern", "dicke_luft", "brandschlag", "verheizen", "schwelbrand", "zugedeckt", "brandgeruch", "ueberhitzt", "rauchfang"],
	"mass": ["passstueck", "eins_dazu", "zwei_finger", "nachmessen", "abrunden", "aufrunden", "feinmass", "vorschuss", "kopfrechnen", "winkelmass"], "peilung": ["kimme_korn", "augenmass", "feldstecher", "karte_lesen", "nachtpeilung", "wiedervorlage", "ich_weiss", "sichtlinie", "kopfrechnen"], "festpunkt": ["pflock", "abstecken", "zwei_naegel", "ankerpunkt", "geblendet", "eckpunkt", "stehende_messung", "grenzstein", "treffpunkt", "vorhergesehen", "sichtlinie", "visier"],
	"schwarm": ["neuzugang", "kommt_noch_einer", "kuekenschar", "brutzeit", "leckerbissen", "futterneid", "hegen", "neue_stimme", "nestlinge", "wieder_da", "volles_haus"], "lockruf": ["zungenschnalzen", "herpfeifen", "federball", "trillerpfeife", "freier_himmel", "wachabloesung", "drehtuer", "neue_stimme", "platzwechsel", "luftpost", "durcheinander", "schwarmflug", "feder_am_hut"], "kaefig": ["decke_drueber", "napf_fuellen", "nach_hause", "kaefigstoss", "eingewoehnt", "mauser", "festessen", "nestlinge", "volles_haus", "grosse_pause", "langer_winter"]}
const ERTRAG := {"risse": ["durchbruch", "absplittern", "bergschlag", "sprengloch", "nachsetzen", "teilbruch", "ins_mark", "nachbeben", "felsanker"], "stuetzen": ["rauben", "einsturz", "schulterstoss", "gewoelbe", "widerlager", "gebirgsdruck", "setzriss", "balkenwurf", "umsetzen", "flechtwerk", "ramme", "bollwerk", "kerbschlag", "sprengkammer"],
	"staub": ["schlagwetter", "kettenzuendung", "staubtuch", "funkenschlag", "auskehren", "russlunge", "verdaemmen", "sprengloch", "kleine_flamme", "schwarze_faust", "staubteufel", "grubenbrand", "glutader", "zuendriss", "russbalken", "sprengkammer", "asche_zu_glut"],
	"glut": ["schuerhaken", "gluehender_nagel", "ofentuer", "funkenregen", "amboss", "nicht_anfassen", "zwei_feuer", "heisses_eisen", "feuerprobe", "brandgeruch", "feuerschlucker", "abschrecken", "heiss_einlegen"], "meiler": ["stammholz", "dicke_rinde", "erdmantel", "meilerstoss", "luftloch", "aufbrechen", "umstossen", "grasnarbe", "holzkohle", "breiter_grund", "offener_meiler", "schwelbrand", "zugedeckt", "meilerbrand", "glutnest", "kohlenbrenner"],
	"rauch": ["husten", "aus_dem_qualm", "was_ich_nicht_sehe", "aschehaufen", "frische_luft", "stickluft", "schwefel", "aus_der_asche", "asche_im_bart", "durchgebrannt", "verdichten"],
	"mass": ["krumme_sieben", "massband", "gegenprobe", "runde_sache", "lotrecht", "quersumme", "goldener_schnitt", "schlussrechnung", "punktgenau", "genau_hingesehen", "treffpunkt", "grenzstein", "abrechnung"], "peilung": ["abgreifen", "vorausberechnet", "lot_haengt", "vormerken", "kreuzblick", "nummer_sicher", "vorgriff", "fluchtlinie", "klare_sicht", "dreimal_gemessen", "vorschuss", "visier", "durchblick", "genau_hingesehen", "vorhergesehen"],
	"festpunkt": ["hier_nach_dort", "schnurschlag", "toter_winkel", "dreiecksnetz", "umstecken", "nachziehen", "rueckblick", "kettenglieder", "alles_haengt", "schlusspunkt", "sechster_punkt", "winkelmass", "abrechnung", "durchblick", "kreuzblick"],
	"schwarm": ["alle_auf_ihn", "spitzer_schnabel", "federkleid", "hackordnung", "geflatter", "alle_mann", "scharfe_schnaebel", "aufgeplustert", "himmel_voll", "leitvogel", "es_wird_dunkel", "formation", "platzwechsel", "schwarmflug", "alte_freunde"], "lockruf": ["abflug", "landeplatz", "schnell_weg", "aufwind", "sturzflug", "zugvoegel", "fliegender_wechsel", "dirigent", "kunstflug", "formation", "rein_raus", "grosse_pause"], "kaefig": ["tuer_auf", "gitterstab", "hinter_gittern", "freigang", "goldener_kaefig", "nachtgesang", "losgelassen", "gut_verschlossen", "noch_nicht", "ausbruch", "wieder_da", "rein_raus", "alte_freunde", "drehtuer", "luftpost"]}
const SCHICHTWERT := {"kathedrale": 13.0, "grosser_atem": 10.0, "ewiges_feuer": 9.0, "nullpunkt": 12.0, "ueberall": 12.0,
	"klueftung": 9.0, "sollbruch": 5.0, "zimmerung": 4.0, "grundpfeiler": 13.0, "widerlager": 8.0, "russlunge": 5.0, "zweiter_atem": 9.0, "gebirgsdruck": 5.0, "kohlenstoss": 3.0, "bohrmehl": 3.0, "nachbeben": 5.0, "junge_triebe": 5.0, "staubteufel": 6.0, "grubenbrand": 7.0, "glutader": 5.0,
	"kettenhemd": 5.0, "ruecklage": 3.0, "gegenwehr": 4.0, "vorrat": 1.0, "festung": 6.0, "tiefe_luft": 7.0, "grubenlicht": 11.0, "zorn": 12.0,
	"durchgebrannt": 5.0, "nicht_anfassen": 5.0, "geduld": 5.0, "zwei_feuer": 12.0, "grasnarbe": 5.0, "breiter_grund": 3.0, "holzkohle": 7.0, "koehlerhuette": 12.0, "dicke_luft": 7.0, "asche_im_bart": 4.0, "schwefel": 10.0, "glutnest": 6.0, "funken_im_qualm": 4.0, "schwelbrand": 5.0,
	"rest_verwerten": 3.0, "runde_sache": 7.0, "lotrecht": 9.0, "goldener_schnitt": 13.0, "feinmass": 9.0, "karte_lesen": 6.0, "klare_sicht": 9.0, "ich_weiss": 9.0, "stehende_messung": 8.0, "kettenglieder": 5.0, "alles_haengt": 9.0, "sechster_punkt": 4.0, "punktgenau": 6.0, "grenzstein": 9.0, "vorhergesehen": 6.0, "rechthaberei": 9.0,
	"brutzeit": 7.0, "aufgeplustert": 4.0, "scharfe_schnaebel": 10.0, "hegen": 8.0, "leitvogel": 7.0, "trillerpfeife": 4.0, "aufwind": 6.0, "sturzflug": 9.0, "dirigent": 7.0, "eingewoehnt": 7.0, "goldener_kaefig": 6.0, "nachtgesang": 6.0, "langer_winter": 6.0, "formation": 5.0, "wieder_da": 6.0, "rein_raus": 7.0, "gute_pflege": 3.0}
## Lieblinge unter den Herzstuecken. Das blinde zaehlt wenig, weil der Bot die Absichten trotzdem saehe
const HERZWERT := {"herz_maschine": 9, "herz_flink": 8, "herz_wut": 8, "herz_hohl": 8, "herz_gold": 7, "herz_glatt": 7, "herz_warm": 7, "herz_ruhlos": 6, "herz_stein": 6, "herz_feuer": 6, "herz_trunken": 5, "herz_blind": 0,
	"herz_zweiter_stein": 8, "herz_urlicht": 7, "herz_bergecho": 8, "herz_tiefengier": 6, "herz_schachtkern": 7, "herz_erzherz": 5}
## Verwerfungen, die harmloseste zuerst
const HARMLOS := ["alte_rechnung", "truebes_licht", "magerer_lohn", "undichter_guertel", "schwere_brocken", "enge_taschen", "knappes_oel", "kalte_sohle", "loser_schutt", "rostige_nieten", "harter_berg", "giftige_wetter", "schwere_waechter", "glimmende_brocken", "wilder_berg", "steigende_preise", "rissiger_schacht", "zaeher_berg", "tieferer_druck"]
## So viel Leben muss der Arm sparen, damit sich der naechste Stein lohnt. Der letzte schliesst ihn, das ist teurer
static var ARMPREIS := [9.0, 10.0, 11.0, 13.0, 18.0]
## So viel muss es bringen, wenn Jost eine Karte ins Feuer wirft: ein Brandmal kostet hoechstes Leben, und die Karte ist weg
static var FEUERPREIS := 6.0
static var FEUERKARTE := 1.6
## So viel vom kuenftigen Wert zaehlt eine Karte, die auf der Hand bleibt, und eine im Meiler
static var HALTEN := 0.5
static var SCHICHTEN := 0.8
## Hedwig: ein Festpunkt, eine Karte, die offen liegt, eine Punktlandung, die aus der Hand noch moeglich ist, und eine Abweichung
static var FESTWERT := 1.7
static var OFFENWERT := 0.25
static var LANDEWERT := 3.0
static var IRRPREIS := 3.0
## Pirmin: ein Punkt Kraft ueber den Rest des Kampfes, ein Flug, der noch frei ist, was ein Vogel einer Handkarte bringt, und ein Gefangener
static var KRAFTWERT := 1.1
static var FLUGWERT := 0.4
static var GESANGWERT := 0.3
static var FANGWERT := [3.0, 0.7]
## Ab dem sechsten Zug zaehlt jeder Lebenspunkt der Gegner mehr, sonst mauert er ewig. Und so viel vom Leben eines Gegners koennen seine Risse hoechstens wert sein, sonst sammelt er sie und schlaegt nie zu
static var EILE := 0.06
static var RISSDECKEL := 0.15
## experte: So viel besser muss ein anderer Zug beim Durchspielen sein, damit er von seinem ersten Plan abgeht. Drei Proben schwanken sonst zu sehr
static var RUCK := 3.0
## Am Fuellort: unter so viel Leben (Anteil) rastet er, statt zu schaerfen, und am letzten vor dem Waechter schon unter so viel
static var RAST := 0.7
static var RASTVOR := 0.9
## So viel muss ein Trank einbringen, damit der Bot ihn trinkt
const TRANKWERT := {"kampf": 10.0, "brocken": 5.0, "waechter": 2.0}

var schau := Callable()       # wird vor jeder Entscheidung im Abstieg gerufen: schau.call(Lauf, null), und zu Beginn jedes Zuges: schau.call(null, Kampf)
var mut := 0.75               # ab so viel Leben (Anteil) geht er freiwillig zu einem Brocken. 9 = nie, 0 = immer
var abschlag := 5             # ab so viel Stein schlaegt er am Fuellort einen ab, wenn es ihm gut geht
var art := "plan"
var vorliebe: Array = []
var w := RandomNumberGenerator.new()
var protokoll := {"gegner": {}, "gewaehlt": {}, "gesehen": {}, "gespielt": {}, "zuege": []}
var _trank := 10.0            # was ein aufgehobener Trank in diesem Kampf wert ist
var _hat := {}                # was das Deck kann, fuer die Bewertung

var _spaeter := 1.0           # wie viel die Zukunft in diesem Zug zaehlt. Fest fuer den ganzen Zug, sonst scheut er jeden Treffer
var _angriffe := 0            # so viele Angriffe hat das Deck
func _zaehl_angriffe(deck: Array) -> int: return deck.reduce(func(s: int, c: Dictionary) -> int: return s + (1 if Blatt.daten(c.id).art == "angriff" else 0), 0)
func _zaehle(id: String, was: String, n := 1) -> void: protokoll[was][id] = protokoll[was].get(id, 0) + n

# --- Kampf ---
func kaempfe(k: Kampf, deck: Array, art_ := "kampf") -> void:
	_hat = {}; _trank = TRANKWERT[art_] * (0.6 if k.traenke.size() > 2 else 1.0)
	for a: String in ERTRAG: for c: Dictionary in deck: if c.id in ERTRAG[a]: _hat[a] = _hat.get(a, 0) + 1
	_angriffe = _zaehl_angriffe(deck); antworte(k)
	while k.ausgang == "":
		if schau.is_valid(): schau.call(null, k)
		if art == "zufall": _wuerfle(k)
		else: _plane(k)
		if k.ausgang == "": k.beende_zug(_behalte(k)); antworte(k)
		if k.zug > 60: k.verliere(9999)
## Beantwortet alle offenen Auswahlen: Schlechtes weg, Gutes her. Wer wuerfelt, nimmt irgendetwas
func antworte(k: Kampf) -> void:
	while not k.wahl.is_empty():
		var a := antwort(k.wahl[0]) if k.wahl[0].was != "peilung" else _ordne(k, k.wahl[0].karten); if not k.loese_wahl(a): push_error("Auswahl nicht beantwortet: " + str(k.wahl[0])); return
func antwort(q: Dictionary) -> Array:
	var o := range(q.karten.size()); var a := []
	if art == "zufall": o.sort_custom(func(_x: int, _y: int) -> bool: return false); var ab := w.randi_range(0, o.size() - 1); for i in w.randi_range(q.min, q.max): a.append((ab + i) % o.size())
	elif q.was in Glut.HANDWAHL + ["asche"]: o.sort_custom(func(x: int, y: int) -> bool: return _feuerwahl(q.was, q.karten[x]) > _feuerwahl(q.was, q.karten[y])); a = o.slice(0, q.max)
	elif q.was == "vorausschau": a = o.filter(func(i: int) -> bool: return kartenguete(q.karten[i]) < 2.5)
	else: o.sort_custom(func(x: int, y: int) -> bool: return kartenguete(q.karten[x]) > kartenguete(q.karten[y]) if q.was != "verbrauche_hand" else kartenguete(q.karten[x]) < kartenguete(q.karten[y])); a = o.slice(0, q.max)
	return a
## Peilung: Was sie als Naechstes zieht, soll gut sein und im naechsten Zug aufgehen. Gewuerfelt wird, wo es nur um die Vorausschau geht
func _ordne(k: Kampf, karten: Array) -> Array:
	var o := range(karten.size()); if art == "zufall": o.shuffle(); return o
	var gut := karten.map(func(c: Dictionary) -> float: return kartenguete(c)); o.sort_custom(func(x: int, y: int) -> bool: return gut[x] > gut[y])
	if art == "gierig" or _sucht or karten.size() <= Kampf.ZIEHEN: return o
	# plan und meister: Die beste Fuenferhand unter den angepeilten, die im naechsten Zug aufgeht
	var soll := k.naechstes_soll(); var b: Array = o.slice(0, 5); var bp := -99.0; var n := mini(karten.size(), 8)
	for maske in range(1, 1 << n):
		var l := []; for i in n: if maske & (1 << i): l.append(o[i])
		if l.size() != 5: continue
		var p := 0.0; for i: int in l: p += gut[i]
		if _geht_auf(l.map(func(i: int) -> int: return k.zahl(karten[i])), soll): p += 5.0
		if p > bp: bp = p; b = l
	return b + o.filter(func(i: int) -> bool: return not i in b)
## Gibt es Karten darunter, deren Zahlen zusammen genau das Soll ergeben?
static func _geht_auf(zahlen: Array, soll: int) -> bool:
	if soll <= 0: return false
	var da := 1; for n: int in zahlen: if n > 0: da |= da << n
	return (da & (1 << soll)) != 0
var _sucht := false
func kartenguete(c: Dictionary) -> float: return (3.0 if _hat.get("staub", 0) > 1 else -1.0) if c.id == "staub" else -2.0 if c.id in ["schutt", "verdeckt"] else WERT[c.id] + (1.0 if c.plus else 0.0) + (0.5 if passt(c.id) else 0.0)
## Jost: Welche Karte soll heisser werden, in den Meiler, aus dem Feuer oder hinein?
func _feuerwahl(was: String, c: Dictionary) -> float:
	var g := Glut.stufe(c)
	match was:
		"anfachen": return _kraft(c, g + 1) - _kraft(c, g) + g * 0.1
		"zange": return g * 5.0 + _kraft(c, g)
		"abschrecken": return g * 5.0 - _kraft(c, g)
		"einlegen", "langer_brand", "meisterstueck": return _kraft(c, 3) + Blatt.D[c.id].kosten * 2.0 - g * 1.0
		"verbrenne": return -kartenguete(c) + g * 0.3
	return _kraft(c, 3) + kartenguete(c) * 0.2
## Was eine Karte bei dieser Glut ungefaehr ausrichtet, in Lebenspunkten
func _kraft(c: Dictionary, g: int) -> float:
	if Blatt.hindernis(c.id): return -1.0
	var hw := Blatt.haupt(c); if hw == "": return WERT.get(c.id, 0) * 0.5 + g * 1.0
	return int(Blatt.werte(Glut.kalt(c))[hw]) * (1.0 + Blatt.GLUT_JE * mini(g, 3)) * (0.36 if Blatt.daten(c.id).art == "angriff" else 0.45) * (1.6 if Blatt.daten(c.id).ziel == "alle" else 1.0)
func _wuerfle(k: Kampf) -> void:
	if k.held == "pirmin":
		for q in 6: if k.kann_fliegen() and w.randf() < 0.6: var o := _flugziele(k, w.randi_range(0, k.voegel.size() - 1)); if not o.is_empty(): var f: Array = o[w.randi_range(0, o.size() - 1)]; k.fliege(f[0], f[1], f[2]); antworte(k)
		for i in k.lebende(): if k.kann_fangen(i) and w.randf() < 0.5: k.fange(i)
	if k.held == "jost" and w.randf() < 0.3: k.ins_feuer(w.randi_range(0, maxi(k.hand.size() - 1, 0)), k.lebende()[0]); antworte(k)
	while k.ausgang == "":
		if k.kann_irren() and w.randf() < 0.1: k.irre(); antworte(k)
		if k.kann_oben() and w.randf() < 0.5: k.spiele_oben(k.lebende()[0]); antworte(k)
		if k.ausgang != "": return
		var o := []
		for i in k.hand.size(): if k.kann(i): o.append(i)
		if k.traenke.size() > 0 and w.randf() < 0.1: k.trinke(0, k.lebende()[0]); antworte(k)
		if o.is_empty() or k.ausgang != "": return
		var l := k.lebende(); k.spiele(o[w.randi_range(0, o.size() - 1)], l[w.randi_range(0, l.size() - 1)]); antworte(k)
func _behalte(k: Kampf) -> Array:
	if k.held == "jost": var f := k.hand.filter(func(c: Dictionary) -> bool: return Glut.stufe(c) == 3 and not Blatt.hindernis(c.id)); f.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _kraft(a, 3) > _kraft(b, 3)); return f.slice(0, k.taschen()).map(func(c: Dictionary) -> int: return c.nr)
	var l := k.hand.filter(func(c: Dictionary) -> bool: return not Blatt.hindernis(c.id)); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _haltewert(a) > _haltewert(b))
	return l.slice(0, k.taschen()).map(func(c: Dictionary) -> int: return c.nr)
func _haltewert(c: Dictionary) -> float: return WERT.get(c.id, 0) + (1.0 if c.plus else 0.0) + Blatt.kosten(c) * 0.5
## echt = false: nur durchgespielt, nichts davon wird gezaehlt
func _plane(k: Kampf, echt := true) -> void:
	var runden := 0
	while k.ausgang == "":
		var weg := _suche(k); if weg.is_empty(): return
		runden += 1; if runden > 60: print("HAENGT ", [k.zug, k.gespielt, k.h, k.hand.map(func(c: Dictionary) -> String: return c.id), k.traenke, k.schichten, k.gegner.map(func(g: Dictionary) -> String: return "%s %d" % [g.id, g.leben]), weg]); return
		for s: Array in weg:
			# Karten ueber ihre Kennung wiederfinden, die Reihenfolge der Hand kann sich aendern
			var n := -1
			if s[0] == "arm": k.hebe_arm(s[2]); _merke(echt, "arm", "gespielt"); continue
			if s[0] == "feuer": k.ins_feuer(s[1], s[2]); antworte(k); _merke(echt, "feuer", "gespielt"); break
			if s[0] == "irre": k.irre(); antworte(k); _merke(echt, "irre", "gespielt"); break
			if s[0] == "oben": _merke(echt, k.zieh[-1].id, "gespielt"); k.spiele_oben(s[2]); antworte(k); break
			if s[0] == "flug":
				var da := k.hand.size(); if not k.fliege(s[1], s[2], s[3]): break
				antworte(k); _merke(echt, "flug", "gespielt"); if k.ausgang != "" or k.hand.size() != da: break
				continue
			if s[0] == "fang": k.fange(s[2]); _merke(echt, "fang", "gespielt"); break
			if s[0].begins_with("!"): k.trinke(k.traenke.find(s[0].substr(1)), s[2]); antworte(k); _merke(echt, s[0], "gespielt"); break
			for i in k.hand.size(): if _kenn(k.hand[i]) == s[1] and k.kann(i): n = i; break
			if n < 0 or not k.kann(n): break
			var vorher := k.hand.size(); var id: String = s[0]
			if not k.spiele(n, s[2]): break
			_merke(echt, id, "gespielt"); if not k.wahl.is_empty(): antworte(k); break
			if k.ausgang != "" or k.hand.size() != vorher - 1: break       # etwas gezogen: neu nachdenken
func _merke(echt: bool, id: String, was: String) -> void: if echt: _zaehle(id, was)
func _suche(k: Kampf) -> Array: var vor := _sucht; _sucht = true; var o := _suche_(k); _sucht = vor; return o
func _suche_(k: Kampf) -> Array:
	_spaeter = clampf(k.lebende().reduce(func(s: int, i: int) -> int: return s + int(k.gegner[i].leben), 0) / k.f_leben / 45.0, 0.2, 1.0)
	var a := k.kopie(w.randi()); var da_ := a.obere(); da_.reverse(); a.zieh = a.zieh.slice(0, a.zieh.size() - da_.size()); a.mische(a.zieh); a.zieh.append_array(da_); var bester := bewerte(a); var weg := []; var strahl := [[a, [], bester]]; var breite: int = STRAHL[art]
	var wann := 0; var alle := [strahl[0]]
	for t in TIEFE:
		var neu := []; var da := {}
		var platz := -1
		for s: Array in strahl:
			platz += 1; var b: Kampf = s[0]; if b.ausgang != "": continue
			var schon := {}
			for i in b.traenke.size():
				var id: String = b.traenke[i]; if schon.has(id) or not b.kann_trinken(i): continue
				schon[id] = true
				for ziel: int in b.lebende() if Traenke.D[id].ziel == "einer" else [-1]: var d := b.kopie(w.randi()); d.trinke(i, ziel); antworte(d); neu.append([d, s[1] + [["!" + id, false, ziel]], bewerte(d)])
			if t == 0 and b.kann_arm(): for ziel: int in b.lebende(): if ziel != b.h.arm and not b.absicht(ziel).hiebe.is_empty(): var d := b.kopie(w.randi()); d.hebe_arm(ziel); neu.append([d, s[1] + [["arm", "", ziel]], bewerte(d)])
			if t == 0 and b.held == "jost" and b.h.feuer_weg == 0: for i in b.hand.size(): if b.kann_feuer(i) and not schon.has("f" + _kenn(b.hand[i])):
				var c: Dictionary = b.hand[i]; schon["f" + _kenn(c)] = true; var preis := FEUERPREIS + (float(WERT[c.id]) - 2.0) * FEUERKARTE + (12.0 if Blatt.daten(c.id).art == "angriff" and _angriffe <= 5 else 0.0)
				for ziel: int in b.lebende() if Blatt.daten(c.id).ziel == "einer" else [-1]: var d := b.kopie(w.randi()); if d.ins_feuer(i, ziel): antworte(d); d.zaehl["bot_preis"] = preis; neu.append([d, s[1] + [["feuer", i, ziel]], bewerte(d)])
			if b.kann_irren(): var d := b.kopie(w.randi()); d.irre(); antworte(d); d.zaehl["bot_preis"] = float(d.zaehl.get("bot_preis", 0.0)) + IRRPREIS; neu.append([d, s[1] + [["irre", "", -1]], bewerte(d)])
			if b.kann_oben(): for ziel: int in b.lebende() if Blatt.daten(b.zieh[-1].id).ziel == "einer" else [-1]: var d := b.kopie(w.randi()); d.spiele_oben(ziel); antworte(d); neu.append([d, s[1] + [["oben", "", ziel]], bewerte(d)])
			if b.held == "pirmin":
				for ziel in b.lebende(): if b.kann_fangen(ziel): var d := b.kopie(w.randi()); d.fange(ziel); neu.append([d, s[1] + [["fang", "", ziel]], bewerte(d)])
				# Fluege hintereinander nur in fester Reihenfolge und nie zweimal derselbe Vogel, sonst sucht er tausendmal dasselbe
				var zuletzt: int = s[1][-1][1] if not s[1].is_empty() and s[1][-1][0] == "flug" else -1
				if b.kann_fliegen() and platz < (3 if art == "meister" else 1): for v in range(zuletzt + 1, b.voegel.size()):
					var gleiche := "kaefig" if b.voegel[v].ort == Schwarm.KAEFIG else "v%d %d %d" % [b.voegel[v].kraft, b.voegel[v].ort, b.voegel[v].karte]; if schon.has(gleiche): continue
					schon[gleiche] = true
					for f: Array in _flugziele(b, v):
						var d := b.kopie(w.randi()); d.fliege(f[0], f[1], f[2]); antworte(d); var p := bewerte(d); var h := hash([snappedf(p, 0.01), d.h.licht, d.hand.size()]); if da.has(h): continue
						da[h] = true; neu.append([d, s[1] + [["flug", f[0], f[1], f[2]]], p])
			for i in b.hand.size():
				var c: Dictionary = b.hand[i]; if not b.kann(i): continue
				var kn := _kenn(c); if schon.has(kn): continue
				schon[kn] = true
				for ziel: int in b.lebende() if Blatt.daten(c.id).ziel == "einer" else [-1]:
					var d := b.kopie(w.randi()); d.spiele(i, ziel); antworte(d); var p := bewerte(d); var h := hash([snappedf(p, 0.01), d.h.licht, d.hand.size()])
					if da.has(h): continue
					da[h] = true; neu.append([d, s[1] + [[c.id, kn, ziel]], p])
		if neu.is_empty(): break
		neu.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2]); strahl = neu.slice(0, breite); if art == "experte": alle.append_array(strahl)
		if strahl[0][2] > bester + 0.001: bester = strahl[0][2]; weg = strahl[0][1]; wann = t
		elif art == "gierig" or (k.held == "pirmin" and t - wann >= 3): break      # bei Pirmin sind es sonst zu viele Zuege, die nichts mehr bringen
	return weg if art != "experte" or bester >= 1000.0 else _durchspielen(alle, weg)
## Nimmt die besten Lagen am Zugende, spielt jede mehrmals zwei Runden weiter und gibt den Weg zurueck, der im Schnitt am besten ausgeht
func _durchspielen(alle: Array, weg: Array) -> Array:
	var wie: Array = PROBEN_PIRMIN if alle[0][0].held == "pirmin" else PROBEN
	alle.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2]); var da := {}; var l := []
	for s: Array in alle:
		var h := snappedf(s[2], 0.05); if da.has(h) or s[0].ausgang != "" or s[2] < alle[0][2] - 7.0: continue
		da[h] = true; l.append(s); if l.size() >= wie[0]: break
	if l.size() < 2 or _spaeter <= 0.2: return weg      # fast gewonnen, da lohnt das Nachspielen nicht
	var spaeter := _spaeter; art = "gierig"; var bp := -9999.0; var o := weg; var saaten := []; for m in wie[1]: saaten.append(w.randi())
	for s: Array in l:
		var p := 0.0
		for m in wie[1]:
			var d: Kampf = s[0].kopie(saaten[m]); var oben := d.obere(); oben.reverse(); d.zieh = d.zieh.slice(0, d.zieh.size() - oben.size()); d.mische(d.zieh); d.zieh.append_array(oben)
			for n in wie[2]:
				d.beende_zug(_behalte(d)); if d.ausgang == "": antworte(d); _plane(d, false)
				if d.ausgang != "": break
			p += d.h.leben + d.traenke.size() * _trank + 4.0 if d.ausgang == "sieg" else -150.0 if d.ausgang == "tod" else bewerte(d)
		p /= wie[1]; if s[1] == weg: p += RUCK
		if p > bp: bp = p; o = s[1]
	art = "experte"; _spaeter = spaeter; return o

## Wohin dieser Vogel jetzt kann: der schwaechste und der staerkste Gegner, Pirmin, der Kaefig und fuer den staerksten Vogel die Handkarte, der er am meisten bringt
func _flugziele(k: Kampf, v: int) -> Array:
	var o := []; var l := k.lebende(); var a: int = l[0]; var b: int = l[0]
	for i in l: if k.gegner[i].leben < k.gegner[a].leben: a = i
	for i in l: if k.gegner[i].leben > k.gegner[b].leben: b = i
	for i: int in [a, b, Schwarm.PIRMIN, Schwarm.KAEFIG] if a != b else [a, Schwarm.PIRMIN, Schwarm.KAEFIG]: if k.geht(v, i): o.append([v, i, 0])
	if v != k.staerkster(k.draussen()): return o
	var bp := -1.0; var nr := -1; for c: Dictionary in k.hand: if k.geht(v, Schwarm.KARTE, c.nr): var p := _singwert(c); if p > bp: bp = p; nr = c.nr
	if nr >= 0: o.append([v, Schwarm.KARTE, nr])
	return o
func _singwert(c: Dictionary) -> float: return (int(Blatt.werte(c).get("m", 1)) * (2.0 if Blatt.daten(c.id).ziel == "alle" else 1.0) if Blatt.haupt(c) != "" else 0.5) + Blatt.kosten(c) * 0.1 + WERT.get(c.id, 0) * 0.02
func _kenn(c: Dictionary) -> String: return ("~%d " % c.sang if c.has("sang") else "") + c.id + ("+" if c.plus else "") + ("!" if c.has("befehl") else "") + ("x" if c.has("stempel") else "") + "^".repeat(Glut.stufe(c)) + ("g" if c.has("geschenkt") else "") + ("o" if c.has("einmal") or c.has("ernte") else "")
## Wie gut ist die Lage, wenn der Zug jetzt endet? Einheit: ungefaehr ein Lebenspunkt
func bewerte(k: Kampf) -> float:
	if k.ausgang == "sieg": return 1000.0 + k.h.leben
	if k.ausgang == "tod": return -1000.0
	if k.held == "pirmin":      # was die Voegel am Zugende tun, steht schon fest
		var frei: int = k.h.fluege; k = k.kopie(1); k.loese("zugende"); if k.ausgang == "": k._schwarm_am_zugende()
		if k.ausgang == "sieg": return 1000.0 + k.h.leben
		k.h.fluege = frei
	var droht: int = maxi(k.drohender_schaden() - int(k.h.deckung), 0); var st := k.stuetzen.duplicate(); var rest := droht
	while rest > 0 and not st.is_empty():
		if st[0] > rest: st[0] -= rest; rest = 0
		else: rest -= st[0]; st.pop_front()
	var p: float = -rest * (1.0 + 12.0 / maxf(k.h.leben, 1.0)); if rest >= k.h.leben: p -= 500.0
	p += k.h.leben + k.h.beute * 0.1 + k.traenke.size() * _trank + k.h.echo * 5.0 + k.h.morgen_licht * 3.0 + k.h.morgen_karten * 1.5 - k.h.zehrung * 2.2 - k.h.rost * 1.5 - k.h.frost * 1.5
	p += minf(maxi(int(k.h.deckung) - k.drohender_schaden(), 0), k.schichten.get("festung", 0)) * 0.5
	var fl := k.f_leben; var masse := 0.0; if k.h.arm >= 0: p -= ARMPREIS[mini(k.h.stein, 4)]
	p += k.h.nein * 6.0 - k.h.stein * 0.5
	var eile := 1.0 + minf(maxi(k.zug - 5, 0) * EILE, 2.0)
	for i in k.lebende():
		var g := k.gegner[i]; var lp: int = g.leben + (0 if g.wieder else int(g.max) * k.eigen(i, "kehrt_wieder") / 100); masse += lp; p -= ((lp + g.deckung * 0.5) * 0.36 / fl + 3.0) * eile + g.wucht * 0.8; p += minf(g.muerbe, 4) * 1.6 + minf(maxi(g.blendung - 1, 0), 3) * 1.8 - g.karten.size() * 1.0
		if g.risse > 0: p += minf(g.risse * (1.0 if _hat.get("risse", 0) > 0 else 0.25), g.leben * RISSDECKEL) / fl
	var bleibt := clampf(masse / fl / 45.0, 0.2, 2.2)
	var weg: int = 0 if k.m("splittert_nie", false) else maxi(2 - int(k.schichten.get("zimmerung", 0)), 0)
	for n: int in st: p += maxf(n - weg, 0) * 0.42 + (0.8 if _hat.get("stuetzen", 0) > 0 else 0.2)
	for s: String in k.schichten: p += SCHICHTWERT[s] * bleibt * (1.0 if k.schichten[s] < 3 else 1.3)
	p += k.h.wucht * 4.0 * bleibt + k.h.licht * 0.05
	var staub := Ader.staub_in(k.ablage) + Ader.staub_in(k.zieh)
	p -= (k.ablage.count(Ader.SCHUTT) + k.zieh.count(Ader.SCHUTT)) * 0.7 + staub * (0.15 if _hat.get("staub", 0) > 1 else 0.7)
	var hs := Ader.staub_in(k.hand); if k.m("staub_bleibt", false) and hs > 0: p += hs * 0.8 if _hat.get("staub", 0) > 0 else -hs * 1.0
	if k.held == "jost": return p + _bewerte_glut(k)
	if k.held == "hedwig": p += _bewerte_mass(k, bleibt)
	if k.held == "pirmin": p += _bewerte_schwarm(k, bleibt)
	for c: Dictionary in k.hand: if not Blatt.hindernis(c.id): p += WERT.get(c.id, 0) * 0.06
	return p
## Was auf Josts Hand, im Meiler und in der Luft liegt, wirkt erst spaeter
func _bewerte_glut(k: Kampf) -> float:
	var p := -float(k.zaehl.get("bot_preis", 0.0)); var spaeter := _spaeter; var taschen := k.taschen()
	for c: Dictionary in k.hand:
		if Blatt.hindernis(c.id): p -= 0.4; continue
		var g := Glut.stufe(c); if g == 3 and not c.has("halt"):
			if taschen > 0: taschen -= 1; p += _kraft(c, 3) * HALTEN * 0.6 * spaeter; continue
			else: p += _hat.get("rauch", 0) * 0.15 - 0.5; continue
		p += _kraft(c, g + 1) * HALTEN * spaeter
	p -= maxf(k.hand.size() - 7, 0.0) * 1.2
	for q: Dictionary in k.meiler: p += (_kraft(q.karte, 3) + 1.5 * Blatt.D[q.karte.id].kosten) * SCHICHTEN * spaeter * (1.0 - 0.1 * q.zuege) * (2.0 if q.karte.has("doppelt") else 1.0)
	p += minf(k.h.rauch / 2, 8) * (0.7 + 0.1 * _hat.get("rauch", 0)) * spaeter + minf(k.zaehl.get("verbrannt", 0), 8) * 0.1; return p - (1.5 if k.blind() else 0.0)

## Festpunkte zahlen sich ueber den Rest des Kampfes aus, offene Karten im naechsten Zug
func _bewerte_mass(k: Kampf, bleibt: float) -> float:
	var p: float = -float(k.zaehl.get("bot_preis", 0.0)) + k.h.sicher * 3.0 + k.h.morgen_soll * 0.7 + mini(k.offen(), 6) * OFFENWERT
	for i in k.lebende(): p += k.gegner[i].fest * FESTWERT * (1.0 if _hat.get("festpunkt", 0) > 1 else 0.7) * minf(bleibt, 1.2) * clampf(k.gegner[i].leben / k.f_leben / 25.0, 0.15, 1.0)
	if art != "gierig" and k.h.licht > 0 and _geht_auf(k.hand.map(func(c: Dictionary) -> int: return k.kosten(c)), k.h.licht): p += LANDEWERT
	return p

## Kraft zahlt sich in jedem Zug aus, der noch kommt. Ein Flug ist nur etwas wert, solange noch jemand umziehen kann
func _bewerte_schwarm(k: Kampf, bleibt: float) -> float:
	var p: float = minf(k.h.fluege, k.voegel.size()) * FLUGWERT; var s := 0.0; for v: Dictionary in k.voegel: s += int(v.kraft) + 0.5
	if s > 8.0: s = 8.0 + 8.0 * (1.0 - exp((8.0 - s) / 8.0))      # Mehr hilft immer weniger, und der Wert haengt nur halb am Leben der Gegner. Sonst hortet er: Jeder Treffer wuerde die eigenen Voegel entwerten
	p += s * KRAFTWERT * (0.5 + 0.5 * minf(bleibt, 1.6))
	for c: Dictionary in k.hand: if c.has("sang"): p += int(c.sang) * _singwert(c) * GESANGWERT * _spaeter
	for g: Dictionary in k.gefangen: p += FANGWERT[0] + int(g.n) * FANGWERT[1]
	return p

# --- Ausserhalb des Kampfes ---
func passt(id: String) -> bool:
	if vorliebe.is_empty(): return true
	for a: String in Blatt.daten(id).ader: if not a in vorliebe: return false
	return true
func kartenwert(c: Dictionary, deck: Array) -> float:
	if not passt(c.id): return -1.0
	var p: float = WERT[c.id] + (1.5 if c.plus else 0.0); var gleich := 0; var q := {}; var er := {}
	for d: Dictionary in deck:
		if d.id == c.id: gleich += 1
		for a: String in QUELLE: if d.id in QUELLE[a]: q[a] = q.get(a, 0) + 1
		for a: String in ERTRAG: if d.id in ERTRAG[a]: er[a] = er.get(a, 0) + 1
	if not vorliebe.is_empty() and not Helden.ader_von(vorliebe[0]) in ["marthe", "pirmin"] and Blatt.daten(c.id).art == "angriff": p += clampf((deck.size() * 0.45 - _zaehl_angriffe(deck)) * 0.7, 0.0, 2.5)      # Jost wirft gern Angriffe ins Feuer, die muessen nachkommen
	p -= gleich * (0.8 if Blatt.daten(c.id).art != "schicht" else 1.5)
	if not vorliebe.is_empty():
		for a: String in QUELLE: if c.id in QUELLE[a]: p += clampf(er.get(a, 0) * 1.5 - q.get(a, 0) + 1.0, -2.0, 1.5)
		for a: String in ERTRAG: if c.id in ERTRAG[a]: p += clampf(q.get(a, 0) * 0.7 - er.get(a, 0), -2.0, 2.0)
	return p - maxf(deck.size() - 18, 0) * 0.35
func waehle(karten: Array, deck: Array) -> int:
	if vorliebe.is_empty(): return w.randi_range(0, karten.size() - 1) if deck.size() < 24 else -1
	var b := -1; var bp := 4.4
	for i in karten.size(): var p := kartenwert(karten[i], deck); if p > bp: bp = p; b = i
	return b
func _wegwert(l: Lauf, e: int, s: int, tief: int) -> float:
	var k: Dictionary = l.plan[e][s]; var anteil := float(l.leben) / l.leben_max; var p := 0.0
	match k.art:
		"brocken": p = 3.5 if anteil > mut and l.kaempfe > 3 else -3.0
		"fuellort": p = 1.5 + (1.0 - anteil) * 3.0
		"troedler": p = 2.5 if l.lohn > 140 else 0.5
		"schrein": p = 1.6
		"fund": p = 1.2
		"kampf": p = 1.4 if anteil > 0.5 else -0.5
	if tief <= 0 or k.nach.is_empty(): return p
	var b := -99.0
	for n: int in k.nach: b = maxf(b, _wegwert(l, e + 1, n, tief - 1))
	return p + b * 0.8
func _liebste(l: Lauf) -> String:
	if l.angebot.wahl.filter(func(a: String) -> bool: return a in vorliebe).is_empty(): return l.angebot.wahl[0]
	for a: String in l.adern(): if a in vorliebe and a in l.angebot.wahl: return a
	return l.angebot.wahl.filter(func(a: String) -> bool: return a in vorliebe)[0]
func _schlechteste(l: Lauf) -> int:
	var b := 0; var bp := 99.0; var knapp := _zaehl_angriffe(l.deck) < l.deck.size() * 0.42      # wer kaum noch zuschlagen kann, gibt keinen Angriff her
	for i in l.deck.size(): var p: float = WERT[l.deck[i].id] + (2 if l.deck[i].plus else 0) + (0.0 if passt(l.deck[i].id) else -1.5) + (1.6 if knapp and Blatt.daten(l.deck[i].id).art == "angriff" else 0.0); if p < bp: bp = p; b = i
	return b
func _beste(l: Lauf) -> int:
	var b := 0; var bp := -99.0
	for i: int in l.waehlbar("verdoppeln"): var p := kartenwert(l.deck[i], []) + (1.0 if l.deck[i].plus else 0.0); if p > bp: bp = p; b = i
	return b
func _schaerfste(l: Lauf) -> int:
	var b := -1; var bp := -1.0
	for i in l.deck.size(): if not l.deck[i].plus and not Blatt.hindernis(l.deck[i].id): var p: float = WERT[l.deck[i].id]; if p > bp: bp = p; b = i
	return b

## Was eine Wirkung aus einem Fund ungefaehr wert ist, in Lebenspunkten
func _fundwert(l: Lauf, t: Array) -> float:
	var not_ := 1.0 + 1.5 * (1.0 - float(l.leben) / l.leben_max)
	match t[0]:
		"lohn": return int(t[1]) * 0.11
		"leben": return -99.0 if l.leben + int(t[1]) < 12 else int(t[1]) * not_
		"heile": return minf(t[1], l.leben_max - l.leben) * 0.8
		"heile_p": return minf(l.leben_max * int(t[1]) / 100, l.leben_max - l.leben) * 0.8
		"max": return int(t[1]) * 1.6
		"erz": return int(t[1]) * 0.5
		"relikt": return 15.0
		"relikt_weg": return -14.0
		"fluch": return -10.0
		"herz": return 9.0
		"warm": return 11.0
		"trank": return 5.0 * minf(t[1], l.guertel() - l.traenke.size())
		"trank_weg": return -5.0
		"karten", "karte_rang": return 7.0
		"karte": return 3.0
		"schaerfe": return 5.0 * int(t[1])
		"wahl": return {"schaerfen": 7.0, "entfernen": 7.0, "verdoppeln": 6.0, "tauschen": 6.0}[t[1]] * (float(t[2]) if t.size() > 2 else 1.0)
		"kampf": return -14.0 * not_ + 12.0
		"glueck":
			var a := 0.0; var b := 0.0
			for u: Array in t[2]: a += _fundwert(l, u)
			for u: Array in t[3]: b += _fundwert(l, u)
			return a * int(t[1]) / 100.0 + b * (1.0 - int(t[1]) / 100.0)
	return 0.0
func _fundwahl(l: Lauf) -> int:
	var f := l.fund(); var b := f.wahl.size() - 1 as int; var bp := -999.0
	for i in f.wahl.size():
		if not l.fund_geht(i): continue
		var p := 0.0; for t: Array in f.wahl[i].tun: p += _fundwert(l, t)
		if p > bp: bp = p; b = i
	return b
## auf = ab dieser Sohle faehrt er nach dem Waechter auf, wenn er angeschlagen ist
func run(saat: int, bis_sohle := 12, ausbau := {}, auf := 99, start := {}) -> Lauf:
	w.seed = saat * 7919 + 13; return weiter(Lauf.neu(saat, ausbau, start), bis_sohle, auf)
## Spielt einen begonnenen Abstieg zu Ende
func weiter(l: Lauf, bis_sohle := 12, auf := 99) -> Lauf:
	while l.phase != "ende":
		if schau.is_valid(): schau.call(l, null)
		match l.phase:
			"weg":
				var o := l.moeglich(); var b: int = o[0]; var bp := -999.0
				if art == "zufall": b = o[w.randi_range(0, o.size() - 1)]
				elif l.etage < Weg.ETAGEN - 1:
					for s: int in o: var p := _wegwert(l, l.etage + 1, s, 6); if p > bp: bp = p; b = s
				l.gehe(b)
			"kampf":
				var k := l.beginne_kampf(true); _zaehle("stein_%d_%d" % [l.sohle, l.stein], "gesehen"); var vor := l.leben; var n := "%d %s" % [l.sohle, "+".join(l.angebot.gegner)]; var kn: String = l.kampfart(); kaempfe(k, l.deck, kn); l.beende_kampf(k)
				var g: Array = protokoll.gegner.get(n, [0, 0, 0, 0, "leicht" if kn == "kampf" and l.etage < 3 else kn, 0, 0]); g[0] += 1; g[1] += vor - k.h.leben; g[2] += 1 if k.ausgang == "tod" else 0; g[3] += k.zug; g[5] += k.h.max; g[6] += 1 if k.zug > 25 else 0; protokoll.gegner[n] = g
			"beute":
				if art != "zufall" and l.wuehlen > 0 and l.angebot.lohn > 0 and not vorliebe.is_empty() and waehle(l.angebot.karten, l.deck) < 0: l.wuehle()
				var n := waehle(l.angebot.karten, l.deck) if art != "zufall" else w.randi_range(-1, l.angebot.karten.size() - 1)
				for c: Dictionary in l.angebot.karten: _zaehle(c.id, "gesehen")
				if n >= 0: _zaehle(l.angebot.karten[n].id, "gewaehlt")
				l.nimm_beutetrank(); l.nimm_beute(n)
			"schlussstein": l.nimm_schlussstein(_liebste(l) if not vorliebe.is_empty() else l.angebot.wahl[w.randi_range(0, l.angebot.wahl.size() - 1)])
			"truhe": l.nimm_truhe()
			"segen":
				var b := 0; var bp := -999.0
				for i in l.angebot.wahl.size():
					var p := 0.0; for t: Array in l.angebot.wahl[i].tun: p += _fundwert(l, t) if t[0] != "lohn" else maxf(t[1], -l.lohn) * 0.11
					if p > bp: bp = p; b = i
				b = w.randi_range(0, l.angebot.wahl.size() - 1) if art == "zufall" else b; l.nimm_segen(b); _zaehle("segen %d" % b, "gewaehlt")
			"schrein": l.nimm_schrein(("opfern" if l.angebot.opfer != "" else "verdoppeln") if art != "zufall" or l.angebot.opfer == "" else ["opfern", "fluch", ""][w.randi_range(0, 2)])
			"rast":
				var s := _schaerfste(l); var weg := _schlechteste(l)
				if l.kann_abschlagen() and ((l.stein >= abschlag or l.brand >= Glut.BRAND_MAX or l.abweichung >= Mass.ABW_MAX) and l.leben > l.leben_max * 0.7 if art != "zufall" else w.randf() < 0.3): l.schlage_ab(); _zaehle("abgeschlagen", "gewaehlt")
				elif art != "zufall" and l.kann_saeubern() and WERT[l.deck[weg].id] < 0 and l.leben > l.leben_max * 0.6: l.saeubere()
				elif s >= 0 and (l.leben > l.leben_max * (RASTVOR if l.etage >= Weg.ETAGEN - 1 else RAST) or not l.kann_rasten()): l.schaerfe(s)
				elif l.kann_rasten(): l.raste()
				else: l.geh_weiter()
			"handel":
				if art != "zufall":
					if l.entferne(_schlechteste(l)): pass
					for i in range(l.angebot.waren.size() - 1, -1, -1):
						var x: Dictionary = l.angebot.waren[i]; if x.was == "relikt" or (l.lohn > 90 if x.was == "trank" else kartenwert(x, l.deck) >= 7.5): l.kaufe(i)
				l.verlasse()
			"fund":
				var i := _fundwahl(l)
				if art == "zufall": i = w.randi_range(0, l.fund().wahl.size() - 1); i = i if l.fund_geht(i) else l.fund().wahl.size() - 1
				_zaehle("%s %d" % [l.angebot.id, i], "gewaehlt"); l.waehle_fund(i)
			"auswahl":
				var o := l.waehlbar(l.angebot.tun); var i: int = o[w.randi_range(0, o.size() - 1)]
				if art != "zufall": i = _schaerfste(l) if l.angebot.tun == "schaerfen" else _schlechteste(l) if l.angebot.tun in ["entfernen", "tauschen"] else _beste(l)
				l.waehle_karte(i)
			"wende": if l.sohle >= bis_sohle or (l.sohle >= auf and l.leben < l.leben_max * 0.7): l.fahre_auf()
			else: l.tiefer(_herz(l))
			"herzstueck": l.nimm_herzstueck(_herz(l))
			"verwerfung":
				var v: Array = l.angebot.wahl.duplicate(); if art != "zufall": v.sort_custom(func(x: String, y: String) -> bool: return HARMLOS.find(x) < HARMLOS.find(y))
				l.nimm_verwerfung(v[0] if art != "zufall" else v[w.randi_range(0, v.size() - 1)])
	return l
## Das beste Herzstueck im Angebot, "" = lieber keines
func _herz(l: Lauf) -> String: var h: Array = l.angebot.wahl.duplicate(); h.sort_custom(func(a: String, b: String) -> bool: return HERZWERT[a] > HERZWERT[b]); return h[0] if not h.is_empty() and HERZWERT[h[0]] > 0 else ""
