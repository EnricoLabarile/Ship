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

// below values are used to sample scene color and darken it, rather than the fog being a semi-transaprent black veil
uniform sampler2D screen_tex : hint_screen_texture, filter_linear; 
uniform vec4 fog_dark : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 fog_light : source_color = vec4(0.35, 0.35, 0.35, 1.0);
uniform float fog_gamma : hint_range(0.2, 3.0) = 1.0;
uniform bool use_remap = false;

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

float amount = texture (fog_tex, map_uv).r;
amount *= smoothstep(boat_sight-boat_edge, boat_sight, distance (water.xz, boat_spot));
if (use_remap) {
	vec3 scene = texture (screen_tex, SCREEN_UV).rgb;
	float light = dot (scene, vec3(0.299,0.577,0.114));
	light = pow (light, fog_gamma);
	vec3 fogged = mix(fog_dark.rgb, fog_light.rgb, light);
	vec3 scene_linear = pow (scene, vec3(2.2));
	ALBEDO =  mix (scene_linear, fogged, amount);
	ALPHA = 1.0;
	} else {
		
	ALPHA = amount * fog_strength;		
	}
	
	



/*ALPHA = texture(fog_tex, map_uv).r;*/
/*ALPHA *= smoothstep(boat_sight - boat_edge, boat_sight, distance(water.xz, boat_spot));*/
/*ALPHA *= fog_strength;*/

}
