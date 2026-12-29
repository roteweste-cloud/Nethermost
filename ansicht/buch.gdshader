shader_type canvas_item;
// Das Schichtbuch atmet, und die Lampe oben links beleuchtet Tisch und Seiten. unruhe 0 bis 3 = Stimmung der Seite, flamme um 1.0 (buch.gd)
uniform float zeit = 0.0;
uniform float unruhe = 0.0;
uniform float flamme = 1.0;
float kasten(vec2 u, vec2 a, vec2 b, float w) { vec2 s = smoothstep(a - w, a + w, u) * (1.0 - smoothstep(b - w, b + w, u)); return s.x * s.y; }
void fragment() {
	vec2 u = UV; float seite = kasten(u, vec2(0.18, 0.09), vec2(0.825, 0.875), 0.025); float stark = 1.0 + unruhe * 0.7;
	u.x = 0.5 + (u.x - 0.5) * (1.0 - 0.0035 * stark * sin(zeit * 0.9) * seite);
	u.y += 0.0009 * stark * sin(u.x * 15.0 + zeit * 0.8) * seite;
	// Marken links pendeln an ihrer Schnur, die getrockneten Zweige ruehren sich
	u.x += sin(zeit * 1.1) * 0.0045 * kasten(UV, vec2(-0.1, 0.42), vec2(0.066, 0.66), 0.012) * smoothstep(0.40, 0.62, UV.y);
	u.x += sin(zeit * 0.8 + UV.y * 6.0) * 0.0035 * kasten(UV, vec2(0.89, 0.53), vec2(1.1, 0.94), 0.015) * (1.0 - smoothstep(0.55, 0.93, UV.y));
	u.x += sin(zeit * 0.9 + 1.0 + UV.y * 7.0) * 0.0035 * kasten(UV, vec2(0.02, 0.76), vec2(0.125, 0.97), 0.01) * (1.0 - smoothstep(0.78, 0.96, UV.y));
	vec4 c = texture(TEXTURE, u); float nah = 1.0 - smoothstep(0.0, 0.95, distance(UV * vec2(1.6, 1.0), vec2(0.06, 0.08)));
	c.rgb = pow(c.rgb, vec3(1.08 + 0.24 * unruhe));      // je unruhiger die Seite, desto dunkler der Tisch
	float l = flamme - 1.0; c.rgb *= 1.0 + l * (0.35 + 1.15 * nah); c.rgb += vec3(0.10, 0.045, 0.0) * l * nah;
	COLOR = c;
}
