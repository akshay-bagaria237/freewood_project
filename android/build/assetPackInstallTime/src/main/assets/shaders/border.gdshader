shader_type canvas_item;

uniform float border=4.0;
uniform float scale;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if(texture(vec2(UV)-vec2(border,border)/ vec2(textureSize(TEXTURE,0))/scale).a==0){
		COLOR.r+=(UV.y-0.5)/4;
		COLOR.g+=(UV.y-0.5)/4;
		COLOR.b+=(UV.y-0.5)/4;

	}
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
