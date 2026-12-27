shader_type canvas_item;
// Laesst ein gemaltes Bild leben: Atmen, Wehen, Neigen, Stauchen, Aufblitzen und glimmende Glut. Ursprung des Gitters ist der Fusspunkt.
uniform sampler2D glut : filter_linear_mipmap;
uniform float ab = 0.0;          // Zeitversatz, damit nicht alle gleich atmen
uniform float hoch = 300.0;
uniform float atem = 1.0;
uniform float lehnen = 0.0;
uniform float stauchen = 0.0;
uniform float gluehen = 1.0;
uniform vec4 blitzfarbe : source_color = vec4(1.0);
uniform float blitz = 0.0;
uniform vec4 licht : source_color = vec4(1.0);
uniform vec4 weh1 = vec4(0.0, 0.0, 1.0, 1.0);   // Mitte und Halbmesser der wehenden Stelle in UV
uniform vec4 weh2 = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 wehkraft = vec2(0.0);

float stelle(vec2 uv, vec4 w) { return smoothstep(1.0, 0.0, length((uv - w.xy) / w.zw)); }
void vertex() {
	float h = clamp(1.0 - UV.y, 0.0, 1.0); float t = TIME + ab; float a = sin(t * 1.9) * atem;
	VERTEX.y *= 1.0 + a * 0.009 - stauchen;
	VERTEX.x *= 1.0 + stauchen * 0.55 - a * 0.004;
	VERTEX.x += (lehnen + a * 0.006) * h * h * hoch;
	float g1 = stelle(UV, weh1) * wehkraft.x; float g2 = stelle(UV, weh2) * wehkraft.y;
	VERTEX += g1 * vec2(sin(t * 2.1 + UV.y * 9.0) * 0.6, sin(t * 2.7 - UV.x * 12.0) + 0.4 * sin(t * 4.3 - UV.x * 21.0));
	VERTEX += g2 * vec2(sin(t * 1.7 + UV.y * 8.0), cos(t * 2.2 - UV.x * 10.0) * 0.6);
}
void fragment() {
	vec4 c = texture(TEXTURE, UV); float g = texture(glut, UV).r;
	c.rgb *= licht.rgb;
	c.rgb += g * vec3(1.0, 0.52, 0.16) * (0.22 + 0.22 * sin(TIME * 2.4 + ab + UV.y * 7.0)) * gluehen;
	c.rgb = mix(c.rgb, blitzfarbe.rgb, blitz * blitzfarbe.a);
	COLOR = vec4(c.rgb, c.a * COLOR.a);
}
