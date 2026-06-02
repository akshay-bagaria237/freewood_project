shader_type canvas_item;
uniform int bgno=0;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if(texture(TEXTURE,UV).b!=0.0){
		if(bgno==1){
			COLOR=texture(TEXTURE,UV)*vec4(255.0/246.0,170.0/177.0,35.0/62.0,1.0);
		}
		if(bgno==2){
			COLOR=texture(TEXTURE,UV)*vec4(248.0/246.0,130.0/177.0,171.0/62.0,1.0);
		}
		if(bgno==3){
			COLOR=texture(TEXTURE,UV)*vec4(173.0/246.0,202.0/177.0,202.0/62.0,1.0);
		}
		if(bgno==6 || bgno==7){
			COLOR=texture(TEXTURE,UV)*vec4(190.0/246.0,190.0/177.0,190.0/62.0,1.0);
		}
	}
}