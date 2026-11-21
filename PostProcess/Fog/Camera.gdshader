shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled

uniform vec4 fog_color : source_color = vec4(0.0,0.0,0.0,1.0);

void vertex() {
POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

void fragment() {
ALBEDO = fog_color.rgb;
ALPHA = 1.0;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
