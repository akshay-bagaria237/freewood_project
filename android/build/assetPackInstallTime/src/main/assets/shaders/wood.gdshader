shader_type canvas_item;
uniform vec2 holePos[6];
uniform float holeDia= 10.25;
uniform float borderDia=0.0;
uniform vec2 scale;

/*vec4 texturePointSmooth(sampler2D tex, vec2 uv){
	vec2 size= vec2(textureSize(tex,0));
	vec2 pixel= vec2(1.0)/size;
	uv-=pixel *vec2(0.5);
	vec2 uv_pixels=uv*size;
	vec2 delta_pixel =fract(uv_pixels)-vec2(0.5);
	vec2 ddxy =fwidth(uv_pixels);
	vec2 mip =log2(ddxy)-0.5;
	return textureLod(tex,uv+(clamp(delta_pixel/ddxy,0.0,1.0)-delta_pixel)*pixel,min(mip.x,mip.y));
}*/
void fragment() {
	for(int i=0;i<6;i++){
		if(holePos[i]==vec2(0,0)){
			continue;
		}

		vec2 hole=holePos[i]*scale;
		//vec2 hole=vec2(203.0,19.0);
		float distance=distance(vec2(UV)* vec2(textureSize(TEXTURE,0))*scale,hole);

		if (distance<holeDia){
			COLOR.a=0.0;
		}
		else if (distance<holeDia+1.75 ){
			COLOR=vec4(0,0,0,1.0);
			COLOR.a=1.0-(UV.x*38.0-hole.x+15.0)/50.0;
		}
		else if (distance<holeDia+borderDia){
			COLOR.b=(distance-holeDia)*0.04/borderDia;
			COLOR.g=(distance-holeDia)*0.1/borderDia+0.12;
			COLOR.r=(distance-holeDia)*0.4/borderDia+0.1;

			//COLOR=vec4(1.0,0.5,0.1,1.0);

		}
		/*else{
			vec4 Texture=texturePointSmooth(TEXTURE,UV);
			COLOR=Texture.rgba;
		}*/
	}

}

//void light() {
	// Called for every pixel for every light affecting the CanvasItem.
	// Uncomment to replace the default light processing function with this one.
//}
