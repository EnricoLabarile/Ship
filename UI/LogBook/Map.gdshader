shader_type canvas_item;

uniform vec4 land_color : source_color = vec4(1.0,1.0,1.0,1.0);
uniform vec4 sea_color : source_color = vec4(0.5,0.5,0.5,1.0);


void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
float land = texture(TEXTURE, UV).a;
COLOR = land > 0.5 ? land_color : sea_color;
}
