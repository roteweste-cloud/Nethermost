shader_type canvas_item;
// Das Auge im o des Logos (ansicht/auge.gd). TEXTURE = Ring mit Lidern, die Oeffnung ist nur grundiert. Alle Masse als Anteil am Bild.
uniform sampler2D iris : filter_linear;
uniform sampler2D lid : filter_linear;                    // rot = Oeffnung, gruen = Lage zwischen Ober- und Unterlid, blau = doppelte Hoehe der Oeffnung
uniform vec2 mitte = vec2(0.5, 0.536);
uniform float halb = 0.2065;                              // halbe Breite des Irisbilds
uniform vec2 blick = vec2(0.0);                           // -1 bis 1
uniform float zu = 0.0;                                   // 1 = geschlossen
uniform float pupille = 1.0;                              // Breite, 1 = wie gemalt
uniform float glut = 0.0;

void fragment() {
	vec3 l = texture(lid, UV).rgb; float hoch = l.b * 0.5; vec4 ring = texture(TEXTURE, UV); vec3 o = ring.rgb;
	if (l.r > 0.003) {
		vec2 weg = blick * vec2(0.1, 0.048); vec2 schmal = vec2(1.0 - 0.2 * abs(blick.x), 1.0 - 0.1 * abs(blick.y));      // zur Seite gedreht wirkt die Iris schmaler
		vec2 p = (UV - mitte - weg) / schmal; vec4 i = texture(iris, p / halb * 0.5 + 0.5); if (max(abs(p.x), abs(p.y)) > halb) i.a = 0.0;
		vec3 a = mix(o, i.rgb * (1.0 + glut * 0.35), i.a);
		float y = (p.y + 0.0137) / 0.146; float b = 0.043 * pupille * max(1.0 - y * y, 0.0);                               // senkrechter Schlitz
		a = mix(a, vec3(0.13, 0.07, 0.11), smoothstep(-0.004, 0.004, b - abs(p.x)) * step(abs(y), 1.0));
		a = mix(a, vec3(1.0, 0.95, 0.8), 1.0 - smoothstep(0.0155, 0.021, length(UV - mitte - weg * 0.45 - vec2(-0.075, -0.059))));      // Glanzpunkt, wandert nur halb mit
		a *= mix(0.62, 1.0, smoothstep(0.0, 0.24, l.g - zu * 0.78));                                                        // Schatten unter dem Oberlid
		// Lider: der gemalte Fels ueber und unter der Oeffnung rutscht mit
		float obere = zu * 0.8, untere = 1.0 - zu * 0.2; vec3 lo = texture(TEXTURE, UV - vec2(0.0, obere * hoch + 0.006)).rgb, lu = texture(TEXTURE, UV + vec2(0.0, (1.0 - untere) * hoch + 0.006)).rgb;
		float w = 0.012 / max(hoch, 0.02); if (zu > 0.004) { a = mix(lo, a, smoothstep(obere - w, obere + w, l.g)); a = mix(a, lu, smoothstep(untere - w, untere + w, l.g)); }
		o = mix(o, a, l.r);
	}
	o += vec3(1.0, 0.5, 0.12) * glut * 0.35 * (1.0 - l.r) * exp(-dot(UV - mitte, UV - mitte) * 22.0);                     // Licht auf den Felsringen
	COLOR = vec4(o, ring.a);
}
