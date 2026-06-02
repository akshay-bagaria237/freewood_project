shader_type canvas_item;

// The top-left coordinates of the rectangle (in pixels)
uniform vec2 rect_pos = vec2(50.0, 50.0);

// The width and height of the rectangle (in pixels)
uniform vec2 rect_size = vec2(200.0, 150.0);

// The radius of the rounded corners (in pixels)
uniform float corner_radius = 20.0;

// The total resolution of the image/texture (in pixels)
// You must set this from your script or the inspector to match the texture size.
uniform vec2 img_size = vec2(500.0, 500.0);

// Signed Distance Function for a rounded box
float rounded_box_sdf(vec2 center_pos, vec2 size, float radius) {
    return length(max(abs(center_pos) - size + radius, 0.0)) - radius;
}

void fragment() {
    // 1. Convert current UV (0.0 to 1.0) to Pixel Coordinates
    vec2 pixel_pos = UV * img_size;
    
    // 2. Calculate the center of the desired rectangle
    vec2 center = rect_pos + (rect_size / 2.0);
    
    // 3. Calculate the position of the current pixel relative to the rect center
    vec2 p = pixel_pos - center;
    
    // 4. Calculate Half-Size (extents) of the rect
    vec2 half_size = rect_size / 2.0;
    
    // 5. Calculate distance to the edge of the rounded box
    // A negative distance means we are inside; positive means outside.
    float dist = rounded_box_sdf(p, half_size, corner_radius);
    
    // 6. Apply the crop
    // smoothstep is used here for Anti-Aliasing (AA) to prevent jagged edges.
    // It fades the alpha from 1.0 to 0.0 over a 1.5 pixel range at the edge.
    float alpha_mask = 1.0 - smoothstep(0.0, 1.5, dist);
    
    // 7. Output
    vec4 texture_color = texture(TEXTURE, UV);
    COLOR = vec4(texture_color.rgb, texture_color.a * alpha_mask);
}