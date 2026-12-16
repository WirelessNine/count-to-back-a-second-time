shader_type canvas_item;

instance uniform float shine_progress : hint_range(0.0, 1.0, 0.01) = 0.0;

uniform vec4 shine_color : source_color = vec4(1.0);
uniform float shine_size : hint_range(0.01, 1.0, 0.01) = 0.1;
uniform float shine_angle : hint_range(0.0, 89.9, 0.1) = 45.0;

float scale(float value, float inMin, float inMax, float outMin, float outMax) {
	return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin;
}

void fragment() {
	COLOR = texture(TEXTURE, UV);
	
	float angle_radians = radians(shine_angle);
	float slope = tan(angle_radians);
	float width = shine_size + shine_size * abs(slope);
	
	float min_value = min(slope, -1.0) - width;
	float max_value = max(slope, 0.0);
	
	float pos = mix(min_value, max_value, shine_progress);
	float line = slope * UV.x - UV.y;
	
	float shine = step(pos, line) - step(pos + width, line);
	
	COLOR.rgb = mix(COLOR.rgb, shine_color.rgb, shine * shine_color.a);
}
