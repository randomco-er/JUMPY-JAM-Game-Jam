// designed to be used on a texture rect, as it interfaces with the TEXTURE property
// could probably work on sprite2ds aswell
shader_type canvas_item;

// uniform does the same as export
uniform float alpha_threshold = 0.01; // what pixel transparency is considered opaque
uniform int border_width = 1;

// fragment is all that's need because it draws for every pixel
// for outlines that's all we need to do
void fragment() {
	// vector2 variables for uv size of the viewport rather than the images
	// required because the highlight should be smaller than the 16x16 pixels
	vec2 uv_per_screen_x = dFdx(UV);
	vec2 uv_per_screen_y = dFdy(UV);
	// lookup rgba values for current rendered pixel
	vec4 pixel_details = texture(TEXTURE, UV);
	
	if (pixel_details.a > alpha_threshold) { // if pixel transparency is creater than the threshold
		COLOR = pixel_details; // set pixel color to it's current color (shader is responsible for rendering all pixels, so can't leave it blank)
	} else {
		float nearby_alpha = 0.0;
		
		// loops over a square of pixels (y and x) for the width of the border
		for (int y = -border_width; y <= border_width; y++) {
			for (int x = -border_width; x <= border_width; x++) {
				// if x and y are the same, it's the current pixel; no need for calculations
				if (x == 0 && y == 0) {
					continue;
				}
				
				// calculates offset from starting pixel, multiply by TEXTURE_PIXEL_SIZE to scale for the pixel size, cast to float because vec2 req floats
				// adding them together converts to a vec2 object as dFdx and dFdy scales in both directions
				vec2 offset = uv_per_screen_x * float(x) + uv_per_screen_y * float(y);
				
				// updates nearby_alpha to be the largest alpha size of it's offsets
				nearby_alpha = max(
					nearby_alpha, texture(TEXTURE, UV + offset).a
				);
			}
		}
		
		// converts nearby_alpha to either 0.0 or 1.0
		// 1.0 if atleast threshold, 0.0 if not; descides whether the pixel is solid if nearby solid pixels
		float outline_alpha = step(alpha_threshold, nearby_alpha);
		
		// color pixel solid white with the outline alpha
		COLOR = vec4(1.0, 1.0, 1.0, outline_alpha);
	}
	
}
