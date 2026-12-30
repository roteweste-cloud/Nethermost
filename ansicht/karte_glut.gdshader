shader_type canvas_item;
// Der Schein hinter einer legendaeren Karte atmet langsam, jede Karte in ihrem eigenen Takt. Farbe und Staerke kommen aus self_modulate.
varying float versatz;
void vertex() { versatz = MODEL_MATRIX[3].x * 0.004; }
void fragment() { COLOR.a *= 0.72 + 0.28 * sin(TIME * 1.5 + versatz); }
