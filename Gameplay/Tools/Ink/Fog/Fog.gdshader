shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled;

uniform vec4 fog_color : source_color = vec4(0.0,0.0,0.0,1.0);

void vertex() {
POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

uniform sampler2D charted_mask : filter_linear;
uniform float world_size = 512.0;
uniform float cell_size = 4.0;

uniform float fog_strength : hint_range(0.0,1.0) = 1.0;

// below values are used to sample scene color and darken it, rather than the fog being a semi-transaprent black veil
uniform sampler2D screen_tex : hint_screen_texture, filter_linear; 
uniform float fog_brightness : hint_range(0.0, 5.0) = 1.0;
uniform float fog_contrast : hint_range(0.2, 4.0) = 1.0;
uniform bool use_remap = false;

//Lookout Area: the circle with no fog that follows the boat (radius 0 = off)
uniform vec2 lookout_center = vec2(100000.0, 10000.0);
uniform float lookout_radius = 20.0;
uniform float lookout_edge : hint_range(0.5,20.0) = 4.0;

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

float cell_fog(vec2 cell) {
	
	vec2 cell_middle = (cell + 0.5) * cell_size;
	return step(lookout_radius, distance(cell_middle, lookout_center));
}

float lookout_mask(vec2 point) {
	vec2 place = point / cell_size - 0.5;
	vec2 cell = floor(place);
	vec2 blend = fract(place);
	float top = mix(cell_fog(cell), cell_fog(cell + vec2(1.0, 0.0)), blend.x);
	float bottom = mix(cell_fog(cell + vec2(0.0, 1.0)), cell_fog(cell + vec2(1.0, 1.0)), blend.x);
	return mix(top, bottom, blend.y);
}

void fragment() {
	
	
	
ALBEDO = fog_color.rgb;
vec3 water = water_point(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
vec2 map_uv = (water.xz + world_size / 2.0) / world_size;

float amount = texture (charted_mask, map_uv).r;
amount *= lookout_mask(water.xz);
if (use_remap) {
	vec3 scene = texture(screen_tex, SCREEN_UV).rgb;
	float light = max(dot(scene, vec3(0.299, 0.587, 0.114)), 0.001);
	float keep = (1.0 - fog_strength) * fog_brightness * pow(light, fog_contrast - 1.0);
	keep = min(keep, 1.0);
	ALPHA = amount * (1.0 - keep);
	} else {
		
	ALPHA = amount * fog_strength;		
	}
	
	



/*ALPHA = texture(charted_mask, map_uv).r;*/
/*ALPHA *= smoothstep(lookout_radius - lookout_edge, lookout_radius, distance(water.xz, lookout_center));*/
/*ALPHA *= fog_strength;*/

}
