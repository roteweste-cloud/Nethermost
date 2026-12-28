class_name Sprueche
## Was im Kampf gesagt wird. Trocken, hoechstens ein kurzer Satz. Das Grubenpferd sagt nichts.
## Anlass -> moegliche Saetze: auftritt, dann was die Eigenheit ausloest, tot. marthe, jost = was sie auf den Auftritt antworten, manchmal
const STAR := {
	"haustuer": {"auftritt": ["Wer ist da?"], "auf": ["Es war offen.", "Na gut."], "zufallen": ["Wir kaufen nichts."], "tot": ["Niemand zu Hause."], "marthe": ["Ich.", "Immer noch ich."], "jost": ["Ich heize nur."]},
	"leerer_kittel": {"auftritt": ["Passt."], "anprobe": ["Passt.", "Auch schön."], "wieder": ["Ging nur ein Knopf auf."], "tot": ["Zu eng."], "marthe": ["Der war mal jemandem zu groß."], "jost": ["Riecht nach Rauch."]},
	"steiger": {"auftritt": ["Die da."], "gehorcht": ["Geht doch."], "trotz": ["Dann eben so."], "tot": ["Schichtende."], "marthe": ["Nein.", "Ich arbeite nicht mehr für Sie."], "jost": ["Gleich.", "Erst muss der Ofen ziehen."]},
	"karussell": {"auftritt": ["Noch eine Runde."], "leer": ["Hier wäre noch Platz."], "tot": ["Letzte Runde."], "marthe": ["Ich bin schon gefahren."], "jost": ["Ich warte hier."]},
	"buergermeister": {"auftritt": ["Das ist nicht vorgesehen."], "ungueltig": ["Ungültig."], "erlass": ["Dafür habe ich Leute."], "wut": ["Das kommt in die Akten."], "tot": ["Zur Kenntnis genommen."], "marthe": ["Ich auch nicht."], "jost": ["Papier brennt gut."]},
	"grubenpferd": {"marthe": ["Leise."], "jost": ["Ruhig, Alter."]},
}
## Marthe, wenn der Arm etwas gefangen hat, und wenn der Berg zurueckschlaegt
const FANG := ["Behalte ich.", "Danke.", "Der Nächste."]
const VOLL := ["Mehr passt nicht hinein."]
const NEIN := ["Nein."]
## Jost, wenn eine Karte ins Feuer geht, beim letzten Mal, und wenn ihm im Rauch die Sicht ausgeht
const FEUER := ["Rein damit.", "Das wärmt.", "Hat gut gebrannt."]
const FEUER_VOLL := ["Jetzt ist der Ofen satt."]
const QUALM := ["Seht ihr mich? Eben."]
static func satz(id: String, anlass: String) -> String: var l: Array = STAR.get(id, {}).get(anlass, []); return "" if l.is_empty() else l[randi() % l.size()]
