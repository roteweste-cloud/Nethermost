class_name Gespraeche
## Was Odilie Brand, die Kauenwaerterin, zwischen den Abstiegen sagt. Das erste passende, noch nicht gefuehrte Gespraech gewinnt, die hinteren wiederholen sich.
## wenn = Bedingungen: runs, aufgefahren, sohle, gegner, schluss, merk, siege_unter, wert ([Zaehler, Zahl]). zeilen beginnen mit O: (Odilie), M: (Marthe), J: (Jost), H: (Hedwig) oder P: (Pirmin). held = wer es fuehrt, sonst Marthe.
## Nur diese melden sich von selbst mit einem Ausrufezeichen, und nie nach zwei Abstiegen hintereinander. Alles andere hoert, wer Odilie anspricht.
## Die grosse Geschichte erzaehlt das Gesinde (wesen.gd).
const WICHTIG := ["willkommen", "erster_fall", "erste_ausfahrt", "zweite_sohle", "kind", "marke", "zwanzig", "achte_sohle",
	"j_willkommen", "j_erster_fall", "j_ausfahrt", "j_wald", "j_marthe", "j_fuenf", "j_dritte", "j_zwanzig",
	"h_willkommen", "h_erster_fall", "h_ausfahrt", "h_vater", "h_dritte", "h_fuenf", "h_zehn", "h_zwanzig",
	"p_willkommen", "p_erster_fall", "p_ausfahrt", "p_klopferin", "p_haustuer", "p_tisch", "p_fuenfter", "p_zwanzig"]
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
	"h_willkommen": {"held": "hedwig", "wenn": {}, "zeilen": ["O: Den Kopf einziehen. Der Balken ist niedrig.", "H: Einen Meter einundachtzig. Ich bin einsachtzig.", "O: Dann ist es ja gut.", "H: Gestern hätte ich ihn erwischt."]},
	"h_erster_fall": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 1], "aufgefahren": false}, "zeilen": ["H: Ich habe mich verrechnet.", "O: Um wie viel?", "H: Um eine Sohle, zwei Gänge und einen Handschuh.", "O: Den Handschuh habe ich. Setz dich."]},
	"h_ausfahrt": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 1], "aufgefahren": true}, "zeilen": ["O: Auf die Minute pünktlich.", "H: Zwölf Sekunden zu früh. Der Korb hat gezogen.", "O: Möchtest du wieder hinunter und noch einmal kommen?", "H: Morgen."]},
	"h_landung": {"held": "hedwig", "wenn": {"wert": ["landungen", 12]}, "zeilen": ["H: Es geht auf, Odilie. Jedes Mal, wenn ich nachrechne.", "O: Ist das nicht schön?", "H: Beim ersten Mal war es schön."]},
	"h_vater": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 2]}, "zeilen": ["O: Dein Vater hat auch gemessen.", "H: Von oben. Er hat eine Leine verloren und danach nie wieder eine Zahl laut gesagt.", "O: Und du misst von unten.", "H: Einer muss am anderen Ende stehen."]},
	"h_irrt": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 3]}, "zeilen": ["O: Was machst du, wenn es nicht aufgeht?", "H: Dann irrt sich der Berg.", "O: Und wenn er sich nicht irrt?", "H: Dann ändere ich ihn. Unter uns."]},
	"h_marthe": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 4]}, "zeilen": ["H: Im Feuerbuch steht eine Hauerin. Jede Seite dieselbe Unterschrift.", "O: Sie schreibt eben ordentlich.", "H: Auf den Millimeter gleich. Ich habe das Lineal angelegt.", "O: Leg es bitte wieder weg."]},
	"h_jost": {"held": "hedwig", "wenn": {"wert": ["runs_jost", 1]}, "zeilen": ["H: Der Köhler hat gesagt, sein Meiler brauche zwei Züge.", "O: Und?", "H: Zwei Züge. Genau. Ich mag ihn."]},
	"h_alter_mann": {"held": "hedwig", "wenn": {"gegner": "alter_mann"}, "zeilen": ["H: Ich habe den Alten vermessen, während er auf mich einschlug.", "O: Und wie groß ist er?", "H: So groß wie alles, was dort fehlt. Es passt sehr gut."]},
	"h_turmuhr": {"held": "hedwig", "wenn": {"gegner": "turmuhr"}, "zeilen": ["H: Die Turmuhr geht falsch.", "O: Unten gehen alle Uhren falsch.", "H: Nein. Unten gehen alle gleich falsch. Das ist etwas anderes."]},
	"h_zweite": {"held": "hedwig", "wenn": {"wert": ["sohle_hedwig_hoch", 2]}, "zeilen": ["H: Es klopft da unten. Ich habe die Abstände gemessen.", "O: Und?", "H: Es wird nicht lauter. Es wird näher.", "O: Schreib das bitte nicht ins Buch."]},
	"h_dritte": {"held": "hedwig", "wenn": {"wert": ["sohle_hedwig_hoch", 3]}, "zeilen": ["H: Auf der dritten Sohle stecken Pflöcke. Rot und weiß, wie meine.", "O: Vielleicht sind es deine.", "H: Da war ich noch nie.", "O: Stimmen denn die Abstände?", "H: Das ist es ja."]},
	"h_fuenf": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 6]}, "zeilen": ["H: Es hängen mehr Marken an der Wand, als Leute im Buch stehen.", "O: Manche verlieren ihre.", "H: Dann wären es weniger.", "O: … Du bist wirklich seine Tochter."]},
	"h_lot": {"held": "hedwig", "wenn": {"wert": ["sohle_hedwig_hoch", 4]}, "zeilen": ["H: Heute hing mein Lot zur Seite.", "O: Wind?", "H: Zwanzig Pfund Messing. Es wollte irgendwohin.", "O: Und du?", "H: Ich habe die Richtung notiert."]},
	"h_zehn": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 10]}, "zeilen": ["O: Zehnmal hinunter, zehnmal herauf.", "H: Zehnmal hinunter. Herauf komme ich nur auf neun.", "O: Rechne nach dem Essen noch einmal."]},
	"h_zwanzig": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 20]}, "zeilen": ["H: Ich habe jetzt eine Karte von allem da unten.", "O: Und wo ist die Mitte?", "H: Hier. Etwa da, wo dein Stuhl steht.", "O: Ich sitze ja auch schon lange."]},
	"h_glatt": {"held": "hedwig", "wenn": {"siege_unter": 4}, "zeilen": ["O: So früh?", "H: Vorzeichenfehler."], "oft": true},
	"h_immer_1": {"held": "hedwig", "wenn": {}, "zeilen": ["H: Die Suppe hat einundsechzig Grad.", "O: Und schmeckt sie?", "H: Das kann ich nicht messen. Ja."], "oft": true},
	"h_immer_2": {"held": "hedwig", "wenn": {}, "zeilen": ["O: Du hast meine Tassen umgestellt.", "H: Der Größe nach.", "O: Ich hatte sie nach Leuten."], "oft": true},
	"h_immer_3": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 3]}, "zeilen": ["H: Der Tisch wackelt.", "O: Der wackelt, seit es ihn gibt.", "H: Jetzt nicht mehr."], "oft": true},
	"h_immer_4": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 5]}, "zeilen": ["O: Neunzehn Stufen bis zum Korb.", "H: Zwanzig.", "O: Seit wann?", "H: Das habe ich mich auch gefragt."], "oft": true},
	"h_immer_5": {"held": "hedwig", "wenn": {"wert": ["runs_hedwig", 8]}, "zeilen": ["O: Krummholz sagt, seine Waage stimme.", "H: Sie stimmt. Er nicht."], "oft": true},
	"p_willkommen": {"held": "pirmin", "wenn": {}, "zeilen": ["O: Die Vögel bleiben draußen, Pirmin.", "P: Dann bleibe ich auch draußen.", "O: … Aber nicht auf den Ofen.", "P: Sitz. Alle. Nicht auf den Ofen."]},
	"p_erster_fall": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 1], "aufgefahren": false}, "zeilen": ["O: Setz dich. Du blutest.", "P: Erst zählen. Eins, zwei, drei. Alle da.", "O: Und du?", "P: Was ist mit mir?"]},
	"p_ausfahrt": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 1], "aufgefahren": true}, "zeilen": ["O: Heil herauf. Und so viel Erz.", "P: Das haben die Vögel gefunden. Ich habe nur getragen.", "O: Dann bekommen sie heute die Krümel vom guten Brot."]},
	"p_singen": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 2]}, "zeilen": ["O: Warum nimmt man eigentlich Vögel mit hinunter?", "P: Solange sie singen, ist die Luft gut.", "O: Und wenn sie aufhören?", "P: Dann hört man, was sonst noch da ist."]},
	"p_fang": {"held": "pirmin", "wenn": {"wert": ["gefangen_tier", 1]}, "zeilen": ["O: In deinem Käfig sitzt etwas mit Zähnen.", "P: Es war unhöflich. Jetzt sitzt es.", "O: Was frisst es?", "P: Bisher Handschuhe."]},
	"p_namen": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 3]}, "zeilen": ["O: Haben die alle Namen?", "P: Alle.", "O: Warum heißt der eine Nummer Sieben?", "P: Weil er sich keinen anderen gemerkt hat."]},
	"p_umsetzen": {"held": "pirmin", "wenn": {"wert": ["umgesetzt", 150]}, "zeilen": ["O: Du kommandierst sie den ganzen Tag herum.", "P: Vögel, die herumsitzen, fangen an nachzudenken.", "O: Und Vogelwarte?", "P: Setzen sich nicht."]},
	"p_marthe": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 4]}, "zeilen": ["P: Diese Hauerin. Kolk. Meine Vögel mögen sie.", "O: Das ist doch schön.", "P: Auf mich hören sie seit neunzehn Jahren. Zu ihr fliegen sie von allein.", "O: Vielleicht kennen sie sie."]},
	"p_jost": {"held": "pirmin", "wenn": {"wert": ["runs_jost", 1]}, "zeilen": ["P: Der Köhler raucht mir die Tiere voll.", "O: Habt ihr euch gestritten?", "P: Nein. Er hat sich entschuldigt. Bei jedem einzeln. Mit Namen."]},
	"p_hedwig": {"held": "pirmin", "wenn": {"wert": ["runs_hedwig", 1]}, "zeilen": ["P: Die Markscheiderin hat Fräulein Amsel gewogen.", "O: Und?", "P: Achtundneunzig Gramm. Fräulein Amsel spricht seither nicht mehr mit ihr."]},
	"p_alter_mann": {"held": "pirmin", "wenn": {"gegner": "alter_mann"}, "zeilen": ["P: Der Alte unten hat gepfiffen. Zwei Töne, der zweite tiefer.", "O: So wie du?", "P: Genau so. Drei von meinen wären beinahe hingeflogen."]},
	"p_mundloch": {"held": "pirmin", "wenn": {"gegner": "mundloch"}, "zeilen": ["P: Über dem Mundloch hängt ein Nest.", "O: Das hing da schon immer.", "P: Es war warm, Odilie."]},
	"p_klopferin": {"held": "pirmin", "wenn": {"gegner": "klopferin"}, "zeilen": ["P: Bei der, die klopft, waren sie alle still.", "O: Aus Angst?", "P: Nein. So still sind sie sonst nur, wenn ich ihnen etwas vorlese."]},
	"p_zweite": {"held": "pirmin", "wenn": {"wert": ["sohle_pirmin_hoch", 2]}, "zeilen": ["P: Da unten klopft es.", "O: Machen die Vögel mit?", "P: Oskar. Der klopft auf alles. Aber er hat auf die Antwort gewartet."]},
	"p_haustuer": {"held": "pirmin", "wenn": {"wert": ["sohle_pirmin_hoch", 3]}, "zeilen": ["P: Auf der dritten Sohle steht eine Haustür. Grün. Der Schlüssel passt.", "O: Welcher Schlüssel?", "P: Der in meiner Tasche.", "O: Seit wann hast du den?", "P: Iss du mal deine Suppe."]},
	"p_tisch": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 6]}, "zeilen": ["P: In der Birkengasse deckt eine Frau jeden Abend für zwei.", "O: Bekommt sie Besuch?", "P: Hat sie nicht gewusst. Ich habe gefragt.", "O: Und dann?", "P: Dann habe ich ihr einen Vogel dagelassen. Einer muss ja mitessen."]},
	"p_fuenfter": {"held": "pirmin", "wenn": {"wert": ["sohle_pirmin_hoch", 4]}, "zeilen": ["P: Heute waren es auf dem Heimweg neun.", "O: Neun was?", "P: Vögel. Ich bin mit acht hinunter.", "O: Und der neunte?", "P: Saß schon da und kannte mich."]},
	"p_zehn": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 10]}, "zeilen": ["O: Du redest mehr mit den Vögeln als mit mir.", "P: Du antwortest.", "O: Ist das schlecht?", "P: Man muss sich dann immer etwas Neues ausdenken."]},
	"p_zwanzig": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 20]}, "zeilen": ["O: Elfriede sieht müde aus.", "P: Sie ist einunddreißig.", "O: Kanarienvögel werden zehn, Pirmin.", "P: Dann sag du es ihr."]},
	"p_glatt": {"held": "pirmin", "wenn": {"siege_unter": 4}, "zeilen": ["O: Das ging schnell.", "P: Kasimir hat angefangen."], "oft": true},
	"p_immer_1": {"held": "pirmin", "wenn": {}, "zeilen": ["O: Einer sitzt in der Suppe.", "P: Der Dicke. Er sitzt nicht. Er badet."], "oft": true},
	"p_immer_2": {"held": "pirmin", "wenn": {}, "zeilen": ["O: Möchtest du dich setzen?", "P: Das sage sonst ich."], "oft": true},
	"p_immer_3": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 3]}, "zeilen": ["O: Wer pfeift denn da?", "P: Keiner von meinen.", "O: Hier ist sonst niemand.", "P: Eben."], "oft": true},
	"p_immer_4": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 5]}, "zeilen": ["O: Piep wächst gar nicht.", "P: Er hat es sich überlegt."], "oft": true},
	"p_immer_5": {"held": "pirmin", "wenn": {"wert": ["runs_pirmin", 8]}, "zeilen": ["O: Krummholz will dir Hirse verkaufen.", "P: Das war Sand. Lotte hat ihn zurückgebracht. Einzeln."], "oft": true},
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
## Das Gespraech, mit dem sich Odilie von selbst meldet, "" = keines
static func meldet(f: Fortschritt) -> String:
	if f.wert("runs") < f.gesprochen + 2: return ""
	for id: String in WICHTIG: if D[id].get("held", "marthe") == f.held and not id in f.gesagt and passt(D[id].wenn, f): return id
	return ""
## Merkt sich, dass es gefuehrt wurde. Die Begruessung zaehlt nicht fuer die Pause
static func gefuehrt(id: String, f: Fortschritt) -> void:
	if not id in f.gesagt: f.gesagt.append(id); if id in WICHTIG and not id.ends_with("willkommen"): f.gesprochen = f.wert("runs")
## Waehlt das naechste Gespraech. Wichtige zuerst, dann einmalige, danach wechseln sich die wiederholbaren ab.
static func naechstes(f: Fortschritt) -> String:
	var l := D.keys().filter(func(i: String) -> bool: return D[i].get("held", "marthe") == f.held)
	var w := meldet(f); if w != "": return w
	for id: String in l: if not id in WICHTIG and not D[id].get("oft", false) and not id in f.gesagt and passt(D[id].wenn, f): return id
	var o := l.filter(func(i: String) -> bool: return D[i].get("oft", false) and passt(D[i].wenn, f)); return o[f.wert("runs") % o.size()]
