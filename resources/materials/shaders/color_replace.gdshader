shader_type canvas_item;

instance uniform bool flash = false;

void fragment() {
	if (flash && COLOR.a > 0.1) {
		COLOR.rgb = vec3(1.0);
	}
}
