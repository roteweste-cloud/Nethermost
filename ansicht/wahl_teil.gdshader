shader_type canvas_item;
// Ein bewegliches Teil der Figurenwahl im selben Licht wie das Bild. art: 0 = fest, 1 = Stoff im Wind (wie titel_wehen), 2 = Rauch, der von den Rohren wegzieht
#include "res://ansicht/wahl_licht.gdshaderinc"
uniform int art = 0;
uniform vec2 ort = vec2(0.0);                // linke obere Ecke im ganzen Bild, in Bildpunkten
uniform vec2 mass = vec2(100.0);
uniform vec4 wer = vec4(0.0);                // zu wem es gehoert
uniform vec2 anker = vec2(0.0);
uniform vec2 richtung = vec2(0.0, 1.0);      // vom Anker zum freien Ende
uniform float laenge = 100.0;
uniform float hub = 5.0;
uniform float welle = 0.05;
uniform float tempo = 3.0;
uniform float zeit = 0.0;                    // steht still, wenn sich nichts bewegen soll
uniform float wind = 1.0;

float innen(vec2 u) { return step(max(abs(u.x - 0.5), abs(u.y - 0.5)), 0.5); }
vec2 zug(vec2 p, float f) { float s = clamp(length(p - anker) / 300.0, 0.0, 1.0); return p - richtung * (f - 0.5) * 80.0 * smoothstep(0.0, 0.5, s) - vec2(sin(p.y * 0.03 + zeit), cos(p.x * 0.028 + zeit * 0.8)) * 7.0 * s; }
void fragment() {
	vec2 p = UV * mass; vec4 c;
	if (art == 1) {
		vec2 r = normalize(richtung), q = vec2(-r.y, r.x); float s = clamp(dot(p - anker, r) / laenge, 0.0, 1.2); float quer = dot(p - anker, q); float w = s * laenge * welle - zeit * tempo; float aus = s * s * 0.45 + s * 0.55;
		vec2 weg = q * hub * wind * aus * (sin(w * 1.5 + quer * 0.012) + 0.35 * sin(w * 2.7 + quer * 0.025 + 1.3)) + r * hub * 0.4 * wind * aus * sin(w + quer * 0.03); vec2 u = UV - weg / mass; c = texture(TEXTURE, u); c.a *= innen(u);
	} else if (art == 2) {
		float a = fract(zeit * 0.13), b = fract(zeit * 0.13 + 0.5); vec2 u = zug(p, a) / mass, v = zug(p, b) / mass; vec4 x = texture(TEXTURE, u) * innen(u), y = texture(TEXTURE, v) * innen(v); float m = abs(a * 2.0 - 1.0); float al = mix(x.a, y.a, m); c = vec4(mix(x.rgb * x.a, y.rgb * y.a, m) / max(al, 0.001), al);
	} else { c = texture(TEXTURE, UV); }
	COLOR = vec4(beleuchte(c.rgb, (ort + p) / vec2(2560.0, 1600.0), wer, 1.0, TIME), c.a);
}
