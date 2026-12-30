shader_type canvas_item;
// Was gerade dahinter liegt, unscharf und dunkel: fuer Menue, Saatfeld und die Kartenauswahl im Kampf. Die gemalte Farbe toent, ihre Deckkraft blendet ein.
uniform sampler2D dahinter : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float hell = 0.34;
void fragment() {
	vec2 e = SCREEN_PIXEL_SIZE * 5.0; vec3 s = textureLod(dahinter, SCREEN_UV, 3.2).rgb * 0.28;
	for (int i = 0; i < 8; i++) { float w = float(i) * 0.7854; s += textureLod(dahinter, SCREEN_UV + vec2(cos(w), sin(w)) * e * (i % 2 == 0 ? 1.0 : 2.0), 3.2).rgb * 0.09; }
	float grau = dot(s, vec3(0.3, 0.59, 0.11)); s = mix(vec3(grau), s, 0.8) * hell; vec2 m = (SCREEN_UV - 0.5) * vec2(1.1, 1.2);
	COLOR = vec4(s * (1.0 - 0.6 * dot(m, m)) + COLOR.rgb, COLOR.a);
}
