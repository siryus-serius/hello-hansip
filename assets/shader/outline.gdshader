shader_type canvas_item;
// Garis tepi 1 piksel tekstur di sekeliling sprite (penanda hansip di peta).
// Bekerja untuk sprite dengan region/hframes: tetangga diambil di jarak 1 texel.

uniform vec4 warna_garis : source_color = vec4(0.35, 0.95, 0.35, 1.0);
uniform float tebal : hint_range(0.0, 3.0, 1.0) = 1.0;

void fragment() {
	vec4 asli = texture(TEXTURE, UV);
	if (asli.a > 0.1 || tebal <= 0.0) {
		COLOR = asli;
	} else {
		vec2 t = TEXTURE_PIXEL_SIZE * tebal;
		float tetangga = texture(TEXTURE, UV + vec2(t.x, 0.0)).a
			+ texture(TEXTURE, UV - vec2(t.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, t.y)).a
			+ texture(TEXTURE, UV - vec2(0.0, t.y)).a;
		COLOR = tetangga > 0.1 ? warna_garis : vec4(0.0);
	}
}
