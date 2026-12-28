shader_type spatial;
render_mode unshaded, shadows_disabled;

// Lines on the borders between blocks. Blocks are centred on whole numbers,
// so the borders are at .5 in world space.
uniform vec4 line_color : source_color = vec4(0.05, 0.06, 0.08, 0.8);
uniform float line_width : hint_range(0.0, 0.5) = 0.04;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 dist = abs(fract(world_pos.xz) - 0.5);
	vec2 aa = max(fwidth(world_pos.xz), vec2(0.0001));
	vec2 line = 1.0 - smoothstep(vec2(line_width * 0.5) - aa * 0.5, vec2(line_width * 0.5) + aa * 0.5, dist);
	ALBEDO = line_color.rgb;
	ALPHA = line_color.a * max(line.x, line.y);
}
