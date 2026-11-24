shader_type spatial;
render_mode specular_disabled;

uniform sampler2D sea_texture : source_color, filter_nearest, repeat_enable;
uniform float tile_size = 8.0;
uniform vec2 scroll = vec2(0.5, 0.2);

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	vec2 uv = (world_position.xz + scroll * TIME) / tile_size;
	ALBEDO = texture(sea_texture, uv).rgb;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
