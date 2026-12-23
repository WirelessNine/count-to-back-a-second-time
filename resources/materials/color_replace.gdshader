shader_type canvas_item;

instance uniform bool flash = false;
instance uniform bool invert = false;

uniform vec4 source_colors[4] : source_color;
uniform vec4 target_colors[4] : source_color;

void fragment() {
	if (flash && COLOR.a > 0.1) {
		COLOR.rgb = vec3(1.0);
	}
	else if (invert) {
		vec4 tex = texture(TEXTURE, UV);
		ivec3 tex_rgb = ivec3(round(tex.rgb * 255.0));
		vec3 final_rgb =  tex.rgb;
		

		for (int i = 0; i < 4; i++) {
			ivec3 src_rgb = ivec3(round(source_colors[i].rgb * 255.0));
			if (tex_rgb == src_rgb) {
				final_rgb = target_colors[i].rgb;
				break;
			}
		}

		COLOR = vec4(final_rgb, tex.a);
	}
}
