shader_type canvas_item;
render_mode blend_mix;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;

instance uniform float blur_lod : hint_range(0.0, 5.0) = 3.5;
instance uniform vec4 tint_color: source_color = vec4(0.1, 0.1, 0.2, 0.5);

void fragment() {
	vec3 bg = textureLod(screen_texture, SCREEN_UV, blur_lod).rgb;
	vec3 tinted_bg = mix(bg, bg * tint_color.rgb, tint_color.a);
	vec4 src = COLOR;

	COLOR.rgb = mix(tinted_bg, src.rgb, src.a);
	COLOR.a = 1.0;
}
