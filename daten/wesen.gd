class_name Wesen
## Das Gesinde des Berges: vier Wesen, eines je Gebiet. Nach jedem Waechter kommt das des Gebiets, erzaehlt ein Kapitel weiter und bietet Herzstuecke an.
## kapitel = der Reihe nach, ueber alle Abstiege hinweg. zwischen = wenn alles erzaehlt ist. gruss = beim ersten Mal je Figur. rat = [davor, nach dem letzten Kapitel]
## bei = Beiname, teilchen = was durchs Bild schwebt (begegnung.gd)
const VON := {"alter_mann": "muhme", "unterhollern": "abendroth", "meer": "ebbe", "himmel": "unruh"}
const KAPITEL := 6
const D := {
	"muhme": {"name": "Muhme Schlacke", "bei": "die jeden mitzählt", "farbe": Color("ffb35a"), "teilchen": "glut",
		"rat": ["Geh hinauf, Kind. Unten wird es nur mehr.", "Geh, wohin du willst. Ich zähle mit."],
		"gruss": {
			"marthe": "Da ist ja der rote Schal. Den kenne ich. Also, so einen.",
			"jost": "Der Köhler. Dich zähle ich nach Gewicht, du rieselst.",
			"hedwig": "Du zählst mit, ich sehe es an den Lippen. Und? Eins zu viel, nicht wahr?",
			"pirmin": "Die Vögel zähle ich einzeln. Halt sie still. Den Dicken zähle ich doppelt."},
		"kapitel": [
			["Einundvierzig. Bleib stehen, sonst muss ich neu anfangen. Zweiundvierzig. Na also.", "Ich bin die Muhme Schlacke. Ich zähle, was herunterkommt. Einer muss ja wissen, was alles fehlt.", "Es gibt noch drei von uns. Das Gesinde hat man früher gesagt, als der Berg noch kein Loch hatte.", "Das hier schlägt noch. Zählen kann ich es, tragen nicht. Du hast zwei Hände. Such dir eins aus."],
			["Heute kamen herunter: elf Knöpfe, ein Kosename, der Geruch von einem Keller. Und ein Dienstag, ganz unbenutzt.", "Weggeworfen hat das keiner. Es ist ihnen nur nicht mehr eingefallen. Das genügt.", "Wir heben es auf, bis einer danach fragt. So war es ausgemacht.", "Wie viele gefragt haben? Das ist schnell gezählt."],
			["Weißt du, was aus Sachen wird, die zu lange warten? Sie rücken zusammen. Dann bekommen sie Hunger. Und dann stellen sie sich in die Tür.", "Wächter sagt ihr dazu. Ich sage: Das war einmal ein Regal.", "Der Abendroth meint, man muss es ihnen gemütlich machen. Die Ebbe meint, man muss sie fahren lassen. Ich meine, man muss sie zählen, und zwar laut.", "Über dich streiten wir auch. Oben fehlt nämlich etwas, solange du hier stehst."],
			["Ich verzähle mich. Das weißt du inzwischen. Immer um eins.", "Die anderen denken, es sind die Augen. Ich lasse sie das denken.", "Es ist ein Schritt. Er kommt herunter, ich zähle ihn. Und ein paar Tage später kommt derselbe Schritt wieder herunter.", "Wie er zwischendurch hinaufgekommen ist, habe ich nie gehört. Das habe ich noch keinem gesagt."],
			["Zeig mal die Stiefel. Links ist der Absatz schief. Das dachte ich mir.", "Ich habe hier ein Regal, da stehen Stiefel. Alle links schief. Ich staube sie ab.", "Nein, du darfst sie nicht sehen. Sie sind noch nass.", "Iss etwas, wenn du oben bist. Du wirst jedes Mal ein bisschen leichter."],
			["Achtundneunzig, neunundneunzig. So. Jetzt bin ich fertig, zum ersten Mal, seit es den Berg gibt.", "Und es stimmt nicht. Es stimmt erst, wenn oben jemand anfängt mitzuzählen.", "Darum bitte ich dich um etwas. Sag oben einen Namen. Einen, bei dem die Leute kurz still werden und nicht wissen, warum.", "Nur laut muss es sein. Ich höre das dann schon."]],
		"zwischen": [
			["Siebenhundertdrei. Nein, das war ein Tropfen.", "Tropfen zähle ich extra."],
			["Vorhin kam ein ganzes Klavier herunter. Geweint hat darüber keiner.", "Es spielt noch. Aber nur das eine Stück."],
			["Ein Schirm, drei Versprechen, ein Hund.", "Der Hund wartet an der Treppe. Geh ruhig vorbei, er meint nicht dich."],
			["Die Marken in meinem Haar? Die hat mir jeder selbst hineingehängt.", "Sie haben gesagt: nur kurz."],
			["Früher war der Berg still. Dann haben sie oben gegraben und sich gewundert, dass es hohl klingt."],
			["Krummholz stiehlt mir Sachen. Er denkt, ich merke das nicht.", "Ich merke es. Er legt ja jedes Mal etwas dazu."],
			["Es klopft wieder. Hörst du? Ich zähle es nicht mehr mit.", "Da kommt immer nur dieselbe Zahl heraus."],
			["Reuß, der Obersteiger, hat mir einmal beim Zählen geholfen. Ein ordentlicher Mensch.", "Er ist bis dreihundertelf gekommen und hat sich hingesetzt."]]},
	"abendroth": {"name": "Herr Abendroth", "bei": "der allen aufschließt", "farbe": Color("ffd27a"), "teilchen": "fenster",
		"rat": ["Bleiben Sie doch. Nur eine Nacht.", "Die Tür ist offen. In beide Richtungen."],
		"gruss": {
			"marthe": "Frau Kolk, wie schön. Ich habe Ihnen wieder das Zimmer mit dem niedrigen Haken gegeben, für den Schal.",
			"jost": "Herr Aschenbrenner. Rauchen ist auf den Zimmern gestattet. Brennen nicht.",
			"hedwig": "Fräulein Lot. Der Flur ist vierunddreißig Meter lang. Sie messen ja doch nach, also sage ich es gleich.",
			"pirmin": "Herr Zeisig. Haustiere sind willkommen. Fräulein Amsel hat sich bereits eingetragen."},
		"kapitel": [
			["Guten Abend. Abendroth mein Name. Ihr Zimmer ist gerichtet.", "Sie haben keines bestellt, ich weiß. Das sagen alle. Dann sehen sie, dass im Flur schon Licht brennt, und ziehen die Schuhe aus.", "Ich schließe auf. Das ist im Haus meine Aufgabe. Die Muhme zählt die Leute, und ich bringe sie unter.", "Das Herz hier müssten Sie bitte mitnehmen. Es klopft nachts, und die Gäste beschweren sich."],
			["Unterhollern hat neunhundertzwölf Häuser. Gebaut hat sie niemand. Sie sind eingezogen.", "Ein Haus braucht nicht viel. Es genügt, dass oben einer vorbeigeht und denkt: War hier nicht früher etwas?", "Und dann denkt er: Nein. Und schon habe ich wieder eines mehr.", "Ich lüfte jeden Morgen. Man weiß ja nie, wann jemand fragt."],
			["Die Muhme möchte, dass Sie hinaufgehen. Frau Ebbe möchte, dass Sie weiterfahren. Ich sage nur: Das Bett ist bezogen.", "Was wollen Sie denn oben? Da müssen Sie jeden Tag aufs Neue jemand sein.", "Hier sind Sie es einfach. Es steht sogar an der Klingel.", "Verzeihung. Ich werde aufdringlich. Das kommt vom Warten."],
			["Ich habe für jede Tür in diesem Haus einen Schlüssel. Das erzähle ich gern. Es stimmt nicht.", "Eine geht nicht auf. Ganz unten, am Ende vom Gang. Sie ist von innen verriegelt.", "Es klopft dahinter. Sehr höflich, mit Pausen. Zu den Schichtzeiten.", "Ich habe gefragt, ob etwas fehlt. Man hat geantwortet: Noch nicht."],
			["Darf ich Ihnen etwas zeigen? Zimmer elf. Zimmer zwölf. Zimmer dreizehn. Ja, sie sehen alle gleich aus.", "Dasselbe Bett, dieselbe Tasse. Auf jedem Kissen derselbe Abdruck.", "Ich habe jedes davon für jemanden gerichtet, der nur eine Nacht bleiben wollte. Jedes Mal war es ein sehr angenehmer Gast.", "Sie erinnern mich daran. Das ist alles. Ich wollte es nur erwähnt haben."],
			["Ich habe Ihre Rechnung geschrieben. Es steht nichts darauf. Ich habe lange darüber nachgedacht.", "Ich glaube, ich habe meinen Beruf falsch verstanden. Wer aufschließt, sollte die Leute auch hinauslassen.", "Tun Sie mir einen Gefallen. Lassen Sie oben eine Tür offen. Nur angelehnt, mit einem Licht im Flur.", "Dann weiß man von hier unten, welche es ist."]],
		"zwischen": [
			["Im dritten Stock wird gefeiert. Ein Geburtstag, den oben alle vergessen haben.", "Der Kuchen ist ausgezeichnet. Das Kind wird seit vierzig Jahren neun."],
			["Die Turmuhr geht zwei Minuten vor. Ich habe mich beschwert.", "Man sagte mir, oben gehe sie zwei Minuten nach. Ich finde, das gleicht sich aus."],
			["Bitte nicht auf die Tauben achten. Das sind Briefe."],
			["Ein Herr hat gestern nach seinem Namen gefragt. Ich hatte ihn noch am Empfang.", "Er hat ihn anprobiert und gesagt, er sei ihm zu groß geworden."],
			["Die Linie 3 hält wieder vor dem Haus. Wer einsteigt, kommt am Abend zurück und sagt, es sei schön gewesen.", "Wo, weiß keiner."],
			["Falls Sie das Telefon hören: Gehen Sie nicht hin. Es hat keinen Anschluss. Es übt nur."],
			["Ich habe heute vierzig Fenster geputzt. Von innen sieht man jetzt sehr schön, dass draußen nichts ist."],
			["Die Muhme schickt mir Stiefel zum Unterstellen. Ich stelle sie neben die anderen.", "Fragen Sie bitte nicht, neben welche."]]},
	"ebbe": {"name": "Tante Ebbe", "bei": "die nie anlegt", "farbe": Color("8fe6d6"), "teilchen": "blasen",
		"rat": ["Geh weiter. Das Wasser tut es auch.", "Geh langsam. Es kommt dir jemand entgegen."],
		"gruss": {
			"marthe": "Ah, der Arm. Leg ihn ruhig ins Wasser. Er kennt es hier.",
			"jost": "Ein Köhler auf dem Wasser. Halt den Bart aus dem Wind, sonst haben wir Nebel.",
			"hedwig": "Die kleine Lot. Wirf deine Leine nicht aus. Ich habe noch die von deinem Vater ums Ruder gewickelt.",
			"pirmin": "Die Vögel dürfen an Bord. Du auch, wenn sie es erlauben."},
		"kapitel": [
			["Setz dich. Nicht da, da sitzt schon wer. Ach so, du siehst das nicht.", "Ebbe heiße ich. Tante sagen die, die länger mitfahren. Ich fahre, was nicht auf dem Grund liegen will.", "Woher das Wasser kommt? Das ist alles, was man einmal weggegossen hat, ohne hinzusehen. Das summiert sich.", "Nimm das Herz mit. Auf See sind Herzen unruhig. Sie denken immer, sie hören Land."],
			["In den Flaschen ist Licht. In jeder ein Abend. Man muss sie gut verkorken, sonst wird es Morgen.", "Das hier war ein Abend am Fluss. Zwei Leute, ein Handtuch. Oben wissen beide noch, dass es kalt war. Mehr nicht.", "Ich mache sie nie auf. Ich halte sie nur manchmal ans Ohr.", "Wenn einer käme und fragte, ich wüsste sofort, welche."],
			["Die Muhme sagt: hinauf. Der Abendroth sagt: bleiben. Die zwei haben nie ein Boot gehabt.", "Wasser bleibt nicht und steigt nicht. Wasser geht weiter. Das ist alles, was ich darüber weiß.", "Geh tiefer. Nicht, weil es dort schön ist. Weil du dort schon erwartet wirst.", "Von wem, sage ich nicht. Wir haben abgestimmt."],
			["Man nennt mich die, die nie anlegt. Das habe ich selbst aufgebracht.", "Einmal habe ich angelegt. Da stand ein Kind am Ufer mit einer Lampe. Es hat nicht geweint. Es hat gefragt, was die Überfahrt kostet.", "Ich habe es hinaufgebracht. Das ist gegen die Regel. Wir heben auf, wir bringen nicht zurück.", "Die Überfahrt hat lange gedauert. Als wir ankamen, hat es mir über die Stufe geholfen."],
			["Du hast Schwielen an den Händen. Nicht von der Arbeit. Zeig. Ja. Das kommt vom Rudern.", "Du weißt nicht, dass du rudern kannst. Das ist nicht schlimm. Die Hände wissen es.", "Du bist schon oft mit mir gefahren. Immer in die eine Richtung. Und ich habe jedes Mal gedacht: Den Schlag kenne ich doch.", "Dein Platz ist der, wo du damals nicht sitzen durftest."],
			["Es ist Niedrigwasser. Das hat es noch nie gegeben. Man kann bis fast auf den Grund sehen.", "Da unten geht eine Treppe. Jemand hat sie geschlagen, Stufe für Stufe, von unten her.", "Ich bitte dich um eines. Wenn dir dort jemand entgegenkommt, dann geh nicht aus dem Weg und schlag nicht zu.", "Bleib einfach stehen. Das hat noch nie jemand versucht."]],
		"zwischen": [
			["Heute ist Flut. Das merkst du daran, dass alle leiser reden."],
			["Der Wal schläft wieder. Wenn er träumt, steigt das Wasser um eine Hand.", "Ich weiß nicht, wovon. Es riecht nach Seife."],
			["Im Netz war eine Stimme. Sie hat gesagt: Bring Milch mit.", "Ich habe sie wieder hineingesetzt."],
			["Die Möwen fressen nur, was einer gern gesagt hätte.", "Sie werden sehr dick davon."],
			["Ein Matrose fragt mich jeden Abend, wie weit es noch ist. Ich sage: eine Handbreit.", "Auf der Karte stimmt das."],
			["Horch. Das Klopfen geht auch unter Wasser. Da klingt es fast wie ein Herz."],
			["Der Leuchtturm hat mich gegrüßt. Zweimal lang. Er denkt, ich bin ein Schiff von früher.", "Ich grüße zurück. Es kostet ja nichts."],
			["Salz ist das, was übrig bleibt, wenn etwas lange genug vergessen war.", "Ein bisschen davon gehört in jede Suppe."]]},
	"unruh": {"name": "Frau Unruh", "bei": "die das Dunkel stopft", "farbe": Color("c9b6ff"), "teilchen": "sterne",
		"rat": ["Ich sage dazu nichts. Ich habe eine Nadel im Mund.", "Zieh du an deinem Ende. Ich halte hier."],
		"gruss": {
			"marthe": "Der Schal hat eine Masche verloren. Gib her. Nein, lass, die gehört da hin.",
			"jost": "Du hast Brandlöcher. Endlich einmal jemand, bei dem ich weiß, woher sie kommen.",
			"hedwig": "Hedwig mit dem Lot. Bei mir hängt es nach oben, ich weiß. Schau nicht so. Schreib es auf.",
			"pirmin": "Deine Vögel fliegen hier richtig herum. Nur du nicht."},
		"kapitel": [
			["Nicht erschrecken, du stehst verkehrt herum. Ich bin Frau Unruh. Ich halte das hier zusammen.", "Siehst du das Loch da? Das war ein Geburtstag. Ich habe ihn gestopft, so gut es ging.", "Jeder Stern ist ein Stich. Wer das für Romantik hält, hat noch nie vierzig Jahre am selben Saum gesessen.", "Nimm das Herz mit, ich brauche die Hände. Aber leise. Es hat gerade erst aufgehört zu schimpfen."],
			["Wenn oben jemand etwas vergisst, reißt es hier. Erst sinkt das Ding, dann bleibt ein Loch, wo es war.", "Das Ding bekommen die anderen. Ich bekomme das Loch. So ist das gerecht verteilt.", "Man kann nicht alles flicken. Manches wird nur schöner eingefasst.", "Der Faden? Das ist das, was jemand gerade noch weiß. Er wird knapp."],
			["Jetzt willst du sicher wissen, was ich meine. Hinauf, hierbleiben, weiter. Die drei reden ja von nichts anderem.", "Ich habe nicht abgestimmt. Ich war eingeschlafen. Das behaupte ich jedenfalls.", "Von hier aus gesehen ist hinauf und hinunter dasselbe. Es kommt nur darauf an, an welchem Ende jemand zieht.", "Und es zieht jemand. Das erzähle ich dir ein andermal. Mir ist die Nadel heruntergefallen. Hinauf, meine ich."],
			["Also gut. Der Faden. Ich habe ihn nie gekauft und nie gesponnen. Er kommt von oben herunter, einfach so.", "Jemand sagt da jeden Abend Namen auf. Davon wird er lang genug für eine Nacht.", "Den anderen habe ich gesagt, ich hätte noch eine Rolle. Habe ich nicht. Wenn die da oben einmal heiser ist, fällt uns der Himmel herunter.", "Das ist jetzt unser Geheimnis. Halt mal kurz fest. Danke."],
			["Halt still, du hast da eine offene Naht. Am Ärmel. Nein, tiefer.", "Das ist meine Arbeit. Den Stich mache nur ich, mit dem kleinen Haken am Ende. Und ich vergesse nie, wen ich geflickt habe.", "Dich habe ich nicht geflickt. Also müsste ich es vergessen haben. Siehst du, und da wird mir jetzt ein bisschen kalt.", "Dreh dich nicht um. Es sind mehrere Nähte."],
			["Ich bin heute wach. Richtig wach. Das Klopfen ist so nah, dass mir die Nadel im Takt geht.", "Dreimal kurz, einmal lang. Das ist kein Klopfen, weißt du. So näht man zwei Stücke aneinander. Von beiden Seiten.", "Ich bitte dich um etwas Kleines. Wenn es das nächste Mal klopft, klopf zurück. Und dann noch einmal kurz.", "Das Letzte ist nur für dich."]],
		"zwischen": [
			["Gestern ist mir ein Stern ausgegangen. Das heißt, oben hat sich jemand erinnert.", "Das sind die einzigen Löcher, über die ich mich freue."],
			["Wolken kann man nicht bügeln. Ich habe es versucht. Seitdem regnet es hier links."],
			["Der Schmied und ich reden nicht miteinander. Er nagelt, ich nähe.", "An Weihnachten hält er mir die Leiter."],
			["Ich schlafe im Sitzen. Wer hier liegt, fällt."],
			["Von hier oben sehe ich Hollern. Von hier unten. Wie man will.", "Sie haben vergessen, die Wäsche hereinzuholen."],
			["Die Vogelscheuche fragt, ob sie schön ist. Sag ja. Sie hat niemanden, den sie verscheuchen kann."],
			["Das Dunkel ist gar nicht schwarz. Es ist sehr viel Blau, das keiner mehr braucht."],
			["Ich habe einmal einen ganzen Winter eingenäht. Falls ihn jemand sucht: dritte Naht von rechts."]]},
}
## Was der Waechter einmal war. Sagt das Wesen seines Gebiets
const WAECHTER := {
	"foerdermaschine": "Die Maschine wollte dir nichts tun. Sie hat so lange auf jemanden gewartet, dass sie nicht mehr weiß, auf wen.",
	"alter_mann": "Er war einmal eine Namensliste. Vierzig Mann, sauber untereinander. Keiner hat sie je verlesen.",
	"mundloch": "Das war ein Eingang. Den haben alle benutzt, und keiner hat sich je umgedreht. Da wird man eben hungrig.",
	"turmuhr": "Die Uhr war eine Verabredung. Um vier, unter dem Turm. Nur einer von beiden ist gekommen.",
	"buergermeister": "Der Herr Bürgermeister war eine Unterschrift. Man hat sie vierzig Leuten gegeben und dann den Ordner verlegt.",
	"letzte_bahn": "Sie war ein Versprechen, am Sonntag vorbeizukommen.",
	"krake": "Er war eine Schublade. Die mit den Sachen, die man noch einmal brauchen könnte.",
	"heimkehr": "Das Schiff war ein Satz: Ich bin bald zurück. Vierzig Mann haben ihn gesagt.",
	"wal": "Er war ein Badezimmer voller Kinder an einem Samstag. Er weiß noch, wie das hallt.",
	"sonne": "Sie war ein ganzer Sommer. Er hat nie aufgehört, man hat nur nicht mehr hingesehen.",
	"himmelsschmied": "Er war ein Handgriff. Einer hat ihn gekonnt, und keiner hat gefragt, wie es geht.",
	"klopferin": "Die da … nein. Dazu sage ich nichts. Du hast ihr nicht ins Gesicht gesehen, oder? Gut.",
}
## Einmal, wenn alle vier zu Ende erzaehlt haben. Vor dem Doppelpunkt steht, wer spricht, "-" ist niemand
const FUENFTE := {"name": "Der fünfte Platz", "bei": "der noch frei ist", "farbe": Color("ffe2b0"), "teilchen": "glut", "rat": "Setz dich, oder geh. Der Platz bleibt frei.", "zeilen": [
	"-: Ein gedeckter Tisch. Vier sind schon da und rücken zusammen. Der fünfte Stuhl steht ein Stück ab, als wäre gerade jemand aufgestanden.",
	"muhme: Fünf waren wir. Vier heben auf, und einer geht hinauf und fragt, ob etwas fehlt.",
	"abendroth: Eines Morgens ist er losgegangen. Wir haben das Licht angelassen.",
	"ebbe: Oben vergisst man leicht, weswegen man gekommen ist.",
	"unruh: Dann sitzt man da, hat eine Frage auf der Zunge und denkt, es sei Hunger.",
	"-: Auf dem Stuhl liegt eine Marke. Sie ist noch warm.",
	"-: Von unten klopft es. Dreimal kurz, einmal lang. Am Tisch sagt keiner etwas. Alle sehen dich an."]}
static func daten(wer: String) -> Dictionary: return FUENFTE if wer == "fuenfte" else D[wer]
## Was nach diesem Waechter erzaehlt wird: {wer, zeilen, rat, dazu}. dazu = was sich der Fortschritt merkt, sobald es gezeigt wurde.
## In der Probeschicht stellt sich das Wesen nur vor, das zaehlt nicht mit.
static func waehle(f: Fortschritt, l: Lauf) -> Dictionary:
	var g := f.wesen
	if not l.probe() and not g.has("fuenfte") and D.keys().all(func(q: String) -> bool: return int(g.get(q, 0)) >= KAPITEL): return {"wer": "fuenfte", "zeilen": FUENFTE.zeilen.duplicate(), "rat": FUENFTE.rat, "dazu": {"fuenfte": 1}}
	var wer: String = VON[l.zone]; var d: Dictionary = D[wer]; var k := 0 if l.probe() else int(g.get(wer, 0)); var n := int(g.get(wer + "_z", 0)); var gruss := "%s_%s" % [wer, l.held()]
	var z: Array = (d.kapitel[k] if k < KAPITEL else d.zwischen[n % d.zwischen.size()]).duplicate(); var dazu := {gruss: 1}; var w: String = WAECHTER.get(l.angebot.get("wer", ""), "")
	if k < KAPITEL: dazu[wer] = k + 1
	else: dazu[wer + "_z"] = n + 1
	if w != "": z.insert(z.size() - 1 if k == 0 else 0, w)      # beim ersten Mal stellt es sich erst vor
	if k > 0 and not g.has(gruss): z.push_front(d.gruss[l.held()])
	return {"wer": wer, "zeilen": z, "rat": d.rat[1 if k + 1 >= KAPITEL else 0], "dazu": {} if l.probe() else dazu}
