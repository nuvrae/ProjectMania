shader_type canvas_item;

// LEARNING SHADERS FOR THE FIRST TIME, DO NOT FLAME ME

// ============== PROPERTIES =====================
// Controls how rounded the corners are (UV coordinates)
uniform float corner_radius : hint_range(0.0, 0.5) = 0.1;
// ===============================================

// Runs through every pixel the texture is visible on
void fragment() {
	// Get the current pixel's texture coordinates
	vec2 texture_coordinates = UV;
	
	// Center the coordinates and remove negative values
	vec2 centered_coordinates = abs(
		texture_coordinates - vec2(0.5)
	);
	
	// Define the rectangle's half-size
	vec2 rectangle_half_size = vec2(0.5);
	
	// Calculate the position relative to the rounded corners
	vec2 corner_distance = centered_coordinates
		- rectangle_half_size
		+ corner_radius;
	
	// Calculate the signed distance from the rounded rectangle
	float signed_distance = length(
		max(corner_distance, vec2(0.0))
	)
	+ min(
		max(corner_distance.x, corner_distance.y),
		0.0
	)
	- corner_radius;
	
	// Calculate the anti-aliased transparency mask
	float transparency_mask = 1.0 - smoothstep(
		0.0,
		fwidth(signed_distance),
		signed_distance
	);
	
	// Apply the rounded corner transparency
	COLOR.a *= transparency_mask;
}
