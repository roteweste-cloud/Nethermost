class_name Andenken
## Was sich in der Kaue ansammelt, wenn man Faehrten abholt. Nur zum Anschauen, es macht nichts leichter.
## Je Gruppe ein kleines nach etwa einem Drittel und ein grosses, wenn alles abgeholt ist. n = so viele abgeholte Faehrten der Gruppe, 0 = alle.
const GRUPPEN := {
	"tiefe": {"name": "Tiefe", "bild": "weg/abstieg", "faehrten": ["erste_fahrt", "zweite_sohle", "tageslicht", "dritte_sohle", "im_dunkeln", "vierte_sohle", "heimweh", "fuenfte_sohle", "sechste_sohle", "achte_sohle", "zehnte_sohle", "druck_5", "druck_10", "druck_20"]},
	"kampf": {"name": "Kampf", "bild": "weg/kampf", "faehrten": ["zehn_kaempfe", "erster_waechter", "harter_schlag", "flinke_haende", "aufgeraeumt", "drei_brocken", "unversehrt", "drei_waechter", "brennende_brocken", "sechs_waechter", "fluchtraegerin", "wirbelwind", "bergsturz", "zehn_brocken", "unberuehrbar", "acht_waechter", "hundert", "kehraus"]},
	"handwerk": {"name": "Handwerk", "bild": "ding/faust", "faehrten": ["warmgespielt", "vier_stuetzen", "tiefe_risse", "vier_staub", "drei_schichten", "ausgemistet", "nichts_aufheben", "weitblick", "dreissig_brueche", "vierzig_stuetzen", "staublunge", "wurzelwerk", "klaffend", "sieben_staub", "fuenf_schichten", "achtzig_brueche", "hundert_stuetzen", "kohlenkoenigin", "noetigstes", "tausend_karten"]},
	"neugier": {"name": "Neugier", "bild": "weg/fund", "faehrten": ["erster_schluck", "fuenf_funde", "erstes_herz", "zwoelf_funde", "sammlerin", "gurgeln", "dreissig_funde", "volle_gurte", "sechzig_funde", "trinkfest"]},
	"jost": {"name": "Jost", "held": "jost", "faehrten": ["jost_erste", "jost_zweite", "jost_dritte", "weiss_40", "meiler_voll", "meiler_30", "verbrannt_25", "rauch_12", "weiss_250", "meiler_200", "verbrannt_150", "rauch_30"]},
	"hedwig": {"name": "Hedwig", "held": "hedwig", "faehrten": ["hedwig_erste", "hedwig_zweite", "hedwig_dritte", "landung_40", "landung_kampf", "peilung_150", "fest_60", "fest_voll", "landung_250", "peilung_900", "fest_400"]},
	"pirmin": {"name": "Pirmin", "held": "pirmin", "faehrten": ["pirmin_erste", "pirmin_zweite", "pirmin_dritte", "picken_300", "umgesetzt_200", "umgesetzt_zug", "kaefig_30", "voegel_acht", "vogel_kraft", "fang_5", "picken_2000", "umgesetzt_1200", "kaefig_200"]},
}
const D := {
	"grubenlampe": {"name": "Die alte Grubenlampe", "gruppe": "tiefe", "n": 3, "text": "Hing hinter der ersten Biegung und brannte noch. Niemand weiß, seit wann."},
	"sohlenglocke": {"name": "Die Sohlenglocke", "gruppe": "tiefe", "n": 0, "text": "Von ganz unten. Sie läutet nur, wenn jemand auffährt."},
	"brockenzahn": {"name": "Ein Brockenzahn", "gruppe": "kampf", "n": 6, "text": "Steckte im Hammerstiel. Marthe hat es erst oben gemerkt."},
	"waechterhelm": {"name": "Der Helm des Wächters", "gruppe": "kampf", "n": 0, "text": "Zu groß für jeden Kopf hier. Odilie zieht Kresse darin."},
	"werkzeugbrett": {"name": "Das Werkzeugbrett", "gruppe": "handwerk", "n": 6, "text": "Alles hat seinen Haken. Seitdem fehlt immer nur ein Teil."},
	"goldhammer": {"name": "Der goldene Hammer", "gruppe": "handwerk", "n": 0, "text": "Völlig unbrauchbar. Alle wollen ihn einmal halten."},
	"pilzglas": {"name": "Das leuchtende Glas", "gruppe": "neugier", "n": 3, "text": "Drei Pilze im Einmachglas. Abends sind es vier."},
	"spieluhr": {"name": "Die Spieluhr", "gruppe": "neugier", "n": 0, "text": "Ein Karussell aus Unterhollern. Es dreht sich auch ohne Aufziehen."},
	"holzbaer": {"name": "Josts Bär", "gruppe": "jost", "n": 4, "text": "In einer Nachtwache geschnitzt. Er sagt, es sei ein Hund."},
	"kleiner_meiler": {"name": "Der kleine Meiler", "gruppe": "jost", "n": 0, "text": "Raucht seit Wochen. Jost schaut jeden Abend nach ihm."},
	"messrad": {"name": "Das Messrad", "gruppe": "hedwig", "n": 4, "text": "Hedwig hat die Kaue damit vermessen. Zweimal. Es kam nicht dasselbe heraus."},
	"sternmodell": {"name": "Das Sternmodell", "gruppe": "hedwig", "n": 0, "text": "Messingringe um eine leere Mitte. Dort gehört der Berg hin."},
	"nistkasten": {"name": "Der Nistkasten", "gruppe": "pirmin", "n": 4, "text": "Pirmin hat acht Namen an die Tür geschrieben. Eingezogen ist Lotte."},
	"goldkaefig": {"name": "Der offene Käfig", "gruppe": "pirmin", "n": 0, "text": "Aus Gold und ohne Tür. So herum gefällt er ihnen."},
}
static func gruppe_von(f: String) -> String:
	for g: String in GRUPPEN: if f in GRUPPEN[g].faehrten: return g
	return ""
## So viele abgeholte Faehrten der Gruppe braucht es dafuer
static func ziel(id: String) -> int: return int(D[id].n) if int(D[id].n) > 0 else (GRUPPEN[D[id].gruppe].faehrten as Array).size()
static func geholt(g: String, abgeholt: Array) -> int: return (GRUPPEN[g].faehrten as Array).filter(func(f: String) -> bool: return f in abgeholt).size()
## Alle Andenken, die mit diesen abgeholten Faehrten dastehen
static func da(abgeholt: Array) -> Array: return D.keys().filter(func(id: String) -> bool: return geholt(D[id].gruppe, abgeholt) >= ziel(id))
## Das naechste Andenken einer Gruppe, leer = alle da
static func naechstes(g: String, abgeholt: Array) -> String:
	for id: String in D: if D[id].gruppe == g and geholt(g, abgeholt) < ziel(id): return id
	return ""
