shader_type canvas_item;
// Rauch aus Josts Ofen: Das gemalte Bild fliesst von den Rohren weg. Zwei versetzte Durchlaeufe blenden ineinander, so sieht man keinen Sprung.
uniform vec2 mass = vec2(226.0, 171.0);
uniform float zeit = 0.0;
const vec2 ROHR = vec2(190.0, 150.0);

// Stelle im gemalten Bild, die beim Stand f des Durchlaufs auf p liegt
vec2 zug(vec2 p, float f, float zeit_) {
	float s = clamp(length(p - ROHR) / 150.0, 0.0, 1.0); vec2 weg = vec2(-0.8, -0.62) * (f - 0.5) * 44.0 * smoothstep(0.0, 0.6, s);
	weg += vec2(sin(p.y * 0.055 + zeit_ * 1.1), cos(p.x * 0.05 + zeit_ * 0.9)) * 4.5 * s; return p - weg;
}
void fragment() {
	vec2 p = UV * mass; float a = fract(zeit * 0.2), b = fract(zeit * 0.2 + 0.5); vec2 u = zug(p, a, zeit) / mass, v = zug(p, b, zeit) / mass; vec4 x = texture(TEXTURE, u) * step(max(abs(u.x - 0.5), abs(u.y - 0.5)), 0.5), y = texture(TEXTURE, v) * step(max(abs(v.x - 0.5), abs(v.y - 0.5)), 0.5); float m = abs(a * 2.0 - 1.0);
	float al = mix(x.a, y.a, m); vec3 c = mix(x.rgb * x.a, y.rgb * y.a, m) / max(al, 0.001); COLOR = vec4(c, al * (0.92 + 0.08 * sin(length(p - ROHR) * 0.05 - zeit * 1.6)));
}
