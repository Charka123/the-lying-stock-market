shader_type canvas_item;

uniform bool highlight_enabled = false;
uniform vec4 highlight_rect = vec4(0.0);

void fragment() {
	bool inside = highlight_enabled && UV.x >= highlight_rect.x && UV.y >= highlight_rect.y
		&& UV.x <= highlight_rect.z && UV.y <= highlight_rect.w;
	COLOR = vec4(0.0, 0.0, 0.0, inside ? 0.0 : 0.58);
}
