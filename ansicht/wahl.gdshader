shader_type canvas_item;
// Pausenbild der Figurenwahl: alles liegt im Schatten, wer angewaehlt ist, tritt ins Licht. Reihenfolge ueberall: Marthe, Jost, Hedwig, Pirmin.
uniform sampler2D maske : filter_linear;                  // rot Marthe, gruen Jost, blau Hedwig, gelb Pirmin
uniform sampler2D schein : filter_linear_mipmap;          // dieselbe Maske, weit verlaufen
uniform vec4 an = vec4(0.0);                              // wie sehr jede Figur im Licht steht
uniform vec4 frei = vec4(1.0);                            // 0 = noch gesperrt, nur ein Schattenriss
uniform vec3 farbe[4];
uniform float ruhe = 0.0;                                 // 1 = jemand ist angewaehlt, der Rest tritt zurueck
uniform float blitz = 0.0;
uniform vec2 rand = vec2(0.0);                            // weicher Rand links und rechts, oben

vec4 teile(vec3 c) { float p = min(c.r, c.g); return vec4(c.r - p, c.g - p, c.b, p); }
void fragment() {
	vec3 k = texture(TEXTURE, UV).rgb; float grau = dot(k, vec3(0.3, 0.59, 0.11));
	vec4 m = teile(texture(maske, UV).rgb); vec4 h = teile(texture(schein, UV).rgb); vec4 weit = teile(textureLod(schein, UV, 4.0).rgb);
	float flackern = 0.86 + 0.08 * sin(TIME * 7.3) + 0.06 * sin(TIME * 11.9 + 1.7);
	vec3 o = mix(vec3(grau) * vec3(0.5, 0.75, 1.0), k, 0.6) * mix(0.66, 0.2, ruhe);
	o += k * 0.75 * flackern * (1.0 - 0.45 * ruhe) * exp(-dot((UV - vec2(0.471, 0.545)) * vec2(7.5, 5.2), (UV - vec2(0.471, 0.545)) * vec2(7.5, 5.2)));   // die Laterne in der Mitte
	o += k * vec3(1.0, 0.72, 0.5) * 0.5 * flackern * exp(-dot((UV - vec2(0.48, 1.0)) * vec2(5.0, 5.5), (UV - vec2(0.48, 1.0)) * vec2(5.0, 5.5)));      // die Glut aus der Tiefe
	o += k * dot(weit, an) * 1.3 * flackern;
	for (int i = 0; i < 4; i++) {
		vec3 hell = k * mix(mix(0.92, 0.3, ruhe), 1.14, an[i]);
		vec3 riss = mix(vec3(0.014, 0.022, 0.032) + k * 0.05, vec3(grau) * vec3(0.62, 0.7, 0.82) * 0.62, an[i]);
		o = mix(o, mix(riss, hell, frei[i]), m[i]);
		float kante = h[i] * h[i] * (1.0 - m[i]) * 2.2; float innen = m[i] * (1.0 - h[i]) * 1.1;
		o += farbe[i] * kante * (an[i] * 0.6 + (1.0 - frei[i]) * (0.32 + 0.1 * sin(TIME * 1.6 + float(i) * 1.9))) * flackern;
		o += farbe[i] * innen * (an[i] * 0.22 + (1.0 - frei[i]) * 0.3);
		o += farbe[i] * (m[i] + h[i]) * blitz * an[i] * 0.8;
	}
	float a = 1.0; if (rand.x > 0.0) { a *= smoothstep(0.0, rand.x, UV.x) * smoothstep(0.0, rand.x, 1.0 - UV.x); } if (rand.y > 0.0) { a *= smoothstep(0.0, rand.y, UV.y); }
	COLOR = vec4(o, a);
}
