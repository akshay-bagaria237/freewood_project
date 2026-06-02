shader_type canvas_item;

void vertex() {
	// Called for every vertex the material is visible on.
}
const float n =0.35;
void fragment() {
	if(texture(TEXTURE,UV).r<n && texture(TEXTURE,UV).g<n && texture(TEXTURE,UV).b<n){
		COLOR = vec4(0,0,0,0);
	}
}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
