shader_type canvas_item;
// Die Helden im Kampf (ansicht/regung.gd). Marthe, Hedwig und Pirmin sind ein Bild mit Gliedern, Jost besteht aus Teilen. Reihenfolge: erst das Teil an seinen Platz (ax, ay, o), dann bewegt sich der ganze Leib mit (feld), dann wehen Tuch, Bart und Rauch.
// Masse in Bildpunkten des 1000 hohen Bilds, Ursprung ist der Fusspunkt, oben ist negativ
uniform sampler2D maske : filter_linear_mipmap;      // R = Tuch, G = Bart und Haar, B = Glut
uniform sampler2D glied : filter_linear;             // Gewicht der Glieder 1 bis 3, das vierte steht in maske.b
uniform sampler2D glut : filter_linear_mipmap;
uniform float teile = 0.0;            // 1 = Jost, die Glut steht in maske.b
uniform vec4 lage = vec4(0.0, 0.0, 810.0, 1000.0);   // Ausschnitt im ganzen Bild
uniform vec4 winkel = vec4(0.0);
uniform vec2 gelenk1; uniform vec2 gelenk2; uniform vec2 gelenk3; uniform vec2 gelenk4;
uniform float lehnen = 0.0;           // von aussen: Treffer und Tod
uniform float stauchen = 0.0;
uniform float gluehen = 1.0;
uniform vec4 blitzfarbe : source_color = vec4(1.0);
uniform float blitz = 0.0;
uniform float dunkel = 0.0;
uniform float feuer = 1.0;            // Felsarm: so viel der Glut brennt noch, sie erlischt von der Faust zur Schulter
uniform float lampe = 0.0;
uniform float bunt = 0.0;
uniform vec4 licht : source_color = vec4(1.0);
uniform float zeit = 0.0;
uniform vec2 ax = vec2(1.0, 0.0);
uniform vec2 ay = vec2(0.0, 1.0);
uniform vec2 o = vec2(0.0);
uniform vec3 haengt = vec3(0.0);      // z = 1: folgt starr dem Leib an dieser Stelle (Arm und Axt an der Schulter, Rauch an den Rohren)
uniform float fest = 0.0;             // 1 = der Leib zieht es nicht mit (Schild)
uniform float atem = 0.0;             // -1 bis 1
uniform float schultern = 0.0;        // -1 bis 1, laeuft dem Atem nach
uniform float gewicht = 0.0;          // Verlagerung in Bildpunkten
uniform float leib_lehnen = 0.0;
uniform float leib_stauchen = 0.0;    // in die Knie, in Bildpunkten
uniform float wind = 1.0;
uniform float ziehen = 0.0;          // Rauch: so weit weht der Schwung die Fahne zur Seite, in Bildpunkten
uniform float schwung = 0.0;          // Tuch und Bart eilen nach, in Bildpunkten
uniform float glutkraft = 1.0;
uniform float deck = 1.0;
uniform int art = 0;                  // 0 = Teil, 1 = Rauch, 2 = Feuerschweif
uniform vec2 richtung = vec2(0.5, -0.85);
// Koerpermasse der Figur, Hoehen ueber dem Fusspunkt. Vorgabe = Jost, je Held anders setzen
uniform vec2 h_leib = vec2(95.0, 520.0);     // hier faengt der Leib an mitzugehen, hier geht er ganz mit. Darunter steht alles fest
uniform vec2 h_knie = vec2(80.0, 300.0);
uniform vec2 h_brust = vec2(250.0, 420.0);
uniform vec2 h_schulter = vec2(380.0, 520.0);
uniform vec2 h_hals = vec2(480.0, 640.0);    // darueber weitet der Atem nicht mehr
uniform vec2 rumpf = vec2(10.0, 150.0);      // Mitte und halbe Breite
uniform vec2 rauch_hoch = vec2(640.0, 985.0);  // Rauch: Muendung und oberes Ende
uniform float auf = 1.0;              // Schweif: so weit ist er gezogen
uniform float zu = 0.0;               // und so weit von hinten verglueht

vec2 feld(vec2 p) {
	float h = -p.y; float w = smoothstep(h_leib.x, h_leib.y, h); float knie = smoothstep(h_knie.x, h_knie.y, h);      // Stiefel stehen fest
	float brust = smoothstep(h_brust.x, h_brust.y, h); float seite = clamp((p.x - rumpf.x) / rumpf.y, -1.0, 1.0);
	vec2 d = vec2(w * gewicht + leib_lehnen * w * max(h - h_leib.x - 25.0, 0.0), knie * leib_stauchen);
	d.y += -abs(leib_lehnen) * w * 12.0 + w * abs(gewicht) * 0.12;
	d.x += seite * 7.0 * atem * brust * (1.0 - smoothstep(h_hals.x, h_hals.y, h));
	d.y -= brust * (7.0 * atem + 6.0 * schultern * smoothstep(h_schulter.x, h_schulter.y, h) * (0.45 + 0.55 * smoothstep(0.3, 1.0, abs(seite))));
	return d;
}
vec2 drehe(vec2 p, vec2 g, float w) { float c = cos(w), n = sin(w); vec2 d = p - g; return vec2(c * d.x - n * d.y, n * d.x + c * d.y) - d; }
void vertex() {
	vec2 p = VERTEX; vec4 m = textureLod(maske, UV, teile);
	vec2 q = ax * p.x + ay * p.y + o;
	if (teile < 0.5) { vec3 w = textureLod(glied, UV, 0.0).rgb; q += w.x * drehe(p, gelenk1, winkel.x) + w.y * drehe(p, gelenk2, winkel.y) + w.z * drehe(p, gelenk3, winkel.z) + m.b * drehe(p, gelenk4, winkel.w); }
	vec2 d = haengt.z > 0.5 ? feld(haengt.xy) : feld(q); q += d * (1.0 - fest);
	float s = zeit * 0.4908739;      // 2 pi / 12.8: alles laeuft in 12,8 Sekunden rund
	q += m.r * wind * vec2(7.0 * sin(s * 5.0 + p.x * 0.012) + 3.0 * sin(s * 11.0 + p.x * 0.03), 11.0 * sin(s * 6.0 + p.x * 0.022) + 5.0 * sin(s * 13.0 + p.x * 0.041)) - m.r * vec2(schwung, abs(schwung) * 0.25);
	q.x += m.g * (3.2 * sin(s * 4.0 - 0.9 + p.y * 0.01) + 1.4 * sin(s * 9.0 + p.x * 0.03) - schwung * 0.30); q.y += m.g * 1.6 * sin(s * 6.0 + p.x * 0.02);
	if (art == 1) { float k = clamp((-p.y - rauch_hoch.x) / (rauch_hoch.y - rauch_hoch.x), 0.0, 1.0); k = k * (0.55 + 0.45 * k); q += vec2(ziehen * k, abs(ziehen) * 0.42 * k); }
	float h = clamp(-q.y / 1000.0, 0.0, 1.0); q.y *= 1.0 - stauchen; q.x *= 1.0 + stauchen * 0.55; q.x += lehnen * h * h * 1000.0;
	VERTEX = q;
}
float innen(vec2 u) { return step(max(abs(u.x - 0.5), abs(u.y - 0.5)), 0.5); }
vec2 zug(vec2 p, float f, float s) { float t = zeit * 0.4908739; return p - richtung * (f - 0.5) * 120.0 * s - vec2(sin(p.y * 0.021 + t * 3.0), cos(p.x * 0.018 + t * 4.0)) * 13.0 * s; }
void fragment() {
	vec4 c; float t = zeit * 0.4908739; float glimmt = 0.0; float brennt = 1.0;
	if (art == 1) {
		// Zwei Lagen Rauch ziehen versetzt davon und blenden ineinander. An den Rohren haengt er fest
		vec2 p = lage.xy + UV * lage.zw; float s = (1.0 - smoothstep(985.0 - rauch_hoch.y + 120.0, 985.0 - rauch_hoch.x, p.y)); float a = fract(t * 0.31830989); float b = fract(a + 0.5);
		vec2 ua = (zug(p, a, s) - lage.xy) / lage.zw; vec2 ub = (zug(p, b, s) - lage.xy) / lage.zw;
		vec4 x = texture(TEXTURE, ua) * innen(ua), y = texture(TEXTURE, ub) * innen(ub); float m = abs(a * 2.0 - 1.0); float al = mix(x.a, y.a, m); c = vec4(mix(x.rgb * x.a, y.rgb * y.a, m) / max(al, 0.001), al);
	} else if (teile > 0.5) {
		// Flammen zuengeln: verschoben wird nur, wo vorher und nachher Glut ist, Gitter und Stahl bleiben stehen
		float g0 = texture(maske, UV).b; vec2 p = lage.xy + UV * lage.zw; vec2 v = vec2(sin(p.y * 0.09 + t * 21.0) + 0.6 * sin(p.y * 0.05 + t * 34.0 + p.x * 0.05), 1.3 * sin(p.x * 0.07 + t * 17.0) + 1.2 * sin(p.y * 0.06 + t * 29.0)) * (art == 2 ? 4.0 : 4.2) / lage.zw;
		float g1 = texture(maske, UV + v).b; float k = art == 2 ? 1.0 : smoothstep(0.25, 0.6, min(g0, g1)); c = mix(texture(TEXTURE, UV), texture(TEXTURE, UV + v), k);
		float flackern = 0.34 + 0.13 * sin(t * 9.0) + 0.11 * sin(t * 23.0 + p.x * 0.01) + 0.09 * sin(t * 41.0 + p.y * 0.012);
		c.rgb += mix(g0, g1, k) * vec3(1.0, 0.50, 0.15) * flackern * glutkraft * gluehen; glimmt = mix(g0, g1, k);
		if (art == 2) { float w = clamp((p.x - 100.0) / 760.0, 0.0, 1.0); w = mix(w, clamp(p.y * 0.0026, 0.0, 1.0), 0.35); c.a *= smoothstep(auf + 0.02, auf - 0.10, w) * smoothstep(zu - 0.22, zu + 0.12, w + 0.12 * sin(p.x * 0.05 + p.y * 0.04)); }
	}
	c.rgb *= licht.rgb;
	if (teile < 0.5) {
		c = texture(TEXTURE, UV); float g = texture(glut, UV).r; vec3 bild = c.rgb; glimmt = g; c.rgb *= licht.rgb;
		brennt = mix(1.0, max(smoothstep(-0.04, 0.04, feuer * 0.34 + 0.15 - UV.y + 0.02 * sin(UV.x * 23.0 + zeit * 0.7)), smoothstep(0.9, 1.0, feuer)), lampe); c.rgb *= 1.0 - 0.72 * g * (1.0 - brennt);
		c.rgb += g * brennt * mix(vec3(1.0, 0.52, 0.16), bild * 1.1, bunt) * (0.22 + 0.14 * sin(t * 5.0 + UV.y * 7.0) + 0.10 * sin(t * 13.0 + UV.x * 9.0) + 0.16 * dunkel + 0.20 * feuer * (1.0 - bunt) * step(0.5, 1.0 - lampe)) * gluehen * glutkraft;
	}
	if (dunkel > 0.001) { vec3 nacht = mix(vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))), c.rgb, 0.72) * vec3(0.27, 0.32, 0.42); if (teile < 0.5) nacht += c.a * (1.0 - min(min(texture(TEXTURE, UV + vec2(0.012, 0.0)).a, texture(TEXTURE, UV - vec2(0.012, 0.0)).a), texture(TEXTURE, UV - vec2(0.0, 0.010)).a)) * vec3(0.20, 0.29, 0.36); c.rgb = mix(c.rgb, nacht, dunkel * (1.0 - clamp(glimmt * 1.2, 0.0, 1.0) * brennt)); }
	c.rgb = mix(c.rgb, blitzfarbe.rgb, blitz * blitzfarbe.a);
	COLOR = vec4(c.rgb, c.a * deck * COLOR.a);
}
