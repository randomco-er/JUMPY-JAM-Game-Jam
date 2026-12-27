shader_type canvas_item;

uniform vec4 outline_color : source_color = vec4(1.0);
uniform float outline_width = 1.0;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);

	if (tex_color.a > 0.0) {
		COLOR = tex_color;
	} else {
		float edge = 0.0;
		vec2 pixel = TEXTURE_PIXEL_SIZE * outline_width;

		for (float x = -1.0; x <= 1.0; x += 1.0) {
			for (float y = -1.0; y <= 1.0; y += 1.0) {
				edge = max(
					edge,
					texture(TEXTURE, UV + vec2(x, y) * pixel).a
				);
			}
		}

		COLOR = vec4(outline_color.rgb, outline_color.a * edge);
	}
}
