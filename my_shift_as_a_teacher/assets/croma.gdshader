shader_type canvas_item;

void fragment() {
	vec4 sample_color = COLOR;
	float green_lead = sample_color.g - max(sample_color.r, sample_color.b);
	float key = smoothstep(0.25, 0.55, green_lead) * smoothstep(0.48, 0.83, sample_color.g);
	sample_color.a *= 1.0 - key;
	COLOR = sample_color;
}
