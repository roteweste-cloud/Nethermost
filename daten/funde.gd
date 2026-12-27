class_name Funde
## Zwoelf Funde des Alten Mannes. wahl = Moeglichkeiten: text, folge (was auf dem Knopf steht), tun (liest lauf.gd), dann (was geschieht).
## braucht = [was, wie viel], spaeter = anderer Fund, sobald sich jemand an die fruehere Entscheidung erinnert (merk).
const START := ["schmiede", "spieltisch", "singendes_loch", "waage", "wasser", "vogel"]
const D := {
	"schmiede": {"name": "Schmiede ohne Schmied", "text": "Die Esse glüht, der Blasebalg geht, und niemand tritt ihn. Auf dem Amboss liegt ein Hammer, dessen Stiel noch warm ist.", "wahl": [
		{"text": "Eine Marke auf den Amboss legen", "folge": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"]], "dann": "Der Hammer hebt sich, schlägt dreimal und legt sich wieder hin, als wäre nichts gewesen."},
		{"text": "Selbst in die Glut greifen", "folge": "Verliere 9 Leben. Schärfe 2 zufällige Karten.", "tun": [["leben", -9], ["schaerfe", 2]], "dann": "Dein Felsarm zischt. Was du herausziehst, schneidet Luft."},
		{"text": "Weitergehen", "folge": "", "tun": [], "dann": "Hinter dir seufzt der Blasebalg."}]},
	"spieltisch": {"name": "Der Spieltisch", "text": "Drei Männer aus Sinter sitzen um eine Kiste. Seit hundert Jahren ist der eine am Zug. Als du näher kommst, rollt der Würfel.", "wahl": [
		{"text": "Um Lohn spielen", "folge": "Setze 30 Lohn. In der Hälfte der Fälle bekommst du 80.", "braucht": ["lohn", 30], "tun": [["lohn", -30], ["glueck", 50, [["lohn", 80]], []]], "dann": "Der Würfel zeigt eine Sechs. Einer der drei lächelt, es rieselt.", "sonst": "Der Würfel bleibt auf der Kante stehen. Das zählt hier offenbar als verloren."},
		{"text": "Um Blut spielen", "folge": "In der Hälfte der Fälle ein Relikt, sonst verlierst du 12 Leben.", "tun": [["glueck", 50, [["relikt"]], [["leben", -12]]]], "dann": "Sie schieben dir ihren Einsatz hin. Er lag schon sehr lange da.", "sonst": "Der Stein nimmt, was ihm zusteht."},
		{"text": "Den Würfel einstecken und gehen", "folge": "Finde 12 Lohn.", "tun": [["lohn", 12]], "dann": "Drei Köpfe drehen sich dir nach. Es dauert die ganze Nacht."}]},
	"singendes_loch": {"name": "Das singende Loch", "text": "In der Wand ist ein Loch, so groß wie ein Arm. Es summt ein Lied, das du kennst, aber eine Strophe weiter, als du es gelernt hast.", "wahl": [
		{"text": "Hineingreifen", "folge": "Verliere 10 Leben. Finde ein Relikt.", "tun": [["leben", -10], ["relikt"]], "dann": "Etwas hält deine Hand fest, prüft sie und legt dir etwas hinein."},
		{"text": "Zuhören, bis es endet", "folge": "Höchstes Leben +4.", "tun": [["max", 4]], "dann": "Es endet nicht. Aber du atmest danach ruhiger."},
		{"text": "Mitsingen", "folge": "Nimm eine von 3 Karten.", "tun": [["karten", 3]], "dann": "Du kennst die Strophe doch."}]},
	"waage": {"name": "Die Kohlenwaage", "text": "Eine Waage steht quer im Weg. In der linken Schale liegt ein Stein mit deinen Anfangsbuchstaben. Die rechte ist leer.", "wahl": [
		{"text": "Eine Marke in die leere Schale legen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Die Waage steht im Lot. Du gehst leichter weiter."},
		{"text": "Die eigene Hand hineinlegen", "folge": "Verliere 12 Leben. Verdopple eine Karte deiner Wahl.", "tun": [["leben", -12], ["wahl", "verdoppeln"]], "dann": "Der Stein und du, ihr wiegt genau gleich viel."},
		{"text": "Den Stein mitnehmen", "folge": "Finde 6 Erz.", "tun": [["erz", 6]], "dann": "Er wird mit jedem Schritt ein wenig schwerer."}]},
	"wasser": {"name": "Ersoffene Strecke", "text": "Das Wasser steht hüfthoch und spiegelt eine Decke, die es hier nicht gibt. Unter der Oberfläche glänzt Geld.", "wahl": [
		{"text": "Durchwaten und aufsammeln", "folge": "Verliere 7 Leben. Finde 55 Lohn.", "tun": [["leben", -7], ["lohn", 55]], "dann": "Es ist kälter, als Wasser sein darf."},
		{"text": "Einen Steg zimmern", "folge": "Nimm die Karte „Verzug“ mit.", "tun": [["karte", "verzug"]], "dann": "Was einmal gehalten hat, hält auch ein zweites Mal."},
		{"text": "Trinken", "folge": "Heile ein Fünftel deines Lebens.", "tun": [["heile_p", 20]], "dann": "Es schmeckt nach Regen. Hier hat es nie geregnet."}]},
	"vogel": {"name": "Der Käfig", "text": "Ein Kanarienvogel sitzt in einem offenen Käfig und singt nicht. Er sieht dich an, als hättest du dich verspätet.", "wahl": [
		{"text": "Ihn hinausscheuchen", "folge": "Heile ein Viertel deines Lebens.", "tun": [["heile_p", 25], ["merke", "vogel_frei"]], "dann": "Er fliegt nach unten, nicht nach oben. Du merkst dir die Richtung."},
		{"text": "Eine Feder nehmen", "folge": "Finde das Relikt „Kanarienfeder“.", "tun": [["relikt", "kanarienfeder"]], "dann": "Er hält still dabei."},
		{"text": "Den Käfig schließen und mitnehmen", "folge": "Finde 40 Lohn.", "tun": [["lohn", 40], ["merke", "vogel_kaefig"]], "dann": "Auf der nächsten Kreuzung ist der Käfig leer. Der Trödler zahlt trotzdem."}],
		"spaeter": {"merk": "vogel_frei", "name": "Der offene Käfig", "text": "Der Käfig hängt noch da, die Tür steht offen. Im Stroh liegt etwas Glänzendes, sorgfältig zugedeckt. Irgendwo weit unter dir singt es.", "wahl": [
			{"text": "Das Geschenk annehmen", "folge": "Finde ein Relikt.", "tun": [["relikt"]], "dann": "Es war für dich zugedeckt. Dein Name steht auf dem Stroh, in winzigen Kratzern."},
			{"text": "Lauschen, woher der Gesang kommt", "folge": "Höchstes Leben +6.", "tun": [["max", 6]], "dann": "Von unten. Und er antwortet jemandem."}]}},
	"briefkasten": {"name": "Der Briefkasten", "text": "Mitten in der Strecke hängt ein gelber Briefkasten. Darin steckt ein Umschlag: „Marthe Kolk, unterwegs“. Die Handschrift ist deine.", "wahl": [
		{"text": "Den Brief lesen", "folge": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"], ["merke", "brief_gelesen"]], "dann": "Es sind nur drei Zeilen. Zwei davon hast du heute Morgen gedacht."},
		{"text": "Eine Antwort einwerfen", "folge": "Lege 25 Lohn dazu.", "braucht": ["lohn", 25], "tun": [["lohn", -25], ["merke", "brief_geschrieben"]], "dann": "Du schreibst: Lauf nicht so schnell. Dann klappert der Schlitz von innen."},
		{"text": "Nicht hinsehen", "folge": "", "tun": [], "dann": "Man soll fremde Post nicht lesen. Auch die eigene nicht."}],
		"spaeter": {"merk": "brief_geschrieben", "name": "Post für dich", "text": "Der Briefkasten ist voll. Obenauf liegt deine Antwort von neulich, geöffnet und wieder zugeklebt. Darunter hat jemand zurückgeschrieben.", "wahl": [
			{"text": "Das Geld herausnehmen", "folge": "Finde 70 Lohn.", "tun": [["lohn", 70], ["vergiss", "brief_geschrieben"]], "dann": "Mit Zins. Du bist offenbar ehrlich zu dir."},
			{"text": "Den Rat befolgen", "folge": "Nimm eine von 4 Karten. Heile 12 Leben.", "tun": [["heile", 12], ["karten", 4], ["vergiss", "brief_geschrieben"]], "dann": "„Setz dich hin“, steht da. Also setzt du dich hin."}]}},
	"kind": {"name": "Das Kind mit der Lampe", "text": "Ein Mädchen sitzt vor einem Bruch und hält eine Lampe, die fast leer ist. „Bist du auch zu früh losgegangen?“, fragt es.", "wahl": [
		{"text": "Das eigene Öl teilen", "folge": "Verliere 8 Leben.", "tun": [["leben", -8], ["merke", "kind_oel"]], "dann": "Die Lampe wird hell. „Dann finde ich dich wieder“, sagt es und geht, ohne zu sagen, wohin."},
		{"text": "Ihm den Weg nach oben zeigen", "folge": "Finde 25 Lohn.", "tun": [["lohn", 25]], "dann": "Es schüttelt den Kopf und gibt dir seinen Lohn. „Oben war ich schon.“"},
		{"text": "Weitergehen", "folge": "Finde 4 Erz.", "tun": [["erz", 4]], "dann": "Der Lichtpunkt hinter dir wird nicht kleiner."}],
		"spaeter": {"merk": "kind_oel", "name": "Die Frau mit der Lampe", "text": "Eine alte Frau sitzt vor einem Bruch. Ihre Lampe brennt hell. „Du hast mir einmal Öl gegeben“, sagt sie. „Das ist siebzig Jahre her.“ Bei dir waren es ein paar Tage.", "wahl": [
			{"text": "Dich zu ihr setzen", "folge": "Heile die Hälfte deines Lebens.", "tun": [["heile_p", 50]], "dann": "Sie erzählt von einer Stadt unter der Stadt. Du schläfst ein, bevor sie ihren Namen sagt."},
			{"text": "Nach dem Weg fragen", "folge": "Finde ein Relikt.", "tun": [["relikt"]], "dann": "„Immer hinunter“, sagt sie. „Irgendwann ist das dasselbe wie hinauf.“"}]}},
	"markentafel": {"name": "Die Markentafel", "text": "Eine Wand voller Blechmarken, wie oben in der Kaue. Nur hängen hier die von denen, die nicht zurückkamen. Ein Nagel ist frei. Daneben hängt eine Marke, und sie ist deine.", "wahl": [
		{"text": "Die eigene Marke abnehmen", "folge": "Finde eine kostbare Karte. Verliere 6 höchstes Leben.", "tun": [["karte_rang", "k"], ["max", -6], ["merke", "marke_genommen"]], "dann": "Sie ist verbeult an einer Stelle, an der deine heile ist."},
		{"text": "Eine fremde Marke geraderücken", "folge": "Heile 15 Leben.", "tun": [["heile", 15]], "dann": "Jost Aschenbrenner, liest du. Sie ist noch warm."},
		{"text": "Eine Karte an den freien Nagel hängen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Jetzt ist die Reihe voll. Am Ende der Wand beginnt eine neue."}]},
	"tausch": {"name": "Die Tauschkammer", "text": "Ein Raum voller Dinge, jedes an seinem Platz, jedes mit einem Zettel. An einem leeren Haken hängt der Zettel schon: „Was du nicht mehr brauchst“.", "wahl": [
		{"text": "Etwas aufhängen und etwas nehmen", "folge": "Tausche eine Karte deiner Wahl gegen eine zufällige seltene.", "tun": [["wahl", "tauschen"]], "dann": "Der Zettel ändert sich, während du liest."},
		{"text": "Bezahlen wie ein ehrlicher Mensch", "folge": "Gib 60 Lohn. Finde ein Relikt.", "braucht": ["lohn", 60], "tun": [["lohn", -60], ["relikt"]], "dann": "Das Geld verschwindet, noch ehe du es losgelassen hast."},
		{"text": "Nur schauen", "folge": "Finde 10 Lohn.", "tun": [["lohn", 10]], "dann": "Unter dem Haken lag Wechselgeld."}]},
	"draisine": {"name": "Die Draisine", "text": "Auf den Schienen steht eine Draisine, frisch geölt. Hinten sitzen schon zwei, die auch nach unten wollen, und rücken nicht zur Seite.", "wahl": [
		{"text": "Sie vom Wagen werfen", "folge": "Kampf gegen zwei Rußkinder. Danach ein Relikt.", "tun": [["kampf", ["russkind", "russkind"]]], "dann": "Sie wehren sich mit allem, was schwarz ist."},
		{"text": "Mitfahren und nichts sagen", "folge": "Verliere 5 Leben. Finde 35 Lohn.", "tun": [["leben", -5], ["lohn", 35]], "dann": "Am Ende der Fahrt fehlt dir ein Knopf. Dafür hast du ihren Lohn."},
		{"text": "Zu Fuß gehen", "folge": "Heile 6 Leben.", "tun": [["heile", 6]], "dann": "Das Quietschen begleitet dich noch lange, erst vor dir, dann hinter dir."}]},
	"schlafender": {"name": "Der schlafende Steiger", "text": "Ein Steiger lehnt an der Wand und schläft, so fest, dass ihm Kristalle in den Wimpern gewachsen sind. An seinem Gürtel hängt ein Schlüsselbund. Einer der Schlüssel passt oben ans Kauentor.", "wahl": [
		{"text": "Die Schlüssel nehmen", "folge": "Finde 75 Lohn. In einem von drei Fällen wacht er auf.", "tun": [["glueck", 67, [["lohn", 75]], [["lohn", 75], ["kampf", ["steiger"]]]]], "dann": "Er murmelt eine Schichtzeit und schläft weiter.", "sonst": "Er schlägt die Augen auf. Sie sind aus demselben Stein wie dein Arm."},
		{"text": "Ihn zudecken", "folge": "Höchstes Leben +3. Heile 8 Leben.", "tun": [["max", 3], ["heile", 8], ["merke", "steiger_decke"]], "dann": "Einen Atemzug lang ist es in der Strecke ganz still."},
		{"text": "Auf Zehenspitzen vorbei", "folge": "", "tun": [], "dann": "„Du bist spät“, sagt er im Schlaf."}]},
}
