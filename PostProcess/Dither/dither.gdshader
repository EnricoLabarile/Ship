shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

uniform vec4 paper_color : source_color = vec4(0.922, 0.906, 0.863, 1.0);
uniform vec4 ink_color : source_color = vec4(0.106, 0.102, 0.090, 1.0);
uniform float dots_across = 600.0;
uniform int dots_per_pixel : hint_range(1, 4) = 1;

const float BAYER[16] = float[16](
	 0.0,  8.0,  2.0, 10.0,
	12.0,  4.0, 14.0,  6.0,
	 3.0, 11.0,  1.0,  9.0,
	15.0,  7.0, 13.0,  5.0
);


void fragment() {
	
	float dot_size = max(1.0, round(1.0 / SCREEN_PIXEL_SIZE.x / dots_across));
	vec2 block = floor(FRAGCOORD.xy / dot_size);
	vec2 uv = (block + 0.5) * dot_size * SCREEN_PIXEL_SIZE;
	
	vec3 c = texture(screen_tex, uv).rgb;

float grey = dot(c, vec3(0.299, 0.587, 0.114));

	float n = float(dots_per_pixel);
	float paper_share = 0.0;
	for (int x = 0; x < dots_per_pixel; x++) {
		for (int y = 0; y < dots_per_pixel; y++) {
			vec2 small_dot = block * n + vec2(float(x), float(y));
			ivec2 cell = ivec2(mod(small_dot, 4.0));
			float threshold = (BAYER[cell.y * 4 + cell.x] + 0.5) / 16.0;
			if (grey > threshold) {
				paper_share += 1.0;
			}
		}
	}
	paper_share = paper_share / (n * n);
	COLOR = mix(ink_color, paper_color, paper_share);

}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
