shader_type canvas_item;

// --- SETTINGS ---
// Change these in the Inspector later!
uniform vec4 stripe_color : source_color = vec4(0.0, 0.0, 0.0, 0.6); // Dark Black Stripes
uniform vec4 base_color : source_color = vec4(0.0, 0.0, 0.4, 0.3);   // Dark Blue Glass
uniform float density : hint_range(10.0, 100.0) = 40.0;              // Number of stripes
uniform float angle : hint_range(-3.14, 3.14) = -0.785;              // Angle (45 degrees)

void fragment() {
	// Logic to create sharp diagonal stripes
	// It uses the screen coordinates (UV) to draw lines
	// Uses the screen pixels instead of the box size.
	// The pattern stays locked to the screen while the box slides over it.
	
	float w = cos(angle) * SCREEN_UV.x * (360.0/800.0) + sin(angle) * SCREEN_UV.y;
	
	// This math creates the alternating pattern 
	if (floor(mod(w * density, 2.0)) < 0.001) {
		COLOR = base_color;
	} else {
		COLOR = stripe_color;
	}
}