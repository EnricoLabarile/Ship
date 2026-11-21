shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled;

uniform vec4 fog_color : source_color = vec4(0.0,0.0,0.0,1.0);

void vertex() {
POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

global uniform vec3 boat_position;
uniform float clear_radius = 20.0;

vec3 water_point(vec2 uv,mat4 inv_projection, mat4 inv_view) 
{
vec2 ndc = uv * 2.0 - 1.0;
vec4 near = inv_projection * vec4(ndc, 0.0, 1.0);
vec4 far = inv_projection * vec4(ndc, 0.5, 1.0);
vec3 a = (inv_view * vec4(near.xyz / near.w, 1.0)).xyz;
vec3 b = (inv_view * vec4(far.xyz / far.w, 1.0)).xyz;
float t = a.y / (a.y - b.y);
return a + (b-a) * t;
}


void fragment() {
ALBEDO = fog_color.rgb;
vec3 water = water_point(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
float distance_to_boat = length(water.xz - boat_position.xz);
ALPHA = distance_to_boat > clear_radius ? 1.0 : 0.0;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
