shader_type canvas_item;

// 0 = normal, 1 = solid white. Tile animates this down to 0 after a dig.
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR already holds the texture sample times modulate.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash_amount);
}
