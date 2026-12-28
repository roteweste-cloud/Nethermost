shader_type canvas_item;
render_mode blend_add;
// Ein schmales Band Licht, das alle paar Sekunden schraeg ueber die Karte laeuft. Farbe und Staerke kommen aus self_modulate.
varying float versatz;
void vertex() { versatz = MODEL_MATRIX[3].x * 0.0011; }
void fragment() {
	float x = UV.x * 0.7 + UV.y * 0.55; float lauf = fract(TIME * 0.21 + versatz) * 4.2 - 0.4;
	float band = smoothstep(0.17, 0.0, abs(x - lauf)) + 0.5 * smoothstep(0.05, 0.0, abs(x - lauf + 0.24));
	vec2 e = min(UV, 1.0 - UV) * vec2(148.0, 210.0); float ecke = smoothstep(4.0, 9.0, min(e.x + e.y, min(e.x, e.y) * 8.0));
	COLOR = vec4(COLOR.rgb, COLOR.a * band * ecke);
}
