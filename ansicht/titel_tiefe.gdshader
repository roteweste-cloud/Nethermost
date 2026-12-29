shader_type canvas_item;
// Das Auge ganz unten im Schacht. Gemalt ist es ohne Pupille, sie wandert hier traege, atmet und selten senkt sich ein Lid.
uniform vec2 blick = vec2(0.0);
uniform float weite = 1.0;
uniform float zu = 0.0;
const vec2 MASS = vec2(120.0, 90.0);

void fragment() {
	vec2 p = (UV - 0.5) * MASS; vec3 c = texture(TEXTURE, UV).rgb; vec2 q = p - blick * vec2(6.0, 2.5); float r = length(q / vec2(7.2 * weite, 9.2));
	c = mix(c, vec3(0.27, 0.20, 0.15), (1.0 - smoothstep(0.82, 1.12, r)) * 0.94);
	float x = p.x / 37.0, bogen = max(1.0 - x * x, 0.0), oben = -22.0 * bogen, unten = 20.0 * bogen; float lid = mix(oben, unten, zu * 0.93);      // das Lid kommt von oben
	float in_auge = smoothstep(0.0, 0.12, bogen) * smoothstep(oben - 2.0, oben + 1.0, p.y) * (1.0 - smoothstep(lid - 1.5, lid + 1.5, p.y)) * smoothstep(0.0, 0.08, zu);
	vec3 haut = mix(vec3(0.40, 0.23, 0.13), vec3(0.62, 0.34, 0.14), smoothstep(-10.0, 0.0, p.y - lid)); c = mix(c, haut, in_auge); COLOR = vec4(c, 1.0);
}
