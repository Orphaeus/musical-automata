shader_type canvas_item;

uniform vec4 inactive_color = vec4(0.035, 0.035, 0.035, 1.0);

const float precision = 0.05;

void fragment() {
	if (distance(COLOR, inactive_color) <= precision) {
		COLOR.a = 0.0;
	};
}
