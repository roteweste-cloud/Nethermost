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
uniform float risse = 0.0;       // 0 bis 1: gluehende Risse ueber dem ganzen Koerper
uniform float wut = 0.0;         // roter Rand in der zweiten Haelfte eines Waechterkampfs
uniform float brennend = 0.0;    // violett-goldene Flammenkante der Brennenden Brocken

vec2 streu(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
// Abstand zur naechsten Zellgrenze: daraus werden die Risse
float zellen(vec2 p) {
	vec2 n = floor(p); vec2 f = fract(p); float a = 8.0; float b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); float d = length(g + streu(n + g) * 0.86 - f); if (d < a) { b = a; a = d; } else if (d < b) b = d; }
	return b - a;
}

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
	if (risse > 0.001) {
		vec2 p = UV * vec2(4.6, 6.2) + ab; float wo = smoothstep(1.0 - risse, 1.35 - risse, 0.25 + 0.75 * streu(floor(p * 0.55)).x); float d = zellen(p);
		float puls = 0.75 + 0.25 * sin(TIME * 3.1 + UV.y * 9.0 + ab); c.rgb *= 1.0 - 0.55 * smoothstep(0.16, 0.03, d) * wo; c.rgb += vec3(1.0, 0.30, 0.07) * smoothstep(0.13, 0.0, d) * wo * puls + vec3(1.0, 0.75, 0.35) * smoothstep(0.045, 0.0, d) * wo * puls;
	}
	if (wut + brennend > 0.001) {
		float zug = 0.5 + 0.5 * sin(UV.y * 21.0 + TIME * 7.0 + sin(UV.x * 17.0 - TIME * 4.0) * 1.7); vec2 s = vec2(0.020 + 0.018 * zug * brennend, 0.014 + 0.030 * zug * brennend);
		float innen = min(min(texture(TEXTURE, UV + vec2(s.x, 0.0)).a, texture(TEXTURE, UV - vec2(s.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, s.y * 0.4)).a, texture(TEXTURE, UV - vec2(0.0, s.y)).a)); float kante = c.a * (1.0 - innen);
		c.rgb += kante * (wut * vec3(1.0, 0.16, 0.06) * (0.75 + 0.35 * sin(TIME * 4.5)) + brennend * mix(vec3(0.72, 0.25, 1.0), vec3(1.0, 0.72, 0.22), zug) * 1.1);
		c.rgb += wut * vec3(0.10, 0.0, 0.0) * (0.5 + 0.5 * sin(TIME * 4.5));
	}
	c.rgb = mix(c.rgb, blitzfarbe.rgb, blitz * blitzfarbe.a);
	COLOR = vec4(c.rgb, c.a * COLOR.a);
}
