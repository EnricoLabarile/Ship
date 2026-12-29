shader_type canvas_item;

uniform vec4 land_color : source_color = vec4(1.0,1.0,1.0,1.0);
uniform vec4 sea_color : source_color = vec4(0.5,0.5,0.5,1.0);
uniform vec4 fog_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform sampler2D charted_mask : filter_nearest;


void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	
float land = texture(TEXTURE, UV).a;
COLOR = land > 0.5 ? land_color : sea_color;

float fog = texture(charted_mask, UV).r;

if (fog > 0.5) {
		COLOR = fog_color;
}

}