shader_type spatial;

render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec4 outline_color : source_color = vec4(0.106, 0.102, 0.090, 1.0);
uniform float outline_width = 2.0;
//////////////////////////////////////////

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 0.5, 1.0);
}

bool solid_at(vec2 uv) {
	return texture(depth_tex, uv).r > 0.0;
}

//////////////////////////////////
void fragment() {
	
	if (solid_at(SCREEN_UV)) {
	discard;
	}
	
		vec2 step_size = outline_width / VIEWPORT_SIZE;
	bool near = false;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * 0.785398;
		vec2 look = SCREEN_UV + vec2(cos(angle), sin(angle)) * step_size;
		if (solid_at(look)) {
			near = true;
		}
		
	}
		
	if (!near) {
	discard;
	}
	ALBEDO = outline_color.rgb;	
		
	ALPHA = 1.0;
	
	
}
