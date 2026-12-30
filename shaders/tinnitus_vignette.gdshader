shader_type canvas_item;

// Subtle pulsing vignette overlay used during Tinnitus / Missing Hearing Aid mode.
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(0.08, 0.03, 0.04, 1.0);

void fragment() {
	if (intensity <= 0.001) {
		COLOR = vec4(0.0);
	} else {
		vec2 centered = UV - vec2(0.5);
		// Slight aspect-aware radial distance for a natural peripheral tunnel feel.
		centered.x *= 1.15;
		float dist = length(centered);
		float pulse = 0.85 + 0.15 * sin(TIME * 4.2);
		float edge = smoothstep(0.28, 0.82, dist);
		float alpha = clamp(edge * intensity * 0.62 * pulse, 0.0, 0.72);
		COLOR = vec4(tint_color.rgb, alpha);
	}
}
