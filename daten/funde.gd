class_name Funde
## 61 Funde. zone = nur in diesem Gebiet, sonst ueberall. wahl = Moeglichkeiten: text, folge (was auf dem Knopf steht), tun (liest lauf.gd), dann (was geschieht).
## braucht = [was, wie viel], spaeter = anderer Fund, sobald sich jemand an die fruehere Entscheidung erinnert (merk).
const START := ["schmiede", "spieltisch", "singendes_loch", "waage", "wasser", "vogel", "holzlager", "fahrkorb", "apotheke", "wanderhaendler", "wegweiser", "suppenkueche",
	"stammtisch", "schulzimmer", "fundbuero", "fenster", "waschhaus", "zeitungsjunge", "pfandhaus", "musikpavillon", "bruecke", "baeckerei", "strassenbahn",
	"ruderboot", "leuchtfeuer", "muschel", "flaschen", "fischmarkt", "wrack", "gezeiten", "insel", "walbauch",
	"wolkenbank", "drachenschnur", "regenfass", "postflieger", "mondfaehre", "treppe", "vogelschwarm", "schneekugel", "gewitterkoch"]
const D := {
	"schmiede": {"zone": "alter_mann", "name": "Schmiede ohne Schmied", "text": "Die Esse glüht, der Blasebalg geht, und niemand tritt ihn. Auf dem Amboss liegt ein Hammer, dessen Stiel noch warm ist.", "wahl": [
		{"text": "Eine Marke auf den Amboss legen", "folge": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"]], "dann": "Der Hammer hebt sich, schlägt dreimal und legt sich wieder hin, als wäre nichts gewesen."},
		{"text": "Selbst in die Glut greifen", "folge": "Verliere 9 Leben. Schärfe 2 zufällige Karten.", "tun": [["leben", -9], ["schaerfe", 2]], "dann": "Dein Felsarm zischt. Was du herausziehst, schneidet Luft."},
		{"text": "Weitergehen", "folge": "", "tun": [], "dann": "Hinter dir seufzt der Blasebalg."}]},
	"spieltisch": {"zone": "alter_mann", "name": "Der Spieltisch", "text": "Drei Männer aus Sinter sitzen um eine Kiste. Seit hundert Jahren ist der eine am Zug. Als du näher kommst, rollt der Würfel.", "wahl": [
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
	"wasser": {"zone": "alter_mann", "name": "Ersoffene Strecke", "text": "Das Wasser steht hüfthoch und spiegelt eine Decke, die es hier nicht gibt. Unter der Oberfläche glänzt Geld.", "wahl": [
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
	"markentafel": {"zone": "alter_mann", "name": "Die Markentafel", "text": "Eine Wand voller Blechmarken, wie oben in der Kaue. Nur hängen hier die von denen, die nicht zurückkamen. Ein Nagel ist frei. Daneben hängt eine Marke, und sie ist deine.", "wahl": [
		{"text": "Die eigene Marke abnehmen", "folge": "Finde eine kostbare Karte. Verliere 6 höchstes Leben.", "tun": [["karte_rang", "k"], ["max", -6], ["merke", "marke_genommen"]], "dann": "Sie ist verbeult an einer Stelle, an der deine heile ist."},
		{"text": "Eine fremde Marke geraderücken", "folge": "Heile 15 Leben.", "tun": [["heile", 15]], "dann": "Jost Aschenbrenner, liest du. Sie ist noch warm."},
		{"text": "Eine Karte an den freien Nagel hängen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Jetzt ist die Reihe voll. Am Ende der Wand beginnt eine neue."}]},
	"tausch": {"name": "Die Tauschkammer", "text": "Ein Raum voller Dinge, jedes an seinem Platz, jedes mit einem Zettel. An einem leeren Haken hängt der Zettel schon: „Was du nicht mehr brauchst“.", "wahl": [
		{"text": "Etwas aufhängen und etwas nehmen", "folge": "Tausche eine Karte deiner Wahl gegen eine zufällige seltene.", "tun": [["wahl", "tauschen"]], "dann": "Der Zettel ändert sich, während du liest."},
		{"text": "Bezahlen wie ein ehrlicher Mensch", "folge": "Gib 60 Lohn. Finde ein Relikt.", "braucht": ["lohn", 60], "tun": [["lohn", -60], ["relikt"]], "dann": "Das Geld verschwindet, noch ehe du es losgelassen hast."},
		{"text": "Nur schauen", "folge": "Finde 10 Lohn.", "tun": [["lohn", 10]], "dann": "Unter dem Haken lag Wechselgeld."}]},
	"draisine": {"zone": "alter_mann", "name": "Die Draisine", "text": "Auf den Schienen steht eine Draisine, frisch geölt. Hinten sitzen schon zwei, die auch nach unten wollen, und rücken nicht zur Seite.", "wahl": [
		{"text": "Sie vom Wagen werfen", "folge": "Kampf gegen zwei Rußkinder. Danach ein Relikt.", "tun": [["kampf", ["russkind", "russkind"]]], "dann": "Sie wehren sich mit allem, was schwarz ist."},
		{"text": "Mitfahren und nichts sagen", "folge": "Verliere 5 Leben. Finde 35 Lohn.", "tun": [["leben", -5], ["lohn", 35]], "dann": "Am Ende der Fahrt fehlt dir ein Knopf. Dafür hast du ihren Lohn."},
		{"text": "Zu Fuß gehen", "folge": "Heile 6 Leben.", "tun": [["heile", 6]], "dann": "Das Quietschen begleitet dich noch lange, erst vor dir, dann hinter dir."}]},
	"schlafender": {"zone": "alter_mann", "name": "Der schlafende Steiger", "text": "Ein Steiger lehnt an der Wand und schläft, so fest, dass ihm Kristalle in den Wimpern gewachsen sind. An seinem Gürtel hängt ein Schlüsselbund. Einer der Schlüssel passt oben ans Kauentor.", "wahl": [
		{"text": "Die Schlüssel nehmen", "folge": "Finde 75 Lohn. In einem von drei Fällen wacht er auf.", "tun": [["glueck", 67, [["lohn", 75]], [["lohn", 75], ["kampf", ["steiger"]]]]], "dann": "Er murmelt eine Schichtzeit und schläft weiter.", "sonst": "Er schlägt die Augen auf. Sie sind aus demselben Stein wie dein Arm."},
		{"text": "Ihn zudecken", "folge": "Höchstes Leben +3. Heile 8 Leben.", "tun": [["max", 3], ["heile", 8], ["merke", "steiger_decke"]], "dann": "Einen Atemzug lang ist es in der Strecke ganz still."},
		{"text": "Auf Zehenspitzen vorbei", "folge": "", "tun": [], "dann": "„Du bist spät“, sagt er im Schlaf."}]},
	"klopfzeichen": {"name": "Klopfzeichen", "text": "Hinter der Wand klopft es. Dreimal kurz, einmal lang, dann Stille. Du kennst den Takt. Du hast ihn als Kind selbst erfunden.", "wahl": [
		{"text": "Zurückklopfen", "folge": "Höchstes Leben +5.", "tun": [["max", 5], ["merke", "geklopft"]], "dann": "Eine Weile nichts. Dann klopft es noch einmal, langsamer, als würde jemand lächeln."},
		{"text": "Die Wand einschlagen", "folge": "Verliere 8 Leben. Nimm eine von 4 Karten.", "tun": [["leben", -8], ["karten", 4]], "dann": "Dahinter ist niemand. Aber der Hammer, der dort lehnt, ist noch warm am Griff."},
		{"text": "Weitergehen", "folge": "Heile 5 Leben.", "tun": [["heile", 5]], "dann": "Das Klopfen geht noch ein Stück neben dir her."}]},
	"lohntuete": {"name": "Die Lohntüte", "text": "Eine Lohntüte liegt auf den Schienen, prall gefüllt und zugeklebt. „Kolk, M.“ steht darauf und ein Datum im nächsten Monat.", "wahl": [
		{"text": "Aufreißen", "folge": "Finde 60 Lohn.", "tun": [["lohn", 60]], "dann": "Es ist auf den Groschen genau dein Lohn, abzüglich eines Tages, an dem du offenbar krank warst."},
		{"text": "Zukleben und liegen lassen", "folge": "Höchstes Leben +4.", "tun": [["max", 4]], "dann": "Du wirst sie brauchen. Nächsten Monat."},
		{"text": "Etwas dazulegen", "folge": "Gib 20 Lohn. Schärfe eine Karte deiner Wahl.", "braucht": ["lohn", 20], "tun": [["lohn", -20], ["wahl", "schaerfen"]], "dann": "Als du dich umdrehst, liegt anstelle der Tüte ein Wetzstein da."}]},
	"apotheke": {"name": "Die Hausapotheke", "text": "An einem Nagel hängt ein weißer Kasten mit rotem Kreuz. Die Fläschchen darin sind beschriftet, aber jemand hat jede Aufschrift durchgestrichen und eine andere darübergeschrieben.", "wahl": [
		{"text": "Nehmen, was am Gürtel Platz hat", "folge": "Finde 2 Tränke.", "tun": [["trank", 2]], "dann": "Bei einem Fläschchen steht in dritter Handschrift: „Stimmt doch.“"},
		{"text": "Alles auf einmal trinken", "folge": "Heile die Hälfte deines Lebens oder verliere 10, je nachdem.", "tun": [["glueck", 65, [["heile_p", 50]], [["leben", -10]]]], "dann": "Es schmeckt nach Minze und Eisen, und dann nach gar nichts mehr. Gut so.", "sonst": "Das war der Fleckentferner."},
		{"text": "Verbandszeug herausnehmen", "folge": "Heile 12 Leben.", "tun": [["heile", 12]], "dann": "Mull, Pflaster und ein Lutscher. Den Lutscher nimmst du auch."}]},
	"wanderhaendler": {"name": "Krummholz’ Vetter", "text": "„Mein Vetter verkauft Sachen“, sagt der Mann mit dem leeren Bauchladen. „Ich kaufe. Schmerzen, Tränke, Andenken. Bar.“", "wahl": [
		{"text": "Einen Trank verkaufen", "folge": "Gib einen Trank ab. Finde 70 Lohn.", "braucht": ["traenke", 1], "tun": [["trank_weg"], ["lohn", 70]], "dann": "Er hält ihn gegen das Licht und seufzt zufrieden."},
		{"text": "Schmerzen verkaufen", "folge": "Verliere 11 Leben. Finde 90 Lohn.", "tun": [["leben", -11], ["lohn", 90]], "dann": "„Oh, die sind frisch“, sagt er. Danach humpelt er, und du nicht weniger."},
		{"text": "Ein Andenken verkaufen", "folge": "Gib ein zufälliges Relikt her. Finde 220 Lohn.", "braucht": ["relikte", 1], "tun": [["relikt_weg"], ["lohn", 220]], "dann": "Du weißt schon nicht mehr, was es war. Das gehört zum Geschäft."},
		{"text": "Ablehnen", "folge": "", "tun": [], "dann": "„Kommt alles noch“, sagt er freundlich und zieht den Hut."}]},
	"spiegelwand": {"name": "Die blanke Wand", "text": "Der Fels ist hier glatt wie ein Spiegel. Deine Spiegelung kommt einen halben Schritt zu spät und trägt den Schal andersherum.", "wahl": [
		{"text": "Ihr zunicken", "folge": "Verdopple eine Karte deiner Wahl.", "tun": [["wahl", "verdoppeln"]], "dann": "Sie nickt auch. Dann hält sie dir etwas hin, und du nimmst es, ohne die Wand zu berühren."},
		{"text": "Gegen das Glas schlagen", "folge": "Verliere 9 Leben. Finde ein Relikt.", "tun": [["leben", -9], ["relikt"]], "dann": "Sie schlägt im selben Augenblick. Zwischen euren Fäusten bleibt etwas übrig."},
		{"text": "Den Schal richten", "folge": "Heile 10 Leben.", "tun": [["heile", 10]], "dann": "Jetzt stimmt es wieder. Bei einer von euch."}]},
	"wegweiser": {"name": "Der Wegweiser", "text": "Ein Wegweiser mit vier Armen. „Hollern“ zeigt nach oben, „Hollern“ nach unten, „Hollern“ nach links. Der vierte Arm ist abgebrochen.", "wahl": [
		{"text": "Dem linken Arm folgen", "folge": "Finde 45 Lohn.", "tun": [["lohn", 45]], "dann": "Du kommst nach einer Stunde wieder am selben Schild an. Aber mit vollen Taschen."},
		{"text": "Den vierten Arm suchen", "folge": "Finde eine seltene Karte. Verliere 5 Leben.", "tun": [["leben", -5], ["karte_rang", "s"]], "dann": "Er steckt im Schutt. „Nach Hause“ steht darauf, und er zeigt auf dich."},
		{"text": "Das Schild geraderücken", "folge": "Finde 8 Erz.", "tun": [["erz", 8]], "dann": "Der Nächste soll es leichter haben. Oder die Nächste."}]},
	"suppenkueche": {"name": "Suppe im Dunkeln", "text": "Ein Topf Suppe steht auf einem Dreibein, mitten in der Strecke, und dampft. Daneben ein Löffel und ein Zettel: „Zwei Kellen, mehr nicht. O.“", "wahl": [
		{"text": "Zwei Kellen nehmen", "folge": "Heile ein Viertel deines Lebens.", "tun": [["heile_p", 25]], "dann": "Es ist dieselbe Suppe wie oben. Sogar der Löffel hat dieselbe Delle."},
		{"text": "Den ganzen Topf leeren", "folge": "Heile alles. Verliere 5 höchstes Leben.", "tun": [["max", -5], ["heile_p", 100]], "dann": "Satt. So satt, dass dir ein paar Dinge egal werden, die dir vorher wichtig waren."},
		{"text": "Einen Trank in die Suppe geben", "folge": "Gib einen Trank her. Höchstes Leben +9.", "braucht": ["traenke", 1], "tun": [["trank_weg"], ["max", 9]], "dann": "Der Dampf wird erst grün, dann golden. Man könnte ein Rezept daraus machen."}]},
	"hoehenmesser": {"name": "Die Grubenuhr", "text": "Eine Taschenuhr hängt an einem Faden von der Decke. Sie läuft rückwärts, und mit jedem Ticken wird die Lampe ein wenig heller.", "wahl": [
		{"text": "Die Uhr aufziehen", "folge": "Schärfe 2 zufällige Karten. Verliere 7 Leben.", "tun": [["leben", -7], ["schaerfe", 2]], "dann": "Einen Augenblick lang bist du jünger. Es war ein anstrengendes Jahr."},
		{"text": "Sie anhalten", "folge": "Heile 18 Leben.", "tun": [["heile", 18]], "dann": "In der Stille holst du nach, was du an Schlaf versäumt hast."},
		{"text": "Den Faden durchschneiden", "folge": "Finde 50 Lohn.", "tun": [["lohn", 50]], "dann": "Sie fällt nach oben. Den Faden nimmst du mit, er ist aus Silber."}]},
	"kinderzeichnung": {"name": "Kreide an der Wand", "text": "Jemand hat mit Kreide eine Tür an den Fels gemalt, mit Klinke und Briefschlitz. Ganz unten, in Kniehöhe, ist noch eine zweite, viel kleinere.", "wahl": [
		{"text": "An die große Tür klopfen", "folge": "Nimm eine von 4 Karten.", "tun": [["karten", 4]], "dann": "„Es ist offen“, sagt jemand. Dahinter ist ein Regal, sonst nichts."},
		{"text": "An die kleine Tür klopfen", "folge": "Finde einen Trank und 15 Lohn.", "tun": [["trank", 1], ["lohn", 15]], "dann": "Etwas wird durch den Schlitz geschoben, sehr eilig, und dann wird kichernd davongelaufen."},
		{"text": "Ein Fenster dazumalen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Es zieht ein wenig. Du wirfst hinaus, was du nicht mehr brauchst."}]},
	"holzlager": {"zone": "alter_mann", "name": "Das Holzlager", "text": "Hundert Stempel Fichte, sauber geschichtet, und es riecht nach Wald. Auf jedem steht ein Vorname. Auf dem obersten steht noch keiner.", "wahl": [
		{"text": "Deinen Namen einritzen", "folge": "Nimm die Karte „Schwerer Stempel“ mit. Höchstes Leben +3.", "tun": [["karte", "schwerer_stempel"], ["max", 3]], "dann": "Er trägt sich leichter, als er aussieht. Als würde jemand am anderen Ende mit anpacken."},
		{"text": "Holz verkaufen", "folge": "Finde 50 Lohn.", "tun": [["lohn", 50]], "dann": "Krummholz nimmt Holz. Er schweigt dabei länger als sonst."},
		{"text": "Dich daraufsetzen", "folge": "Heile 14 Leben.", "tun": [["heile", 14]], "dann": "Irgendwo im Stapel zählt jemand leise bis hundert und fängt wieder an."}]},
	"sprengkiste": {"zone": "alter_mann", "name": "Kiste mit Aufschrift", "text": "„Nicht öffnen“, steht auf der Kiste. Darunter: „Wirklich nicht.“ Darunter, in deiner Handschrift: „Na gut.“", "wahl": [
		{"text": "Öffnen", "folge": "Ein Relikt oder ein Knall, der 13 Leben kostet.", "tun": [["glueck", 60, [["relikt"]], [["leben", -13], ["schaerfe", 1]]]], "dann": "Holzwolle, noch mehr Holzwolle und darin, sorgfältig eingewickelt, ein Geschenk.", "sonst": "Du hattest dich gewarnt. Immerhin hat der Knall etwas geschärft."},
		{"text": "Den Deckel zunageln", "folge": "Finde 6 Erz.", "tun": [["erz", 6]], "dann": "Aus der Kiste kommt ein Seufzer der Erleichterung."},
		{"text": "Vorsichtig das Pulver nehmen", "folge": "Nimm die Karte „Schrämen“ mit.", "tun": [["karte", "schraemen"]], "dann": "Schwarz, fein und ein bisschen warm. Es rieselt von selbst in deinen Beutel."}]},
	"fahrkorb": {"zone": "alter_mann", "name": "Der leere Förderkorb", "text": "Ein Förderkorb hält neben dir, das Gitter gleitet auf. Es ist niemand darin, aber der Boden federt nach, als wäre gerade jemand ausgestiegen.", "wahl": [
		{"text": "Ein Stück mitfahren", "folge": "Heile 8 Leben. Finde 25 Lohn.", "tun": [["heile", 8], ["lohn", 25]], "dann": "Er hält dreimal, ohne dass jemand zusteigt. Beim dritten Mal rückst du trotzdem."},
		{"text": "Die Bodenklappe öffnen", "folge": "Kampf gegen zwei leere Kittel. Danach ein Relikt.", "tun": [["kampf", ["leerer_kittel", "leerer_kittel"]]], "dann": "Darunter hängt ihre Garderobe."},
		{"text": "Ihn leer hinunterschicken", "folge": "Höchstes Leben +3.", "tun": [["max", 3]], "dann": "Weit unten klingelt es. Dann ruft jemand: „Danke!“"}]},
	"stammtisch": {"zone": "unterhollern", "name": "Die Schenke zum Anker", "text": "Es brennt Licht, es riecht nach Bier, und am Tresen steht ein volles Glas mit deinem Namen auf dem Deckel. Alle Stühle sind besetzt. Von Mänteln.", "wahl": [
		{"text": "Das Glas austrinken", "folge": "Heile ein Drittel deines Lebens.", "tun": [["heile_p", 33]], "dann": "Es ist schon bezahlt, sagt ein Mantel. Oder sein Schatten."},
		{"text": "Eine Runde ausgeben", "folge": "Gib 40 Lohn. Finde ein Relikt.", "braucht": ["lohn", 40], "tun": [["lohn", -40], ["relikt"]], "dann": "Vierzehn leere Ärmel heben vierzehn Gläser. Einer schiebt dir etwas über den Tresen."},
		{"text": "Die Flaschen im Regal nehmen", "folge": "Finde 2 Tränke. Verliere 6 Leben.", "tun": [["leben", -6], ["trank", 2]], "dann": "Die Mäntel sehen weg. Die Tür leider nicht."}]},
	"schulzimmer": {"zone": "unterhollern", "name": "Das Schulzimmer", "text": "Zwanzig Bänke, zwanzig aufgeschlagene Hefte, und an der Tafel steht: „Was ich vergessen habe“. Ein Platz ist frei, die Tinte im Glas ist nass.", "wahl": [
		{"text": "Dich setzen und schreiben", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"], ["merke", "schule"]], "dann": "Du füllst eine Seite. Danach weißt du nicht mehr, womit."},
		{"text": "Vom Nachbarn abschreiben", "folge": "Verdopple eine Karte deiner Wahl. Verliere 6 höchstes Leben.", "tun": [["max", -6], ["wahl", "verdoppeln"]], "dann": "Seine Handschrift ist deine, nur ordentlicher."},
		{"text": "Die Tafel wischen", "folge": "Finde 9 Erz.", "tun": [["erz", 9]], "dann": "Der Kreidestaub leuchtet ein wenig. Du kehrst ihn in deinen Beutel."}]},
	"fundbuero": {"zone": "unterhollern", "name": "Das Fundbüro", "text": "Hinter dem Schalter hängt eine Mütze in der Luft. „Name? Verlustdatum? Gegenstand?“ Im Regal hinter ihr steht dein alter Teddybär.", "wahl": [
		{"text": "Etwas als verloren melden", "folge": "Gib ein zufälliges Relikt her. Nimm zwei andere.", "braucht": ["relikte", 1], "tun": [["relikt_weg"], ["relikt"], ["relikt"]], "dann": "„Hat sich angefunden“, sagt die Mütze und stempelt. „Und das hier wohl auch.“"},
		{"text": "Den Bären abholen", "folge": "Höchstes Leben +7.", "tun": [["max", 7]], "dann": "Er ist kleiner als in deiner Erinnerung. Er riecht nach Marthe, sieben Jahre alt."},
		{"text": "Die Gebühr bezahlen und wühlen", "folge": "Gib 35 Lohn. Nimm eine von 5 Karten.", "braucht": ["lohn", 35], "tun": [["lohn", -35], ["karten", 5]], "dann": "„Alles in diesem Karton gehört Ihnen. Ich frage nicht, warum.“"}]},
	"fenster": {"zone": "unterhollern", "name": "Licht im dritten Stock", "text": "Du kennst das Haus, es steht auch oben. Aber oben ist der dritte Stock seit Jahren dunkel. Jetzt winkt jemand herunter.", "wahl": [
		{"text": "Hinaufgehen", "folge": "Heile die Hälfte deines Lebens. Verliere 30 Lohn.", "tun": [["lohn", -30], ["heile_p", 50], ["merke", "dritter_stock"]], "dann": "Es gibt Kuchen. Du bleibst, bis das Licht ausgeht, und deine Taschen sind danach leichter."},
		{"text": "Zurückwinken", "folge": "Finde einen Trank.", "tun": [["trank", 1]], "dann": "Etwas wird heruntergeworfen, in ein Taschentuch geknotet."},
		{"text": "Schnell weitergehen", "folge": "Finde 30 Lohn.", "tun": [["lohn", 30]], "dann": "Auf der Treppe vor dem Haus liegt Kleingeld. Du zählst lieber nicht nach."}],
		"spaeter": {"merk": "dritter_stock", "name": "Wieder das Haus", "text": "Im dritten Stock brennt kein Licht. Aber die Haustür steht offen, und auf der untersten Stufe steht ein Teller, mit einem zweiten zugedeckt.", "wahl": [
			{"text": "Den Kuchen essen", "folge": "Heile 20 Leben. Höchstes Leben +4.", "tun": [["max", 4], ["heile", 20], ["vergiss", "dritter_stock"]], "dann": "Unter dem Teller liegt ein Zettel: „Du warst dünn. Komm bald wieder.“"},
			{"text": "Den Teller zurückbringen", "folge": "Finde ein Relikt.", "tun": [["relikt"], ["vergiss", "dritter_stock"]], "dann": "Oben ist die Wohnung leer und besenrein. Nur auf dem Fensterbrett steht etwas für dich."}]}},
	"waschhaus": {"zone": "unterhollern", "name": "Das Waschhaus", "text": "In sechs Kesseln kocht Wäsche. Der Schaum ist grau vom Grubenstaub, und in jedem Kessel dreht sich dasselbe rot gestreifte Hemd.", "wahl": [
		{"text": "Den Schal mitwaschen", "folge": "Schärfe 2 zufällige Karten.", "tun": [["schaerfe", 2]], "dann": "Er kommt heraus wie neu. Nein, er kommt heraus, als wäre er nie alt gewesen."},
		{"text": "Baden", "folge": "Heile 22 Leben.", "tun": [["heile", 22]], "dann": "Das Wasser wird schwarz, dann klar, dann tief. Da steigst du lieber aus."},
		{"text": "Die Taschen der Hemden leeren", "folge": "Finde 65 Lohn. Kampf gegen zwei Wäschegeister, danach ein Relikt.", "tun": [["lohn", 65], ["kampf", ["waeschegeist", "waeschegeist"]]], "dann": "Das hätten sie dir auch so gegeben, sagen ihre Ärmel."}]},
	"zeitungsjunge": {"zone": "unterhollern", "name": "Extrablatt", "text": "Ein Junge ruft Schlagzeilen in die leere Straße. Die Zeitung ist von morgen. Auf Seite drei ist ein Bild von dir, in einem Kampf, den du noch nicht hattest.", "wahl": [
		{"text": "Eine Zeitung kaufen", "folge": "Gib 15 Lohn. Schärfe eine Karte deiner Wahl.", "braucht": ["lohn", 15], "tun": [["lohn", -15], ["wahl", "schaerfen"]], "dann": "Immerhin weißt du jetzt, womit du gewinnst."},
		{"text": "Die Todesanzeigen lesen", "folge": "Verliere 6 Leben. Finde eine kostbare Karte.", "tun": [["leben", -6], ["karte_rang", "k"]], "dann": "Eine ist leer, nur der Rand ist schon gedruckt. Du reißt sie heraus."},
		{"text": "Ihm deine Mütze schenken", "folge": "Finde 10 Erz.", "tun": [["erz", 10]], "dann": "„Hab schon eine“, sagt er und gibt dir seine. Es ist dieselbe."}]},
	"pfandhaus": {"zone": "unterhollern", "name": "Das Pfandhaus", "text": "Im Schaufenster liegen Eheringe, Zahnbrücken und ein Schatten, ordentlich gefaltet. „Leihe auf alles“, steht auf dem Schild. „Auch auf Zeit.“", "wahl": [
		{"text": "Zeit verpfänden", "folge": "Verliere 9 höchstes Leben. Finde 150 Lohn.", "tun": [["max", -9], ["lohn", 150]], "dann": "Der Pfandleiher schneidet etwas von dir ab, das du nicht siehst, und wiegt es."},
		{"text": "Etwas auslösen", "folge": "Gib 75 Lohn. Finde ein Relikt.", "braucht": ["lohn", 75], "tun": [["lohn", -75], ["relikt"]], "dann": "Der Zettel daran trägt deine Unterschrift. Gestern datiert."},
		{"text": "Nur schauen", "folge": "Heile 6 Leben.", "tun": [["heile", 6]], "dann": "Der gefaltete Schatten winkt dir unauffällig zu."}]},
	"standesamt": {"zone": "unterhollern", "name": "Das Standesamt", "text": "Eine Schlange aus zwanzig Hüten wartet vor dem Schalter. Der Beamte ohne Kopf fragt: „Geburt, Heirat oder Irrtum?“", "wahl": [
		{"text": "„Irrtum“, sagen", "folge": "Tausche eine Karte deiner Wahl gegen eine zufällige seltene.", "tun": [["wahl", "tauschen"]], "dann": "Er streicht einen Eintrag und schreibt einen anderen. Du fühlst dich nicht anders. Fast nicht."},
		{"text": "„Geburt“, sagen", "folge": "Höchstes Leben +6. Verliere 6 Leben.", "tun": [["max", 6], ["leben", -12]], "dann": "„Noch einmal?“, fragt er. „Bitte sehr. Das kann kurz ziehen.“"},
		{"text": "Dich hinten anstellen", "folge": "Finde 20 Lohn. Heile 8 Leben.", "tun": [["lohn", 20], ["heile", 8]], "dann": "Es dauert so lange, dass man dir eine Entschädigung zahlt."}]},
	"musikpavillon": {"zone": "unterhollern", "name": "Der Pavillon", "text": "Ein Orchester aus Instrumenten ohne Musiker spielt einen Walzer. Der Platz des Schlagzeugs ist leer. Alle warten auf den Einsatz.", "wahl": [
		{"text": "Dich ans Schlagzeug setzen", "folge": "Nimm die Karte „Drei kurz, einmal lang“ mit. Verliere 7 Leben.", "tun": [["leben", -7], ["karte", "drei_kurz"]], "dann": "Dein Arm kennt den Takt. Der Rest von dir kommt kaum nach."},
		{"text": "Tanzen", "folge": "Heile 15 Leben.", "tun": [["heile", 15]], "dann": "Jemand führt. Du siehst ihn nicht, aber er tritt dir kein einziges Mal auf den Fuß."},
		{"text": "Das Kleingeld aus dem Hut nehmen", "folge": "Finde 45 Lohn.", "tun": [["lohn", 45]], "dann": "Die Tuba spielt dir einen sehr enttäuschten Ton hinterher."}]},
	"friedhof": {"zone": "unterhollern", "name": "Der kurze Friedhof", "text": "Vierzehn Gräber, alle mit frischen Blumen, alle ohne Namen. Am Tor hängt ein Meißel an einer Schnur und ein Schild: „Falls es Ihnen einfällt.“", "wahl": [
		{"text": "Einen Namen einmeißeln", "folge": "Verliere 10 Leben. Finde ein Relikt.", "tun": [["leben", -10], ["relikt"], ["merke", "name_gemeisselt"]], "dann": "Du weißt nicht, woher du ihn hast. Aber er stimmt, das merkt man am Wind."},
		{"text": "Die Blumen gießen", "folge": "Höchstes Leben +5.", "tun": [["max", 5]], "dann": "Sie drehen die Köpfe nach dir. Es ist nicht unangenehm."},
		{"text": "Eine Karte begraben", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Morgen werden auch hier Blumen stehen."}]},
	"bruecke": {"zone": "unterhollern", "name": "Die Brücke ohne Fluss", "text": "Unter der Brücke ist kein Wasser, nur noch eine Stadt, kleiner und weiter weg. Ein Angler sitzt auf dem Geländer.", "wahl": [
		{"text": "Mitangeln", "folge": "Ein Relikt, 60 Lohn oder ein alter Stiefel.", "tun": [["glueck", 40, [["relikt"]], [["glueck", 60, [["lohn", 60]], [["erz", 5]]]]]], "dann": "Es zieht gewaltig. „Na also“, sagt der Angler.", "sonst": "„Kleiner Fang“, sagt der Angler. „Aber was man nicht vergisst, das ist nicht verloren.“"},
		{"text": "Ihm Gesellschaft leisten", "folge": "Heile 16 Leben.", "tun": [["heile", 16]], "dann": "Er redet nicht. Das ist das Beste daran."},
		{"text": "Etwas hinunterwerfen", "folge": "Verliere 25 Lohn. Schärfe 2 zufällige Karten.", "braucht": ["lohn", 25], "tun": [["lohn", -25], ["schaerfe", 2]], "dann": "Du hörst es sehr lange nicht aufschlagen. Dann ruft jemand empört herauf und wirft etwas zurück."}]},
	"baeckerei": {"zone": "unterhollern", "name": "Die Bäckerei", "text": "Frisches Brot in allen Regalen. Am Ofen steht ein Schild: „Gebacken aus dem, was übrig blieb.“ Es duftet nach deinem fünften Geburtstag.", "wahl": [
		{"text": "Schwarzbrot kaufen", "folge": "Gib 30 Lohn. Finde das Relikt „Schwarzbrot“.", "braucht": ["lohn", 30], "tun": [["lohn", -30], ["relikt", "schwarzbrot"]], "dann": "Es wiegt so viel wie ein kleiner Hund und ist auch so warm."},
		{"text": "Den Kuchen im Fenster essen", "folge": "Heile alles. Eine zufällige Karte „Brotzeit“ landet im Deck.", "tun": [["heile_p", 100], ["karte", "brotzeit"]], "dann": "Fünf Kerzen. Du pustest, und irgendwo oben geht ein Licht aus."},
		{"text": "Mehl mitnehmen", "folge": "Finde einen Trank.", "tun": [["trank", 1]], "dann": "In der Tüte ist kein Mehl. Aber es ist etwas Gutes."}]},
	"strassenbahn": {"zone": "unterhollern", "name": "Haltestelle Hollern Ost", "text": "Die Bahn hat Verspätung. Laut Fahrplan siebzig Jahre, laut Anzeige zwei Minuten. Auf der Bank liegt ein Fahrschein mit deinem Lochmuster.", "wahl": [
		{"text": "Warten", "folge": "Verliere 5 Leben. Finde 40 Lohn und 5 Erz.", "tun": [["leben", -5], ["lohn", 40], ["erz", 5]], "dann": "Es werden zwei sehr lange Minuten. Dafür liegt auf dem Bahnsteig einiges herum."},
		{"text": "Den Fahrschein entwerten", "folge": "Nimm eine von 4 Karten.", "tun": [["karten", 4]], "dann": "Es klingelt, ein Luftzug, und du stehst eine Haltestelle weiter."},
		{"text": "Zu Fuß gehen", "folge": "Heile 7 Leben.", "tun": [["heile", 7]], "dann": "Hinter dir kommt die Bahn. Natürlich."}]},
	"ruderboot": {"zone": "meer", "name": "Das Ruderboot", "text": "Ein Boot liegt am Ufer, das es nicht geben sollte. Zwei Ruder, eine Decke, ein Korb mit Broten. Am Bug steht in Kinderschrift: „für zwei“.", "wahl": [
		{"text": "Einsteigen und rudern", "folge": "Heile 20 Leben. Verliere 20 Lohn.", "tun": [["lohn", -20], ["heile", 20]], "dann": "Auf halber Strecke wird das andere Ruder leichter. Du siehst nicht hin."},
		{"text": "Die Brote essen", "folge": "Höchstes Leben +5.", "tun": [["max", 5]], "dann": "Leberwurst. Jemand hat die Rinde abgeschnitten, so wie du es magst."},
		{"text": "Das Boot umdrehen", "folge": "Finde ein Relikt. Verliere 9 Leben.", "tun": [["leben", -9], ["relikt"]], "dann": "Darunter schläft etwas mit vielen Zähnen auf etwas mit viel Glanz."}]},
	"leuchtfeuer": {"zone": "meer", "name": "Das kleine Leuchtfeuer", "text": "Auf einer Klippe brennt ein Feuer in einem Korb. Es ist fast heruntergebrannt. Draußen hupt etwas Großes, unsicher.", "wahl": [
		{"text": "Holz nachlegen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Du verbrennst, was du entbehren kannst. Das Große hupt zweimal kurz und dreht ab."},
		{"text": "Die Glut mitnehmen", "folge": "Nimm die Karte „Kleine Flamme“ mit. Finde 20 Lohn.", "tun": [["karte", "kleine_flamme"], ["lohn", 20]], "dann": "Hinter dir wird es sehr dunkel. Dann knirscht es, irgendwo weit draußen."},
		{"text": "Dich daran wärmen", "folge": "Heile ein Viertel deines Lebens.", "tun": [["heile_p", 25]], "dann": "Du schläfst ein und wachst zugedeckt auf."}]},
	"muschel": {"zone": "meer", "name": "Die Muschel", "text": "Eine Muschel, so groß wie ein Kinderwagen. Hält man das Ohr daran, hört man nicht das Meer. Man hört den Marktplatz von Hollern, an einem Samstag.", "wahl": [
		{"text": "Zuhören", "folge": "Heile 12 Leben. Schärfe eine zufällige Karte.", "tun": [["heile", 12], ["schaerfe", 1]], "dann": "Jemand ruft nach Marthe. Jemand antwortet."},
		{"text": "Hineinrufen", "folge": "Höchstes Leben +8. Verliere 10 Leben.", "tun": [["max", 8], ["leben", -18]], "dann": "Auf dem Marktplatz wird es still. Dann lachen alle, als hätte jemand einen Witz erzählt, den sie lange vermisst haben."},
		{"text": "Sie aufbrechen", "folge": "Finde 80 Lohn.", "tun": [["lohn", 80]], "dann": "Perlen. Jede hat einen Sprung, und aus jedem Sprung kommt noch ein Rest Musik."}]},
	"flaschen": {"zone": "meer", "name": "Tausend Flaschen", "text": "Der Strand ist voller Flaschen, jede mit einem Zettel. Die meisten fangen gleich an: „Falls du das liest, bin ich“ und dann ist die Tinte verlaufen.", "wahl": [
		{"text": "Zehn davon öffnen", "folge": "Finde einen Trank. Nimm eine von 3 Karten.", "tun": [["trank", 1], ["karten", 3]], "dann": "In neun ist Papier. In der zehnten ist noch etwas drin."},
		{"text": "Eine eigene schreiben", "folge": "Gib einen Trank her. Finde ein Relikt.", "braucht": ["traenke", 1], "tun": [["trank_weg"], ["relikt"], ["merke", "flasche"]], "dann": "Du leerst eine und schreibst: „Falls du das liest, bin ich gleich da.“ Es fühlt sich an wie abgeschrieben."},
		{"text": "Pfand sammeln", "folge": "Finde 55 Lohn.", "tun": [["lohn", 55]], "dann": "Krummholz gibt für jede einen Groschen. Er liest sie nicht. Er kennt sie."}]},
	"taucherglocke": {"zone": "meer", "name": "Die Taucherglocke", "text": "Eine Glocke aus Messing hängt an einer Kette ins Wasser. Durch das Bullauge siehst du eine Bank, eine Lampe und noch eine Frau mit rotem Schal, von hinten.", "wahl": [
		{"text": "Hinuntertauchen", "folge": "Verliere 12 Leben. Finde eine kostbare Karte und 10 Erz.", "tun": [["leben", -12], ["karte_rang", "k"], ["erz", 10]], "dann": "Als du ankommst, ist die Bank leer und noch warm. Sie hat dir etwas dagelassen."},
		{"text": "An die Glocke schlagen", "folge": "Heile 14 Leben.", "tun": [["heile", 14]], "dann": "Dreimal kurz, einmal lang. Von drinnen klopft es zurück, ohne sich umzudrehen."},
		{"text": "Die Kette verkaufen", "folge": "Finde 70 Lohn. Verliere 4 höchstes Leben.", "tun": [["max", -4], ["lohn", 70]], "dann": "Man muss auch einmal nicht darüber nachdenken."}]},
	"fischmarkt": {"zone": "meer", "name": "Der Fischmarkt", "text": "Ein Stand auf einem Floß. Die Fischfrau hat Kiemen und beste Laune. „Alles frisch! Fast alles tot! Das meiste davon Fisch!“", "wahl": [
		{"text": "Einen Hering kaufen", "folge": "Gib 25 Lohn. Höchstes Leben +6.", "braucht": ["lohn", 25], "tun": [["lohn", -25], ["max", 6]], "dann": "Er zwinkert noch. Schmeckt aber."},
		{"text": "Den Fang des Tages nehmen", "folge": "Gib 65 Lohn. Finde ein Relikt und einen Trank.", "braucht": ["lohn", 65], "tun": [["lohn", -65], ["relikt"], ["trank", 1]], "dann": "„Im Bauch war noch was“, sagt sie. „Behalt’s. Ich brauch den Platz.“"},
		{"text": "Handeln", "folge": "In zwei von drei Fällen 50 Lohn, sonst kostet es 8 Leben.", "tun": [["glueck", 67, [["lohn", 50]], [["leben", -8]]]], "dann": "„Du gefällst mir“, sagt sie und zahlt für etwas, das du gar nicht verkauft hast.", "sonst": "Sie wirft mit dem Schwertfisch. Sie wirft gut."}]},
	"wrack": {"zone": "meer", "name": "Das Wrack auf dem Trockenen", "text": "Ein Schiff steht aufrecht im Sand, das Deck gefegt, die Tische gedeckt für neununddreißig. An der vierzigsten Stelle steht kein Teller, sondern eine Lampe.", "wahl": [
		{"text": "Die Kapitänskajüte öffnen", "folge": "Kampf gegen einen Matrosen und eine Möwe. Danach ein Relikt.", "tun": [["kampf", ["matrose", "moewe"]]], "dann": "„Wir sind vollzählig!“, ruft jemand, und das ist offenbar ein Problem."},
		{"text": "Dich an den Tisch setzen", "folge": "Heile ein Drittel deines Lebens.", "tun": [["heile_p", 33]], "dann": "Neununddreißig Löffel klappern. Man reicht dir das Salz."},
		{"text": "Die Lampe löschen", "folge": "Finde 12 Erz. Verliere 6 Leben.", "tun": [["leben", -6], ["erz", 12]], "dann": "Es wird ein bisschen dunkler auf der Welt. Dafür glänzt etwas in deiner Hand."}]},
	"gezeiten": {"zone": "meer", "name": "Die Gezeitentafel", "text": "An einem Pfahl hängt eine Tafel: Flut um sechs, Ebbe um zwei. Es sind deine Schichtzeiten. Das Wasser zieht sich gerade zurück, als hätte es Feierabend.", "wahl": [
		{"text": "Auf den Meeresboden gehen", "folge": "Finde 40 Lohn und einen Trank.", "tun": [["lohn", 40], ["trank", 1]], "dann": "Lauter Dinge, die man am Strand verliert: Schaufeln, Eimer, ein halber Sommer."},
		{"text": "Auf die Flut warten", "folge": "Schärfe eine Karte deiner Wahl.", "tun": [["wahl", "schaerfen"]], "dann": "Sie kommt pünktlich und schleift alles, was herumliegt, rund und blank."},
		{"text": "Die Tafel verstellen", "folge": "Höchstes Leben +5. Verliere 25 Lohn.", "tun": [["lohn", -25], ["max", 5]], "dann": "Das Meer hält inne, sieht nach und richtet sich danach."}]},
	"insel": {"zone": "meer", "name": "Die Insel mit dem Baum", "text": "Eine Insel, drei Schritte breit, und darauf ein Apfelbaum in voller Blüte. Er spiegelt sich im Wasser, aber die Spiegelung trägt Früchte.", "wahl": [
		{"text": "Nach dem Spiegelapfel greifen", "folge": "Heile die Hälfte deines Lebens.", "tun": [["heile_p", 50]], "dann": "Er ist kalt und süß, und du bist danach nass bis zur Schulter."},
		{"text": "Vom Holz schneiden", "folge": "Nimm die Karte „Junge Triebe“ mit.", "tun": [["karte", "junge_triebe"]], "dann": "Der Ast schlägt noch in deiner Hand aus."},
		{"text": "Unter dem Baum schlafen", "folge": "Höchstes Leben +7. Verliere 40 Lohn.", "braucht": ["lohn", 40], "tun": [["max", 7], ["lohn", -40]], "dann": "Beim Aufwachen ist der Baum kahl, und du hast Blüten in allen Taschen. Wo vorher das Geld war."}]},
	"walbauch": {"zone": "meer", "name": "Der offene Mund", "text": "Am Ufer liegt etwas Riesiges und schläft mit offenem Maul. Drinnen brennt Licht. Man hört Teller klappern.", "wahl": [
		{"text": "Hineingehen", "folge": "Nimm eine von 5 Karten. Verliere 8 Leben.", "tun": [["leben", -8], ["karten", 5]], "dann": "Eine kleine Küche, ein großer Tisch. „Nimm dir was“, sagt jemand. „Aber mach die Zähne hinter dir zu.“"},
		{"text": "Ihm die Zähne putzen", "folge": "Finde ein Relikt. Verliere 14 Leben.", "tun": [["leben", -14], ["relikt"]], "dann": "Hinter dem letzten Backenzahn steckte das schon seit Jahren. Er brummt dankbar. Das wirft dich um."},
		{"text": "Ihn zudecken", "folge": "Heile 10 Leben.", "tun": [["heile", 10]], "dann": "Mit was? Mit dem Strand. Es dauert, aber es beruhigt."}]},
	"nebelhorn": {"zone": "meer", "name": "Die Fähre", "text": "Eine Fähre legt an. Der Fährmann hat die Hand schon ausgestreckt. „Hin oder zurück?“, fragt er. „Zurück ist teurer.“", "wahl": [
		{"text": "„Hin“", "folge": "Gib 15 Lohn. Heile 25 Leben.", "braucht": ["lohn", 15], "tun": [["lohn", -15], ["heile", 25]], "dann": "Er rudert schweigend. An der anderen Seite sieht es genauso aus, aber deine Füße sind trocken."},
		{"text": "„Zurück“", "folge": "Gib 90 Lohn. Finde eine kostbare Karte.", "braucht": ["lohn", 90], "tun": [["lohn", -90], ["karte_rang", "k"]], "dann": "Einen Augenblick lang stehst du in deiner alten Küche. Du nimmst mit, was du damals hättest mitnehmen sollen."},
		{"text": "Ihm das Ruder abnehmen", "folge": "Verdopple eine Karte deiner Wahl. Verliere 8 Leben.", "tun": [["leben", -8], ["wahl", "verdoppeln"]], "dann": "Er lässt sofort los und setzt sich. „Endlich“, sagt er. Du bist trotzdem lieber ausgestiegen."}]},
	"perlentaucherin": {"zone": "meer", "name": "Die Perlentaucherin", "text": "Eine Frau taucht auf, holt Luft und legt dir eine Perle hin. „Halt mal“, sagt sie und ist wieder weg. Es liegen schon sehr viele da.", "wahl": [
		{"text": "Geduldig warten", "folge": "Finde 10 Erz.", "tun": [["erz", 10]], "dann": "Nach der dreißigsten kommt sie nicht mehr. Du wartest noch ein bisschen länger, als nötig wäre."},
		{"text": "Selbst tauchen", "folge": "Verliere 7 Leben. Finde einen Trank und 35 Lohn.", "tun": [["leben", -7], ["trank", 1], ["lohn", 35]], "dann": "Unten winkt sie dich zur Seite. Sie hat hier ihre Ordnung."},
		{"text": "Eine Perle verschlucken", "folge": "In der Hälfte der Fälle +12 höchstes Leben, sonst −4.", "tun": [["glueck", 50, [["max", 12]], [["max", -4]]]], "dann": "Warm, erst im Hals, dann überall.", "sonst": "Das war ein Zahn."}]},
	"sternwarte": {"zone": "himmel", "name": "Die Sternwarte", "text": "Eine Kuppel ohne Wände. Durch das Fernrohr siehst du Hollern von unten, jede Straße, jedes Dach, und auf einem davon jemanden mit einem Fernrohr.", "wahl": [
		{"text": "Winken", "folge": "Höchstes Leben +6.", "tun": [["max", 6], ["merke", "gewinkt"]], "dann": "Die Gestalt lässt das Fernrohr sinken. Dann winkt sie zurück, mit dem linken Arm. Er ist sehr grau."},
		{"text": "Das Fernrohr scharf stellen", "folge": "Schärfe 2 zufällige Karten.", "tun": [["schaerfe", 2]], "dann": "Alles wird klarer. Auch das, was du lieber unscharf hattest."},
		{"text": "Die Linse ausbauen", "folge": "Finde 85 Lohn. Verliere 5 Leben.", "tun": [["leben", -5], ["lohn", 85]], "dann": "Glas, so klar, dass du dich daran schneidest, ehe du es siehst."}]},
	"wolkenbank": {"zone": "himmel", "name": "Die Wolkenbank", "text": "Eine Bank. Eine echte, aus Wolke, mit Schalter, Kassierer und einer Schnur, an der ein Bleistift hängt. „Sie wünschen?“", "wahl": [
		{"text": "Etwas einzahlen", "folge": "Gib 50 Lohn. Beim nächsten Mal bekommst du mehr zurück.", "braucht": ["lohn", 50], "tun": [["lohn", -50], ["merke", "eingezahlt"]], "dann": "„Wir bewahren alles auf“, sagt der Kassierer. „Das ist ja das Unglück.“"},
		{"text": "Einen Kredit aufnehmen", "folge": "Finde 120 Lohn. Verliere 7 höchstes Leben.", "tun": [["lohn", 120], ["max", -7]], "dann": "Die Zinsen werden in Jahren berechnet. In deinen."},
		{"text": "Den Bleistift stehlen", "folge": "Kampf gegen ein Wolkenschaf und eine Krähe. Danach ein Relikt.", "tun": [["kampf", ["wolkenschaf", "kraehe"]]], "dann": "Es ist ihr einziger."}],
		"spaeter": {"merk": "eingezahlt", "name": "Ihr Konto", "text": "„Frau Kolk“, sagt der Kassierer, „Ihr Guthaben hat sich entwickelt.“ Er schiebt dir ein Tablett hin. Dahinter steht eine Schlange von Leuten, die alle deinen Schal tragen.", "wahl": [
			{"text": "Alles abheben", "folge": "Finde 160 Lohn.", "tun": [["lohn", 160], ["vergiss", "eingezahlt"]], "dann": "Es ist mehr, als du eingezahlt hast. Er sieht dich sehr lange an. „Von den anderen“, sagt er."},
			{"text": "In Sachwerten auszahlen lassen", "folge": "Finde ein Relikt und einen Trank.", "tun": [["relikt"], ["trank", 1], ["vergiss", "eingezahlt"]], "dann": "„Eine kluge Wahl“, sagt er. „Die letzte Frau Kolk nahm Bargeld.“"}]}},
	"drachenschnur": {"zone": "himmel", "name": "Die Schnur", "text": "Vom Himmel hängt eine Drachenschnur herunter, gespannt, als würde oben noch jemand halten. Am Ende ist ein Holzgriff, abgewetzt von einer kleinen Hand.", "wahl": [
		{"text": "Daran ziehen", "folge": "Finde ein Relikt. Verliere 8 Leben.", "tun": [["leben", -8], ["relikt"]], "dann": "Es zieht zurück, viel stärker. Dann gibt es nach, und etwas fällt dir vor die Füße."},
		{"text": "Festhalten", "folge": "Heile 24 Leben.", "tun": [["heile", 24]], "dann": "Zehn Schritte hoch, zehn Schritte weit. So leicht warst du lange nicht."},
		{"text": "Die Schnur kappen", "folge": "Entferne eine Karte deiner Wahl.", "tun": [["wahl", "entfernen"]], "dann": "Irgendwo ruft ein Kind: „He!“ Dann lacht es."}]},
	"regenfass": {"zone": "himmel", "name": "Das Regenfass", "text": "Ein Fass fängt Regen auf, der von unten kommt. Jeder Tropfen zeigt beim Auftreffen ganz kurz ein Gesicht.", "wahl": [
		{"text": "Trinken", "folge": "Heile ein Drittel deines Lebens.", "tun": [["heile_p", 33]], "dann": "Sie schmecken alle verschieden. Einer schmeckt nach Zuhause."},
		{"text": "Fläschchen füllen", "folge": "Finde 2 Tränke. Verliere 3 höchstes Leben.", "tun": [["max", -3], ["trank", 2]], "dann": "Drinnen flüstert es weiter, sehr leise, wie Leute im Theater."},
		{"text": "Das Fass umstoßen", "folge": "Finde 14 Erz. Verliere 8 Leben.", "tun": [["leben", -8], ["erz", 14]], "dann": "Sie rauschen davon, nach oben. In Hollern wird es morgen regnen."}]},
	"postflieger": {"zone": "himmel", "name": "Der Postflieger", "text": "Ein Flugzeug aus gefaltetem Papier landet neben dir. Der Pilot ist ein Spatz. „Kolk? Unterschreiben Sie hier. Und hier. Und hier für die andere.“", "wahl": [
		{"text": "Für beide unterschreiben", "folge": "Verdopple eine Karte deiner Wahl.", "tun": [["wahl", "verdoppeln"]], "dann": "„Die andere hat auch für Sie unterschrieben“, sagt der Spatz. „Das gleicht sich aus.“"},
		{"text": "Einen Brief aufgeben", "folge": "Gib 30 Lohn. Höchstes Leben +7.", "braucht": ["lohn", 30], "tun": [["lohn", -30], ["max", 7]], "dann": "An wen? „An alle“, sagst du. Der Spatz pfeift durch den Schnabel. Das wird Überstunden geben."},
		{"text": "Das Papier behalten", "folge": "Nimm eine von 4 Karten.", "tun": [["karten", 4]], "dann": "Der Spatz geht zu Fuß nach Hause."}]},
	"mondfaehre": {"zone": "himmel", "name": "Der Mond im Netz", "text": "Zwei Fischer haben den Mond gefangen. Er liegt in ihrem Netz, brummt leise und passt nicht ins Boot. „Hilf mal“, sagen sie.", "wahl": [
		{"text": "Den Mond freilassen", "folge": "Höchstes Leben +5. Heile 15 Leben.", "tun": [["max", 5], ["heile", 15]], "dann": "Er steigt langsam, wie jemand, der so tut, als hätte er es nicht eilig."},
		{"text": "Ein Stück abschneiden", "folge": "Finde eine kostbare Karte. Verliere 11 Leben.", "tun": [["leben", -11], ["karte_rang", "k"]], "dann": "Er ist aus etwas zwischen Käse und Marmor und wehrt sich."},
		{"text": "Den Fischern helfen", "folge": "Finde 75 Lohn.", "tun": [["lohn", 75]], "dann": "Sie zahlen gut. In dieser Nacht bleibt es irgendwo dunkel."}]},
	"treppe": {"zone": "himmel", "name": "Treppe ins Nichts", "text": "Eine Wendeltreppe steht frei in der Luft. Oben ist eine Tür. Unten auch. Es ist dieselbe Tür, das sieht man am Kratzer.", "wahl": [
		{"text": "Hinaufgehen", "folge": "Heile 16 Leben. Finde 16 Lohn.", "tun": [["heile", 16], ["lohn", 16]], "dann": "Du kommst unten heraus, sechzehn Stufen reicher."},
		{"text": "Hinuntergehen", "folge": "Schärfe eine Karte deiner Wahl. Verliere 5 Leben.", "tun": [["leben", -5], ["wahl", "schaerfen"]], "dann": "Du kommst oben heraus. Es zieht, und jemand hat gerade die Tür hinter sich zugemacht."},
		{"text": "Die Treppe zerlegen", "folge": "Finde ein Relikt. Verliere 6 höchstes Leben.", "tun": [["max", -6], ["relikt"]], "dann": "Aus der letzten Stufe wird es dir zu hoch. Aber da war die Neugier schon größer."}]},
	"uhrwerk": {"zone": "himmel", "name": "Das Räderwerk der Nacht", "text": "Hinter einer Wolke stehen Zahnräder, haushoch, und drehen die Sterne. Eines klemmt. Darum ist es hier seit Jahren Viertel vor vier.", "wahl": [
		{"text": "Das Rad freischlagen", "folge": "Verliere 13 Leben. Finde ein Relikt.", "tun": [["leben", -13], ["relikt"], ["merke", "nacht_geht"]], "dann": "Es ruckt. Zum ersten Mal seit Langem wird es ein bisschen später."},
		{"text": "Ein Zahnrad mitnehmen", "folge": "Finde 60 Lohn. Finde 6 Erz.", "tun": [["lohn", 60], ["erz", 6]], "dann": "Jetzt fehlt eine Sekunde. Wer weiß, wem."},
		{"text": "Ölen", "folge": "Gib einen Trank her. Höchstes Leben +10.", "braucht": ["traenke", 1], "tun": [["trank_weg"], ["max", 10]], "dann": "Es schnurrt wie eine Katze, die man lange nicht gestreichelt hat."}]},
	"vogelschwarm": {"zone": "himmel", "name": "Zeisigs Vögel", "text": "Tausend Kanarienvögel sitzen auf einem Drahtseil, das nirgends befestigt ist. Alle sehen dich an. Einer rückt zur Seite.", "wahl": [
		{"text": "Dich daraufsetzen", "folge": "Heile ein Viertel deines Lebens. Finde einen Trank.", "tun": [["heile_p", 25], ["trank", 1]], "dann": "Es schwankt. Dann singen sie, und es schwankt im Takt."},
		{"text": "Eine Feder erbitten", "folge": "Finde das Relikt „Kanarienfeder“.", "tun": [["relikt", "kanarienfeder"]], "dann": "Eine einzelne fällt. Alle tun so, als wäre es ihre gewesen."},
		{"text": "In die Hände klatschen", "folge": "Finde 55 Lohn.", "tun": [["lohn", 55]], "dann": "Sie fliegen alle auf einmal, nach oben. Was sie fallen lassen, glänzt."}]},
	"schneekugel": {"zone": "himmel", "name": "Die Schneekugel", "text": "In einer Kugel aus Glas schneit es auf ein winziges Hollern. Vor der Kaue steht eine winzige Frau und kehrt. Sie hält inne und sieht herauf.", "wahl": [
		{"text": "Schütteln", "folge": "Tausche eine Karte deiner Wahl gegen eine zufällige seltene.", "tun": [["wahl", "tauschen"]], "dann": "Es schneit stärker. Um dich herum auch."},
		{"text": "Vorsichtig wärmen", "folge": "Heile 20 Leben.", "tun": [["heile", 20]], "dann": "Der Schnee darin schmilzt, und die Frau lehnt den Besen an die Wand."},
		{"text": "Mitnehmen", "folge": "Finde 70 Lohn. Verliere 4 höchstes Leben.", "tun": [["max", -4], ["lohn", 70]], "dann": "Krummholz nimmt sie wortlos. In dieser Woche fragt oben niemand, warum es so rüttelt."}]},
	"gewitterkoch": {"zone": "himmel", "name": "Der Gewitterkoch", "text": "Ein Mann rührt in einem Kessel Gewitter. „Zu wenig Salz“, murmelt er. „Immer zu wenig Salz.“ Es blitzt im Topf.", "wahl": [
		{"text": "Probieren", "folge": "Verliere 9 Leben. Nimm die Karte „Zorn der Tiefe“ mit.", "tun": [["leben", -9], ["karte", "zorn"]], "dann": "Scharf. Sehr scharf. Du siehst eine Weile lang nur die Umrisse der Dinge."},
		{"text": "Salz dazugeben", "folge": "Gib 30 Lohn. Finde 2 Tränke.", "braucht": ["lohn", 30], "tun": [["lohn", -30], ["trank", 2]], "dann": "Er kostet, schließt die Augen und füllt dir zwei Fläschchen ab."},
		{"text": "Den Kessel zudecken", "folge": "Heile 12 Leben.", "tun": [["heile", 12]], "dann": "Es grollt noch ein wenig und schläft dann ein."}]},
	"letzte_laterne": {"zone": "himmel", "name": "Die letzte Laterne", "text": "Eine Grubenlampe steht auf einer Wolke, an der Stelle, wo es nicht weitergeht. Sie brennt. Eingraviert ist die Nummer 311. Deine Lampe hat dieselbe Nummer.", "wahl": [
		{"text": "Die Lampen tauschen", "folge": "Schärfe eine Karte deiner Wahl. Heile 10 Leben.", "tun": [["heile", 10], ["wahl", "schaerfen"], ["merke", "lampe_getauscht"]], "dann": "Sie passt genau in deine Hand, sogar an der Stelle mit der Beule."},
		{"text": "Ihr Öl nachfüllen", "folge": "Verliere 9 Leben. Höchstes Leben +10.", "tun": [["max", 10], ["leben", -19]], "dann": "Sie wird heller. Weit oben, oder unten, wird noch eine heller."},
		{"text": "Sie stehen lassen", "folge": "Finde 15 Erz.", "tun": [["erz", 15]], "dann": "Jemand wird sie brauchen. Du ahnst, dass du nicht fragen solltest, wer."}]},
}
## Einige Funde verschenken Marthes Karten. Andere Figuren finden dort etwas Eigenes
const ERSATZ := {"jost": {"verzug": "holzstoss", "schwerer_stempel": "stammholz", "schraemen": "aschehaufen", "drei_kurz": "haken_ruck", "kleine_flamme": "schmieden", "junge_triebe": "kienholz"}, "hedwig": {"verzug": "klapptisch", "schwerer_stempel": "achtkant", "schraemen": "pflock", "drei_kurz": "satte_sechs", "kleine_flamme": "eins_dazu", "junge_triebe": "stehende_messung"}}
## Was im Text nur auf Marthe passt
const ANDERS := {"jost": {"Dein Felsarm zischt.": "Es ist kaum heißer als du.", "Marthe Kolk, unterwegs": "Jost Aschenbrenner, unterwegs", "Kolk, M.": "Aschenbrenner, J.", "trägt den Schal andersherum": "raucht aus dem falschen Rohr", "Den Schal richten": "Das Rohr richten", "Bei einer von euch": "Bei einem von euch",
	"Er riecht nach Marthe, sieben Jahre alt": "Er riecht nach Rauch und Kernseife", "Den Schal mitwaschen": "Den Mantel mitwaschen", "ruft nach Marthe": "ruft nach Jost", "noch eine Frau mit rotem Schal, von hinten": "noch einen Mann, dem der Rücken raucht", "Frau Kolk": "Herr Aschenbrenner", "deinen Schal tragen": "deinen Bart tragen", "Die letzte Herr": "Der letzte Herr", "„Kolk?": "„Aschenbrenner?", "für die andere.": "für den anderen."}}
static func karte(id: String, held: String) -> String: return ERSATZ.get(held, {}).get(id, id)
static func folge(text: String, held: String) -> String:
	for id: String in ERSATZ.get(held, {}): text = text.replace("„%s“" % Blatt.D[id].name, "„%s“" % Blatt.D[karte(id, held)].name)
	for a: String in ANDERS.get(held, {}): text = text.replace(a, ANDERS[held][a])
	return text
