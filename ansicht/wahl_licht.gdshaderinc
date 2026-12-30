// Licht der Figurenwahl, gemeinsam fuer das Bild (wahl.gdshader) und seine beweglichen Teile (wahl_teil.gdshader). Reihenfolge ueberall: Marthe, Jost, Hedwig, Pirmin.
uniform sampler2D schein : filter_linear_mipmap;          // die Maske der ganzen Figuren, weit verlaufen
uniform vec4 an = vec4(0.0);                              // wie sehr jede Figur im Licht steht
uniform vec4 frei = vec4(1.0);                            // 0 = noch gesperrt, nur ein Schattenriss
uniform vec3 farbe[4];
uniform float ruhe = 0.0;                                 // 1 = jemand ist angewaehlt, der Rest tritt zurueck
uniform float blitz = 0.0;

vec4 teile(vec3 c) { float p = min(c.r, c.g); return vec4(c.r - p, c.g - p, c.b, p); }
// k = gemalte Farbe, u = Ort im ganzen Bild, m = zu wem es gehoert, lag = hier lag ein Teil, kein Rand
vec3 beleuchte(vec3 k, vec2 u, vec4 m, float lag, float zeit) {
	float grau = dot(k, vec3(0.3, 0.59, 0.11)); vec4 h = teile(texture(schein, u).rgb); vec4 weit = teile(textureLod(schein, u, 4.0).rgb);
	float flackern = 0.86 + 0.08 * sin(zeit * 7.3) + 0.06 * sin(zeit * 11.9 + 1.7);
	vec3 o = mix(vec3(grau) * vec3(0.5, 0.75, 1.0), k, 0.6) * mix(0.66, 0.2, ruhe);
	o += k * 0.75 * flackern * (1.0 - 0.45 * ruhe) * exp(-dot((u - vec2(0.471, 0.545)) * vec2(7.5, 5.2), (u - vec2(0.471, 0.545)) * vec2(7.5, 5.2)));   // die Laterne in der Mitte
	o += k * vec3(1.0, 0.72, 0.5) * 0.5 * flackern * exp(-dot((u - vec2(0.48, 1.0)) * vec2(5.0, 5.5), (u - vec2(0.48, 1.0)) * vec2(5.0, 5.5)));      // die Glut aus der Tiefe
	o += k * dot(weit, an) * 1.3 * flackern;
	for (int i = 0; i < 4; i++) {
		vec3 hell = k * mix(mix(0.92, 0.3, ruhe), 1.14, an[i]);
		vec3 riss = mix(vec3(0.014, 0.022, 0.032) + k * 0.05, vec3(grau) * vec3(0.62, 0.7, 0.82) * 0.62, an[i]);
		o = mix(o, mix(riss, hell, frei[i]), m[i]);
		float kante = h[i] * h[i] * (1.0 - m[i]) * 2.2 * (1.0 - lag); float innen = m[i] * (1.0 - h[i]) * 1.1;
		o += farbe[i] * kante * (an[i] * 0.6 + (1.0 - frei[i]) * (0.32 + 0.1 * sin(zeit * 1.6 + float(i) * 1.9))) * flackern;
		o += farbe[i] * innen * (an[i] * 0.22 + (1.0 - frei[i]) * 0.3);
		o += farbe[i] * (m[i] + h[i] * (1.0 - lag)) * blitz * an[i] * 0.8;
	}
	return o;
}
