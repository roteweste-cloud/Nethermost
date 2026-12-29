shader_type canvas_item;
// Stoff im Wind (ansicht/helden_am_schacht.gd): Am Anker sitzt er fest, zum Ende hin laeuft eine Welle durch. Masse in Bildpunkten des Teils.
uniform vec2 mass = vec2(100.0);
uniform vec2 anker = vec2(0.0);
uniform vec2 richtung = vec2(0.0, 1.0);      // vom Anker zum freien Ende
uniform float laenge = 100.0;
uniform float hub = 5.0;
uniform float welle = 0.05;
uniform float tempo = 3.0;
uniform float zeit = 0.0;
uniform float wind = 1.0;

void fragment() {
	vec2 p = UV * mass, r = normalize(richtung), q = vec2(-r.y, r.x); float s = clamp(dot(p - anker, r) / laenge, 0.0, 1.2); float quer = dot(p - anker, q);
	float w = s * laenge * welle - zeit * tempo; float aus = s * s * 0.45 + s * 0.55;
	vec2 weg = q * hub * wind * aus * (sin(w * 1.5 + quer * 0.025) + 0.35 * sin(w * 2.7 + quer * 0.05 + 1.3)) + r * hub * 0.4 * wind * aus * sin(w + quer * 0.06);
	vec2 u = UV - weg / mass; COLOR = (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) ? vec4(0.0) : texture(TEXTURE, u);
}
