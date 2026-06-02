shader_type canvas_item;
uniform float a_min;
uniform float factor;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if(texture(TEXTURE,UV).a>a_min){
		COLOR-=texture(TEXTURE,UV)*(UV.y)*factor;
		COLOR.a=1.0;
	}
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
