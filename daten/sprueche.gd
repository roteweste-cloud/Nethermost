class_name Sprueche
## Was im Kampf gesagt wird. Trocken, hoechstens ein kurzer Satz. Das Grubenpferd sagt nichts.
## Anlass -> moegliche Saetze: auftritt, dann was die Eigenheit ausloest, tot. marthe = was sie auf den Auftritt antwortet, manchmal
const STAR := {
	"haustuer": {"auftritt": ["Wer ist da?"], "auf": ["Es war offen.", "Na gut."], "zufallen": ["Wir kaufen nichts."], "tot": ["Niemand zu Hause."], "marthe": ["Ich.", "Immer noch ich."]},
	"leerer_kittel": {"auftritt": ["Passt."], "anprobe": ["Passt.", "Auch schön."], "wieder": ["Ging nur ein Knopf auf."], "tot": ["Zu eng."], "marthe": ["Der war mal jemandem zu groß."]},
	"steiger": {"auftritt": ["Die da."], "gehorcht": ["Geht doch."], "trotz": ["Dann eben so."], "tot": ["Schichtende."], "marthe": ["Nein.", "Ich arbeite nicht mehr für Sie."]},
	"karussell": {"auftritt": ["Noch eine Runde."], "leer": ["Hier wäre noch Platz."], "tot": ["Letzte Runde."], "marthe": ["Ich bin schon gefahren."]},
	"buergermeister": {"auftritt": ["Das ist nicht vorgesehen."], "ungueltig": ["Ungültig."], "erlass": ["Dafür habe ich Leute."], "wut": ["Das kommt in die Akten."], "tot": ["Zur Kenntnis genommen."], "marthe": ["Ich auch nicht."]},
	"grubenpferd": {"marthe": ["Leise."]},
}
## Marthe, wenn der Arm etwas gefangen hat, und wenn der Berg zurueckschlaegt
const FANG := ["Behalte ich.", "Danke.", "Der Nächste."]
const VOLL := ["Mehr passt nicht hinein."]
const NEIN := ["Nein."]
static func satz(id: String, anlass: String) -> String: var l: Array = STAR.get(id, {}).get(anlass, []); return "" if l.is_empty() else l[randi() % l.size()]
