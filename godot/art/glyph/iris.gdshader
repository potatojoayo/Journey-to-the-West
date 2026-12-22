shader_type canvas_item;
render_mode unshaded;

uniform vec2 focus_px;
uniform float closed : hint_range(0.0, 1.0);

void fragment() {
	vec2 size = 1.0 / SCREEN_PIXEL_SIZE;
	float far_corner = length(max(focus_px, size - focus_px));
	float feather = min(size.x, size.y) * 0.07;
	float radius = mix(far_corner + feather, -feather, closed);
	float dist = length(SCREEN_UV * size - focus_px);
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(radius - feather, radius + feather, dist));
}
