class_name Gespraeche
## Was Odilie Brand, die Kauenwaerterin, zwischen den Abstiegen sagt. Das erste passende, noch nicht gefuehrte Gespraech gewinnt, die hinteren wiederholen sich.
## wenn = Bedingungen: runs, aufgefahren, sohle, gegner, schluss, merk, seite, siege_unter. zeilen beginnen mit O: (Odilie) oder M: (Marthe).
const D := {
	"willkommen": {"wenn": {"runs": 0}, "zeilen": ["O: Du bist früh dran. Alle anderen Körbe hängen schon oben.", "M: Dann bin ich wohl spät dran.", "O: Das ist hier unten dasselbe. Nimm deine Marke. Und bring Erz mit, wenn du kannst. Der Berg gibt es ungern her, aber dir vielleicht."]},
	"erster_fall": {"wenn": {"runs": 1, "aufgefahren": false}, "zeilen": ["O: Setz dich. Suppe steht auf dem Ofen.", "M: Ich bin gefallen. Ich weiß es genau.", "O: Ja. Und jetzt sitzt du hier. Iss, solange sie heiß ist, dann erkläre ich dir, was du mit dem Erz machen kannst."]},
	"erste_ausfahrt": {"wenn": {"aufgefahren": true, "runs": 1}, "zeilen": ["O: Lebendig und mit vollen Taschen. Das habe ich lange nicht mehr ins Buch geschrieben.", "M: Was hast du denn sonst geschrieben?", "O: Namen."]},
	"tageslicht": {"wenn": {"aufgefahren": true}, "zeilen": ["O: Du riechst nach Wetter. War es schön oben?", "M: Hell. Und keiner hat gefragt, wo ich war.", "O: Das machen sie immer so. Nimm es ihnen nicht übel."]},
	"arm": {"wenn": {"runs": 2}, "zeilen": ["O: Zeig mal den Arm. Wird es mehr?", "M: Es zieht, wenn ich oben bin. Unten ist er still.", "O: Dann weiß er wohl, wo er wohnt."]},
	"foerdermaschine": {"wenn": {"gegner": "foerdermaschine"}, "zeilen": ["O: Die Fördermaschine also. Ich habe sie noch gekannt, da hat sie Leute heraufgeholt.", "M: Jetzt behält sie sie.", "O: Vor dem großen Schlag holt sie Luft. Dann stellst du dich hinter alles, was du hast."]},
	"alter_mann": {"wenn": {"gegner": "alter_mann"}, "zeilen": ["M: Er hat meinen Namen gewusst.", "O: Er weiß alle. Das ist ja sein Elend.", "O: Er ruft sich Hilfe, wenn du ihm Zeit lässt. Also lass ihm keine."]},
	"steiger": {"wenn": {"gegner": "steiger"}, "zeilen": ["O: Der Steiger kittet jeden Riss, den du ihm schlägst. Das hat er früher bei den Leuten auch so gemacht.", "M: Dann muss es schnell gehen.", "O: Oder auf einmal."]},
	"foerdermann": {"wenn": {"gegner": "foerdermann"}, "zeilen": ["O: Der trägt seit neunzig Jahren denselben Korb. Frag dich lieber nicht, was unter den Steinen liegt.", "M: Ich habe hineingesehen.", "O: Und?", "M: Marken."]},
	"nager": {"wenn": {"gegner": "stuetzennager"}, "zeilen": ["M: Das Vieh hat mir die halbe Zimmerung weggefressen.", "O: Stützennager mögen altes Holz am liebsten. Stell ihm keins hin, solange er Hunger hat, sonst fütterst du ihn nur."]},
	"russkind": {"wenn": {"gegner": "russkind"}, "zeilen": ["O: Lass den Kleinen nicht an deinen Staub. Er wird groß davon.", "M: Es hat gelacht.", "O: Natürlich hat es gelacht. Es ist ein Kind."]},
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
	"glatt": {"wenn": {"siege_unter": 4}, "zeilen": ["O: Das war ein kurzer Besuch da unten.", "M: Sag nichts.", "O: Ich sage nur: Suppe."], "oft": true},
	"immer_auf": {"wenn": {"aufgefahren": true, "runs": 3}, "zeilen": ["O: Wieder mit allem Erz herauf. Du wirst vernünftig.", "M: Oder feige.", "O: Von den Feigen lebe ich gern. Die bringen den Löffel zurück."], "oft": true},
	"immer_1": {"wenn": {}, "zeilen": ["O: Der Ofen zieht heute gut. Das heißt, unten ist Wind.", "M: Woher kommt unten der Wind?", "O: Von jemandem, der eine Tür offen gelassen hat."], "oft": true},
	"immer_2": {"wenn": {}, "zeilen": ["O: Deine Stiefel stehen links. Die anderen stehen auch links, aber deine sind die nassen."], "oft": true},
	"immer_3": {"wenn": {}, "zeilen": ["M: Ist jemand vor mir gegangen?", "O: Nur du.", "M: Ich meine, heute.", "O: Ja."], "oft": true},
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
			"siege_unter": if l.is_empty() or l.ausgang != "gefallen" or int(l.siege) >= int(w[n]): return false
	return true
## Waehlt das naechste Gespraech. Einmalige zuerst, danach wechseln sich die wiederholbaren ab.
static func naechstes(f: Fortschritt) -> String:
	for id: String in D: if not D[id].get("oft", false) and not id in f.gesagt and passt(D[id].wenn, f): return id
	var o := D.keys().filter(func(i: String) -> bool: return D[i].get("oft", false) and passt(D[i].wenn, f)); return o[f.wert("runs") % o.size()]
