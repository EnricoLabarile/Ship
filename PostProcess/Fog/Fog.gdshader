shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled;

uniform vec4 fog_color : source_color = vec4(0.0,0.0,0.0,1.0);

void vertex() {
POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

uniform sampler2D fog_tex : filter_linear;
uniform float world_size = 512.0;

uniform sampler2D fog_pattern : source_color, filter_nearest, repeat_enable;
uniform float pattern_size = 8.0;

uniform float fog_strength : hint_range(0.0,1.0) = 1.0;

//values to define a radius around the boat (with no fog)
uniform vec2 boat_spot = vec2(100000.0, 10000.0);
uniform float boat_sight = 20.0;
uniform float boat_edge : hint_range(0.5,20.0) = 4.0;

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
vec2 map_uv = (water.xz + world_size / 2.0) / world_size;
ALPHA = texture(fog_tex, map_uv).r;
ALPHA *= smoothstep(boat_sight - boat_edge, boat_sight, distance(water.xz, boat_spot));
ALPHA *= fog_strength;

}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
