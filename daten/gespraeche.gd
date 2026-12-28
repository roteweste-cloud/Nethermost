class_name Gespraeche
## Was Odilie Brand, die Kauenwaerterin, zwischen den Abstiegen sagt. Das erste passende, noch nicht gefuehrte Gespraech gewinnt, die hinteren wiederholen sich.
## wenn = Bedingungen: runs, aufgefahren, sohle, gegner, schluss, merk, siege_unter, wert ([Zaehler, Zahl]). zeilen beginnen mit O: (Odilie), M: (Marthe) oder J: (Jost). held = wer es fuehrt, sonst Marthe.
const D := {
	"willkommen": {"wenn": {"runs": 0}, "zeilen": ["O: Du bist früh dran. Alle anderen Körbe hängen schon oben.", "M: Dann bin ich wohl spät dran.", "O: Das ist hier unten dasselbe. Nimm deine Marke. Und bring Erz mit, wenn du kannst. Der Berg gibt es ungern her, aber dir vielleicht."]},
	"erster_fall": {"wenn": {"runs": 1, "aufgefahren": false}, "zeilen": ["O: Setz dich. Suppe steht auf dem Ofen.", "M: Ich bin gefallen. Ich weiß es genau.", "O: Ja. Und jetzt sitzt du hier. Iss, solange sie heiß ist, dann erkläre ich dir, was du mit dem Erz machen kannst."]},
	"erste_ausfahrt": {"wenn": {"aufgefahren": true, "runs": 1}, "zeilen": ["O: Lebendig und mit vollen Taschen. Das habe ich lange nicht mehr ins Buch geschrieben.", "M: Was hast du denn sonst geschrieben?", "O: Namen."]},
	"tageslicht": {"wenn": {"aufgefahren": true}, "zeilen": ["O: Du riechst nach Wetter. War es schön oben?", "M: Hell. Und keiner hat gefragt, wo ich war.", "O: Das machen sie immer so. Nimm es ihnen nicht übel."]},
	"arm": {"wenn": {"runs": 2}, "zeilen": ["O: Zeig mal den Arm. Wird es mehr?", "M: Es zieht, wenn ich oben bin. Unten ist er still.", "O: Dann weiß er wohl, wo er wohnt."]},
	"foerdermaschine": {"wenn": {"gegner": "foerdermaschine"}, "zeilen": ["O: Die Fördermaschine also. Ich habe sie noch gekannt, da hat sie Leute heraufgeholt.", "M: Jetzt behält sie sie.", "O: Vor dem großen Schlag holt sie Luft. Dann stellst du dich hinter alles, was du hast."]},
	"alter_mann": {"wenn": {"gegner": "alter_mann"}, "zeilen": ["M: Er hat meinen Namen gewusst.", "O: Er weiß alle. Das ist ja sein Elend.", "O: Er ruft sich Hilfe, wenn du ihm Zeit lässt. Also lass ihm keine."]},
	"steiger": {"wenn": {"gegner": "steiger"}, "zeilen": ["O: Am Steiger prallen die kleinen Schläge ab. Das war früher schon so, wenn einer etwas von ihm wollte.", "M: Dann brauche ich einen großen.", "O: Oder du fragst sehr laut."]},
	"foerdermann": {"wenn": {"gegner": "foerdermann"}, "zeilen": ["O: Der trägt seit neunzig Jahren denselben Korb. Frag dich lieber nicht, was unter den Steinen liegt.", "M: Ich habe hineingesehen.", "O: Und?", "M: Marken."]},
	"nager": {"wenn": {"gegner": "stuetzennager"}, "zeilen": ["M: Das Vieh hat mir den halben Kittel vom Leib gefressen.", "O: Grubennager. Was sie anknabbern, das hält nicht mehr viel aus. Lass dir danach Zeit mit dem Ducken, bis der Rost ab ist."]},
	"russkind": {"wenn": {"gegner": "russkind"}, "zeilen": ["O: Der Kleine will nur dein Geld. Erwischst du ihn, gibt er es wieder her.", "M: Es hat gelacht.", "O: Natürlich hat es gelacht. Es ist ein Kind."]},
	"zweite_sohle": {"wenn": {"sohle": 2}, "zeilen": ["O: Zweite Sohle. Hast du das Klopfen gehört?", "M: Ich dachte, das wäre ich.", "O: Ja. Das denken viele."]},
	"dritte_sohle": {"wenn": {"sohle": 3}, "zeilen": ["O: Von der dritten bringen sie Dinge mit. Schlüssel. Kinderschuhe. Einmal ein ganzes Fenster.", "M: Wem gehört das alles?", "O: Uns. Wir haben es nur nicht vermisst."]},
	"vierte_sohle": {"wenn": {"sohle": 4}, "zeilen": ["O: So tief war lange keiner. Reuß war dort, glaube ich. Der Obersteiger. Weißt du noch, wer das war?", "M: Nein.", "O: Siehst du. Sag ihn trotzdem einmal laut."]},
	"vogel": {"wenn": {"merk": "vogel_frei"}, "zeilen": ["O: Du hast den Vogel hinausgelassen.", "M: Er ist nach unten geflogen.", "O: Zeisigs Vögel fliegen immer zu dem, der auf sie wartet. Da wird sich jemand gefreut haben."]},
	"kind": {"wenn": {"merk": "kind_oel"}, "zeilen": ["M: Da unten sitzt ein Kind. Ich habe ihm Öl gegeben.", "O: Ich weiß.", "M: Woher?", "O: Es war gutes Öl, Marthe. Es hat lange gereicht. Iss jetzt."]},
	"brief": {"wenn": {"merk": "brief_gelesen"}, "zeilen": ["M: Schreibt mir jemand aus dem Berg?", "O: Was stand denn drin?", "M: Dass ich nicht so schnell laufen soll.", "O: Das sage ich dir auch immer. Auf mich hörst du ja nicht."]},
	"marke": {"wenn": {"merk": "marke_genommen"}, "zeilen": ["M: An der Wand unten hing meine Marke. Hier ist sie. Und hier ist meine.", "O: Dieselbe Nummer. Häng sie zu den anderen.", "M: Zu welchen anderen?", "O: Ich mache schon."]},
	"decke": {"wenn": {"merk": "steiger_decke"}, "zeilen": ["O: Du hast einen Steiger zugedeckt?", "M: Er sah kalt aus.", "O: Er ist aus Stein. … Danke. Er war einmal sehr nett zu mir."]},
	"zimmerung": {"wenn": {"schluss": "stuetzen"}, "zeilen": ["O: Mit Kernholz unterwegs gewesen? Tamm hätte gesagt: Wer langsam stirbt, hat mehr Zeit zum Arbeiten.", "M: Klingt nach einem fröhlichen Menschen.", "O: Er hat jeden Morgen gepfiffen."]},
	"staub": {"wenn": {"schluss": "staub"}, "zeilen": ["O: Du bist schwarz bis hinter die Ohren.", "M: Der Staub flüstert, bevor er zündet.", "O: Er sagt nur, was er noch weiß. Gib dir Mühe hinzuhören, dann war er nicht umsonst."]},
	"fuenf": {"wenn": {"runs": 5}, "zeilen": ["O: Fünfmal jetzt. Andere hören nach dem ersten Mal auf.", "M: Ich weiß nicht, ob ich es aussuche.", "O: Du könntest hierbleiben. Der Ofen ist warm.", "M: Es klopft."]},
	"zehn": {"wenn": {"runs": 10}, "zeilen": ["O: Ich habe dir einen Haken weiter vorn freigemacht. Du bist ja jetzt fast jeden Tag da.", "M: Seit wann arbeitest du eigentlich hier, Odilie?", "O: Seit ich hier angekommen bin."]},
	"zwanzig": {"wenn": {"runs": 20}, "zeilen": ["M: Du sagst jeden Abend Namen auf. Ich habe dich gehört.", "O: Einer muss es tun.", "M: Meiner war dabei.", "O: Deiner ist immer dabei."]},
	"mundloch": {"wenn": {"gegner": "mundloch"}, "zeilen": ["M: Es hatte einen Türsturz. Mit Jahreszahl.", "O: 1788. Da bin ich als Kind durchgelaufen.", "M: Durch dieses?", "O: Es war damals freundlicher. Wenn es Luft holt, nimm die Beine in die Hand."]},
	"turmuhr": {"wenn": {"gegner": "turmuhr"}, "zeilen": ["O: Sie schlägt eins, zwei, drei, vier. Und die Vier ist die, die wehtut.", "M: Ich habe mitgezählt.", "O: Sie zählt auch mit. Je mehr du herumfuchtelst, desto eher schlägt sie dazwischen."]},
	"buergermeister": {"wenn": {"gegner": "buergermeister"}, "zeilen": ["M: Er hatte kein Gesicht, aber einen sehr guten Anzug.", "O: Den haben sie ihm gelassen. Gewählt haben sie ihn auch, sie wissen es nur nicht mehr."]},
	"letzte_bahn": {"wenn": {"gegner": "letzte_bahn"}, "zeilen": ["O: Wenn sie klingelt, fährt sie an. Dann stehst du besser nicht auf den Schienen.", "M: Sie ist die Schiene.", "O: Dann stehst du hinter etwas Dickem."]},
	"krake": {"wenn": {"gegner": "krake"}, "zeilen": ["M: Zu viele Arme.", "O: Du hast doch auch einen, der nicht ganz deiner ist.", "M: Das ist etwas anderes.", "O: Das sagt er auch."]},
	"heimkehr": {"wenn": {"gegner": "heimkehr"}, "zeilen": ["M: Ich hatte das Schiff versenkt. Es ist wieder aufgetaucht.", "O: Es heißt Heimkehr. Was hast du denn erwartet?"]},
	"wal": {"wenn": {"gegner": "wal"}, "zeilen": ["O: Der nimmt nicht jeden Schlag an. Zu viel auf einmal, und er merkt es gar nicht.", "M: Da drin hat jemand gesungen.", "O: Dienstags ist Chor."]},
	"sonne": {"wenn": {"gegner": "sonne"}, "zeilen": ["M: Sie war schon aus. Dann ging sie wieder an.", "O: Sonnen haben das so an sich. Heb dir etwas auf für den zweiten Morgen."]},
	"himmelsschmied": {"wenn": {"gegner": "himmelsschmied"}, "zeilen": ["O: Hat er etwas gesagt?", "M: „Halt mal“, hat er gesagt. Und dann hat er zugeschlagen.", "O: Früher hatte er einen Lehrling dafür. Der ist aufgestiegen."]},
	"klopferin": {"wenn": {"gegner": "klopferin"}, "zeilen": ["M: Da unten klopft jemand. Drei kurz, einmal lang. Vor dem langen muss man sich ducken.", "O: Hast du ihr Gesicht gesehen?", "M: Es war dunkel.", "O: … Iss deine Suppe, Marthe."]},
	"nachtwaechter": {"wenn": {"gegner": "nachtwaechter"}, "zeilen": ["M: „Hört, ihr Leut“, hat er gesungen. Es war niemand da.", "O: Du warst da. Das hat ihm schon gereicht."]},
	"leuchtturm": {"wenn": {"gegner": "leuchtturm"}, "zeilen": ["M: Der Leuchtturm ist mir nachgelaufen.", "O: Er will nur, dass niemand auf Grund läuft. Dass er selbst der Grund ist, hat ihm keiner gesagt."]},
	"unterhollern": {"wenn": {"wert": ["ort_unterhollern", 5]}, "zeilen": ["M: Da unten steht mein Elternhaus. Mit Licht im Fenster.", "O: Bist du hineingegangen?", "M: Die Tür war ein Gegner.", "O: Ja, die klemmte schon immer."]},
	"meer": {"wenn": {"wert": ["ort_meer", 5]}, "zeilen": ["M: Unter Unterhollern ist ein Meer.", "O: Nimm einen dicken Pullover mit. Und erzähl es nicht den Anglern, sonst habe ich die ganze Stadt in der Kaue."]},
	"himmel": {"wenn": {"wert": ["ort_himmel", 5]}, "zeilen": ["M: Ich bin so tief gefallen, dass ich in den Himmel gekommen bin.", "O: Und?", "M: Zugig."]},
	"trank": {"wenn": {"wert": ["traenke", 3]}, "zeilen": ["O: Du trinkst das Zeug vom Krummholz?", "M: Es hilft.", "O: Das ist ja das Schlimme. Lies wenigstens den Zettel. Und dann das, was unter dem Zettel steht."]},
	"herz": {"wenn": {"wert": ["herzen", 1]}, "zeilen": ["O: Was hast du da in der Brusttasche?", "M: Es hat dem Wächter gehört. Es wollte mit.", "O: Sie wollen immer mit. Pass auf, dass es nicht anfängt, für dich zu entscheiden."]},
	"geklopft": {"wenn": {"merk": "geklopft"}, "zeilen": ["M: Ich habe zurückgeklopft.", "O: Reuß hat das verboten.", "M: Und du?", "O: Ich habe mir nie etwas verbieten lassen, das mit Klopfen zu tun hat."]},
	"schule": {"wenn": {"merk": "schule"}, "zeilen": ["M: In dem Schulzimmer unten war ein Platz frei.", "O: Vorletzte Reihe, am Fenster?", "M: Woher weißt du das?", "O: Da hat es immer gezogen."]},
	"gewinkt": {"wenn": {"merk": "gewinkt"}, "zeilen": ["M: Vom Himmel aus sieht man Hollern. Auf einem Dach stand jemand mit einem Fernrohr.", "O: Hat er gewunken?", "M: Sie. Ja.", "O: Na also. Höflich seid ihr ja."]},
	"lampe": {"wenn": {"merk": "lampe_getauscht"}, "zeilen": ["O: Das ist nicht die Lampe, mit der du losgegangen bist.", "M: Sie sieht genauso aus.", "O: Eben."]},
	"flasche": {"wenn": {"merk": "flasche"}, "zeilen": ["M: Ich habe eine Flaschenpost geschrieben.", "O: An wen denn?", "M: Ich weiß es nicht. Meine Hand wusste es."]},
	"dreissig": {"wenn": {"runs": 30}, "zeilen": ["M: Odilie. Wenn ich nicht wiederkomme …", "O: Du kommst wieder.", "M: Woher weißt du das?", "O: Weil du es noch jedes Mal gesagt hast."]},
	"fuenfzig": {"wenn": {"runs": 50}, "zeilen": ["O: Fünfzig. Ich habe Kuchen gebacken.", "M: Fünfzigmal erst? Es fühlt sich an wie mehr.", "O: Ich habe nur die gezählt, die du mitgezählt hast. Nimm ein großes Stück."]},
	"achte_sohle": {"wenn": {"sohle": 8}, "zeilen": ["O: Was ist dort unten, Marthe? Ganz unten?", "M: Es fängt wieder von vorn an.", "O: Ja. Das habe ich befürchtet. Und gehofft."]},
	"glatt": {"wenn": {"siege_unter": 4}, "zeilen": ["O: Das war ein kurzer Besuch da unten.", "M: Sag nichts.", "O: Ich sage nur: Suppe."], "oft": true},
	"immer_auf": {"wenn": {"aufgefahren": true, "runs": 3}, "zeilen": ["O: Wieder mit allem Erz herauf. Du wirst vernünftig.", "M: Oder feige.", "O: Von den Feigen lebe ich gern. Die bringen den Löffel zurück."], "oft": true},
	"immer_1": {"wenn": {}, "zeilen": ["O: Der Ofen zieht heute gut. Das heißt, unten ist Wind.", "M: Woher kommt unten der Wind?", "O: Von jemandem, der eine Tür offen gelassen hat."], "oft": true},
	"immer_2": {"wenn": {}, "zeilen": ["O: Deine Stiefel stehen links. Die anderen stehen auch links, aber deine sind die nassen."], "oft": true},
	"immer_3": {"wenn": {}, "zeilen": ["M: Ist jemand vor mir gegangen?", "O: Nur du.", "M: Ich meine, heute.", "O: Ja."], "oft": true},
	"immer_4": {"wenn": {"runs": 6}, "zeilen": ["O: Ich habe deinen Schal geflickt.", "M: Er war gar nicht kaputt.", "O: Dann war es ein anderer."], "oft": true},
	"immer_5": {"wenn": {"runs": 8}, "zeilen": ["M: Was gibt es heute?", "O: Suppe.", "M: Und gestern?", "O: Gestern war heute noch nicht."], "oft": true},
	"immer_6": {"wenn": {"runs": 12}, "zeilen": ["O: Krummholz war hier und wollte dir etwas verkaufen.", "M: Was denn?", "O: Deine Handschuhe. Ich habe sie behalten, sie hingen ja noch am Haken."], "oft": true},
	"immer_7": {"wenn": {"runs": 15}, "zeilen": ["O: Heute Nacht hat es dreimal geklopft, und keiner stand vor der Tür.", "M: Dreimal kurz?", "O: Zieh dich warm an."], "oft": true},
	"j_willkommen": {"held": "jost", "wenn": {}, "zeilen": ["O: Du hast Rauch hereingebracht.", "J: Der gehört zu mir.", "O: Dann häng ihn dazu. Haken neun, der ist schon eine Weile frei.", "J: Wie lange?", "O: Er ist ja noch warm."]},
	"j_erster_fall": {"held": "jost", "wenn": {"wert": ["runs_jost", 1], "aufgefahren": false}, "zeilen": ["J: Ich bin gefallen.", "O: Ja. Suppe?", "J: Ist sie heiß?", "O: Sie steht schon lange.", "J: Dann ist sie richtig."]},
	"j_ausfahrt": {"held": "jost", "wenn": {"wert": ["runs_jost", 1], "aufgefahren": true}, "zeilen": ["O: Mit eigenen Beinen herauf. Und kaum angekohlt.", "J: Ich hatte es nicht eilig.", "O: Das ist hier unten das Seltenste, was einer mitbringt."]},
	"j_meiler": {"held": "jost", "wenn": {"wert": ["meiler_fertig", 3]}, "zeilen": ["O: Was machst du da unten eigentlich mit dem Holz?", "J: Zudecken. Warten. Aufmachen.", "O: Und wenn man zu früh aufmacht?", "J: Dann brennt es. Dann war es nie Kohle."]},
	"j_wald": {"held": "jost", "wenn": {"wert": ["runs_jost", 2]}, "zeilen": ["O: Du kommst aus dem Wald über Hollern.", "J: Da steht mein Meiler. Einer muss dabeibleiben.", "O: Und wer ist jetzt dabei?", "J: … Er zieht gut. Ich sehe es am Rauch."]},
	"j_feuer": {"held": "jost", "wenn": {"wert": ["runs_jost", 3]}, "zeilen": ["O: Du hast wieder etwas ins Feuer geworfen.", "J: Es hat noch einmal schön gebrannt.", "O: Weißt du noch, was es war?", "J: Nein. Das ist ja der Preis."]},
	"j_marthe": {"held": "jost", "wenn": {"wert": ["runs_jost", 4]}, "zeilen": ["J: Auf der Bank lag ein roter Schal. Wem gehört der?", "O: Einer Hauerin. Ihr verpasst euch immer.", "J: Sie hat mir den Ofen angelassen.", "O: Sie sagt dasselbe von dir."]},
	"j_alter_mann": {"held": "jost", "wenn": {"gegner": "alter_mann"}, "zeilen": ["J: Der Alte da unten hat mich Aschenbrenner genannt.", "O: So heißt du ja.", "J: Oben hat das lange keiner mehr gesagt."]},
	"j_foerdermaschine": {"held": "jost", "wenn": {"gegner": "foerdermaschine"}, "zeilen": ["J: Wer heizt die Maschine?", "O: Seit vierzig Jahren niemand.", "J: Dann heizt sie jemand, den du nicht aufgeschrieben hast.", "O: … Ich sehe nach."]},
	"j_zweite": {"held": "jost", "wenn": {"wert": ["sohle_jost_hoch", 2]}, "zeilen": ["O: Hast du das Klopfen gehört?", "J: Einer hackt Holz. Kurze Schläge, dann Pause.", "O: Unten wächst kein Holz.", "J: Ich kenne die Pause. So lange stopfe ich eine Pfeife."]},
	"j_rauch": {"held": "jost", "wenn": {"wert": ["rauch_hoch", 12]}, "zeilen": ["O: In der Kaue sieht man die Hand vor Augen nicht.", "J: Mich sieht dann auch keiner.", "O: Ist dir das lieber?", "J: Ich bin es gewohnt."]},
	"j_fuenf": {"held": "jost", "wenn": {"wert": ["runs_jost", 6]}, "zeilen": ["J: Früher hat mir sonntags jemand Brot in den Wald gebracht.", "O: Wer?", "J: Es war gutes Brot.", "O: Iss, Jost. Es ist Sonntag."]},
	"j_dritte": {"held": "jost", "wenn": {"wert": ["sohle_jost_hoch", 3]}, "zeilen": ["J: Auf der dritten stand ein Meiler. Fertig gebrannt, sauber abgedeckt.", "O: Von wem?", "J: So legt nur einer die Grasnarbe. Mit der linken Hand.", "O: Und welche Hand nimmst du?", "J: Ich habe ihn zugelassen."]},
	"j_brief": {"held": "jost", "wenn": {"merk": "brief_gelesen"}, "zeilen": ["J: Ich habe Post bekommen. Drei Zeilen und ein Brandloch.", "O: Und was stand im Brandloch?", "J: Das Wichtige, nehme ich an."]},
	"j_zehn": {"held": "jost", "wenn": {"wert": ["runs_jost", 10]}, "zeilen": ["O: Zehnmal jetzt. Und jedes Mal riecht es noch einen Tag nach dir.", "J: Stört es?", "O: Der Tag danach stört."]},
	"j_zwanzig": {"held": "jost", "wenn": {"wert": ["runs_jost", 20]}, "zeilen": ["J: Vom Schachtrand sieht man meinen Wald. Da steigt Rauch auf.", "O: Schön.", "J: Ich bin aber hier.", "O: Ja, Jost. Geduld."]},
	"j_glatt": {"held": "jost", "wenn": {"siege_unter": 4}, "zeilen": ["O: Schon wieder da?", "J: Zu früh aufgemacht."], "oft": true},
	"j_immer_1": {"held": "jost", "wenn": {}, "zeilen": ["O: Dein Mantel tropft nicht, er rieselt.", "J: Das ist gute Asche. Heb sie auf."], "oft": true},
	"j_immer_2": {"held": "jost", "wenn": {}, "zeilen": ["J: Der Ofen zieht schlecht.", "O: Der Ofen ist aus.", "J: Dann zieht er gut."], "oft": true},
	"j_immer_3": {"held": "jost", "wenn": {"wert": ["runs_jost", 3]}, "zeilen": ["O: Willst du dich nicht setzen?", "J: Doch. Bald.", "O: Das hast du im Herbst auch gesagt."], "oft": true},
	"j_immer_4": {"held": "jost", "wenn": {"wert": ["runs_jost", 5]}, "zeilen": ["J: Ist jemand vor mir gegangen?", "O: Du bist der Einzige, der danach fragt und dann stehen bleibt."], "oft": true},
	"j_immer_5": {"held": "jost", "wenn": {"wert": ["runs_jost", 8]}, "zeilen": ["O: Krummholz fragt, was dein Bart kostet.", "J: Er soll warten, bis er fertig ist."], "oft": true},
}
static func passt(w: Dictionary, f: Fortschritt) -> bool:
	var l := f.letzter
	for n: String in w:
		match n:
			"runs": if (f.wert("runs") != 0 if w[n] == 0 else f.wert("runs") < int(w[n])): return false
			"aufgefahren": if l.is_empty() or (l.ausgang == "aufgefahren") != bool(w[n]): return false
			"sohle": if int(l.get("sohle", 0)) < int(w[n]): return false
			"gegner", "schluss": if l.get(n, "") != w[n]: return false
			"merk": if not f.merk.has(w[n]): return false
			"wert": if f.wert(w[n][0]) < int(w[n][1]): return false
			"siege_unter": if l.is_empty() or l.ausgang != "gefallen" or int(l.siege) >= int(w[n]): return false
	return true
## Waehlt das naechste Gespraech. Einmalige zuerst, danach wechseln sich die wiederholbaren ab.
static func naechstes(f: Fortschritt) -> String:
	var l := D.keys().filter(func(i: String) -> bool: return D[i].get("held", "marthe") == f.held)
	for id: String in l: if not D[id].get("oft", false) and not id in f.gesagt and passt(D[id].wenn, f): return id
	var o := l.filter(func(i: String) -> bool: return D[i].get("oft", false) and passt(D[i].wenn, f)); return o[f.wert("runs") % o.size()]
