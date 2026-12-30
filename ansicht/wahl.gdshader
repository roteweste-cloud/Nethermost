shader_type canvas_item;
// Pausenbild der Figurenwahl: alles liegt im Schatten, wer angewaehlt ist, tritt ins Licht. Dazu atmen die vier, Feuer und Glut leben, Hedwigs Mantel ruehrt sich.
// Was sich weiter bewegt (Voegel, Lot, Schal ...), liegt als Teil darueber: wahl_leben.gd
#include "res://ansicht/wahl_licht.gdshaderinc"
uniform sampler2D maske : filter_linear;                  // rot Marthe, gruen Jost, blau Hedwig, gelb (rot und gruen) Pirmin. Deckkraft: 0.2 = hier lag ein Teil
uniform vec2 rand = vec2(0.0);                            // weicher Rand links und rechts, oben
uniform float zeit = 0.0;
uniform float regung = 1.0;                               // 0 = nur das Licht bewegt sich
uniform vec4 schub = vec4(0.0);                           // klingt ab, nachdem jemand angewaehlt wurde

float fenster(vec2 u, vec2 c, vec2 r) { vec2 d = (u - c) / r; return exp(-dot(d, d)); }
void fragment() {
	vec4 nah = smoothstep(0.25, 0.7, teile(texture(schein, UV).rgb)) * regung; vec2 u = UV;
	// Atem, dieselben Werte in WahlLeben.hauch
	u.y += nah.x * 0.0029 * sin(zeit * 1.5) * fenster(UV, vec2(0.265, 0.545), vec2(0.075, 0.11));
	u.y += nah.y * (0.0027 * sin(zeit) * fenster(UV, vec2(0.77, 0.61), vec2(0.07, 0.10)) + 0.0017 * sin(zeit - 0.7) * fenster(UV, vec2(0.795, 0.50), vec2(0.035, 0.045)));
	u.y += nah.z * 0.0017 * sin(zeit * 1.25 + 2.0) * fenster(UV, vec2(0.69, 0.20), vec2(0.06, 0.12));
	u.y += nah.w * 0.0013 * sin(zeit * 1.9 + 1.0) * fenster(UV, vec2(0.262, 0.17), vec2(0.06, 0.11));
	u.x += nah.z * 0.0024 * (1.0 + schub.z) * sin(zeit * 1.7 + UV.y * 46.0) * smoothstep(0.34, 0.47, UV.y) * (fenster(UV, vec2(0.655, 0.43), vec2(0.014, 0.07)) + fenster(UV, vec2(0.765, 0.43), vec2(0.018, 0.08)));
	vec3 k = texture(TEXTURE, u).rgb;
	// Feuer in Bauch, Schild und Axt: nur was gluehend gemalt ist, zuengelt
	float feuer = min(fenster(UV, vec2(0.752, 0.705), vec2(0.075, 0.05)) + fenster(UV, vec2(0.917, 0.67), vec2(0.035, 0.085)) + fenster(UV, vec2(0.85, 0.90), vec2(0.035, 0.07)), 1.0);
	if (feuer > 0.02) {
		vec2 w = vec2(sin(UV.y * 190.0 + zeit * 9.0) + 0.6 * sin(UV.y * 97.0 + zeit * 13.0 + UV.x * 60.0), 0.8 * sin(UV.x * 150.0 + zeit * 7.0)) * 0.0012 * feuer * regung;
		vec3 f = texture(TEXTURE, u + w).rgb; float heiss = smoothstep(0.28, 0.5, f.r - f.b) * smoothstep(0.55, 0.8, f.r); k = mix(k, f, heiss); k *= 1.0 + heiss * feuer * (0.14 * sin(zeit * 8.3 + UV.x * 40.0) + 0.10 * sin(zeit * 13.1) + 0.35 * schub.y);
	}
	float glut = fenster(UV, vec2(0.182, 0.765), vec2(0.045, 0.09)) + fenster(UV, vec2(0.38, 0.66), vec2(0.04, 0.055));
	if (glut > 0.02) { float heiss = smoothstep(0.35, 0.55, k.r - k.b) * smoothstep(0.25, 0.4, k.g); k *= 1.0 + heiss * glut * (0.16 + 0.28 * sin(zeit * 1.8 - UV.y * 26.0) + 0.35 * schub.x); }
	vec4 q = texture(maske, u); vec3 o = beleuchte(k, UV, teile(q.rgb), clamp((1.0 - q.a) / 0.8, 0.0, 1.0), zeit);
	float a = 1.0; if (rand.x > 0.0) { a *= smoothstep(0.0, rand.x, UV.x) * smoothstep(0.0, rand.x, 1.0 - UV.x); } if (rand.y > 0.0) { a *= smoothstep(0.0, rand.y, UV.y); }
	COLOR = vec4(o, a);
}
