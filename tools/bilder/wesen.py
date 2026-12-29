"""Bildbeschreibungen fuer das Gesinde und die Zeichnungen im Schichtbuch: wesen.py <Zielordner> schreibt je Bogen eine Textdatei.
Entwurf = drei Fassungen nebeneinander, der Nutzer waehlt. Danach entstehen die Gemaelde einzeln."""
import sys
from pathlib import Path
STIL = ("Original hand-painted illustration for our own game about a bottomless mine. Opaque gouache, angular and bold: forms built from flat facets of colour like cut paper laid in layers, hard edges, big simple shapes, exaggerated striking proportions, visible wide brush strokes. "
        "No outlines and no ink lines, shapes meet edge to edge. Rich, clearly separated local colours with strong saturation in the lit areas; one amber light is the main light, shadows are deep teal, plum and indigo, never grey or black. Mysterious, awe-inspiring and a little uncanny, but not gory, no blood. "
        "No text, no letters, no numbers, no signature. Not a 3D render, not a photo, not anime, not comic inking.")
BOGEN = ("One wide 16:9 image divided into three equal upright panels side by side with thin dark gaps. Each panel shows a clearly different design of the SAME character, all three full scenes with background. The character is enormous compared with a tiny human miner with a lantern who stands at the bottom edge seen from behind. "
         "The pose is alive and in the middle of an action, never standing stiffly, cloth and hair in motion. The lowest third of every panel stays calm and dark.")
WESEN = {
    "muhme": ("Muhme Schlacke, an ancient giant old woman made of furnace slag and mine timber, hundreds of small round brass tags hanging in her long hair, glowing orange cracks in her slag skin, stern but caring face. Setting: an abandoned mine hall, petrol, rust orange and moss green.",
              ["she bends down from the ceiling timbers and counts brass tags on a string with huge fingers", "she sits hunched like a hill in the gallery, sorting lost things into endless wooden shelves with four arms made of timber", "she pushes her huge face and one hand through a broken mine wall, tags swinging, holding out her open palm"]),
    "abendroth": ("Herr Abendroth, a doorman as tall as a house, overly polite and slightly eerie, his long coat is made of house facades with warm light in dozens of little windows, a huge ring of keys, tall hat like a chimney roof. Setting: an underground town at night, slate blue, lilac and brick red, warm window light.",
                  ["he bows deeply over the roofs and opens his coat like a double door, light pouring out", "he strides over the street with swinging coat, keys flying on their ring, one finger to his lips", "he crouches folded up under the cavern roof and unlocks a tiny house door with a tiny key, his face half hidden behind his collar"]),
    "ebbe": ("Tante Ebbe, a ferrywoman who is half made of water, broad and warm, her hair and skirt are waves, bottles with small lights inside hang around her, she carries a small wooden rowing boat. Setting: a sea without a shore under a cavern sky, bottle green, turquoise, coral pink and brass.",
             ["she rises out of the sea in a great curling wave and holds the boat in one hand like a cup", "she rows through the air above the water with one giant oar, bottles of light trailing behind her in her wake", "she leans on her folded arms at the edge of the water like at a window sill, listening to a glowing bottle at her ear, tides pulling at her hair"]),
    "unruh": ("Frau Unruh, a very tired but wide awake seamstress who hangs upside down in a night sky, long thin limbs, huge dark-ringed eyes behind small round glasses, pins in her mouth, many needles in her sleeves, she mends the sky with golden thread. Setting: a dark lower sky with giant clock wheels, indigo, plum, brick orange, golden stars.",
              ["she sits upside down on the ceiling of the sky, legs crossed, pulling a star on a golden thread through a tear", "she swings on her own thread like a spider, scissors open, a huge patched piece of night cloth billowing around her", "she lies wrapped in the unfinished sky like in a blanket and sews with six spindly hands at once, looking up at the viewer"]),
}
ZEICHNUNG = ("Three separate small drawings side by side on one plain pure white sheet, wide empty white space between them, no frame, no paper texture, no shadows. They look like genuine quick sketches made by three different people in an old mine logbook around 1900, scribbled in a hurry, unsettling, wobbly, imperfect, with smudges, corrected lines and nervous hatching. "
             "Not a polished illustration, not digital, not cute. No letters, no words, no numbers, no signature.\n"
             "1. By a strict old mine foreman with a steel nib pen in dark blue ink: a board with nails on which many small oval metal tags hang, one single tag hangs apart and has been circled over and over until the nib scratched the paper, ink blots.\n"
             "2. By a seven year old girl in blue, red and yellow wax crayon: a tiny girl with a lantern and a loaf of bread standing in front of a huge black hole, in the hole there is a scribbled figure with a red scarf waving, pressed so hard the crayon crumbled.\n"
             "3. Scratched by somebody desperate with charcoal and a nail: a ladder with countless steps leading down, on it one figure climbs up and another figure climbs down towards it, wild dark scribbles around them, frantic strokes, partly rubbed out.")
def bogen():
    for w, (wer, l) in WESEN.items():
        yield f"entwurf_{w}", f"Create one image exactly as described.\n\n{STIL}\n\n{BOGEN}\n\nThe character: {wer}\n" + "\n".join(f"Panel {i + 1}: {t}." for i, t in enumerate(l))
    yield "stilprobe_zeichnungen", f"Create one wide 16:9 image exactly as described.\n\n{ZEICHNUNG}"
if __name__ == "__main__":
    z = Path(sys.argv[1]); z.mkdir(parents=True, exist_ok=True)
    for n, t in bogen(): (z / f"{n}.txt").write_text(t, encoding="utf-8")
