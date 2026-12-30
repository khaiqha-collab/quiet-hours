shader_type canvas_item;

// Godot 4 screen-reading blur shader for "Lost Glasses" mode.
// Turns the hallway into soft, abstract shapes and lights using mipmap LOD + radial Gaussian taps.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_strength : hint_range(0.0, 1.0) = 0.0;
uniform float max_blur_radius : hint_range(1.0, 24.0) = 14.0;
uniform float lod_level : hint_range(0.0, 5.0) = 2.8;

void fragment() {
	vec2 uv = SCREEN_UV;
	if (blur_strength <= 0.001) {
		COLOR = texture(screen_texture, uv);
	} else {
		vec2 texel = SCREEN_PIXEL_SIZE * max_blur_radius * blur_strength;
		float mip = lod_level * blur_strength;

		// 9-tap Gaussian-weighted cross + diagonal kernel combined with mipmap softening.
		vec3 sum = vec3(0.0);
		float weight_total = 0.0;

		vec2 offsets[9] = vec2[](
			vec2(0.0, 0.0),
			vec2(1.0, 0.0),
			vec2(-1.0, 0.0),
			vec2(0.0, 1.0),
			vec2(0.0, -1.0),
			vec2(0.707, 0.707),
			vec2(-0.707, 0.707),
			vec2(0.707, -0.707),
			vec2(-0.707, -0.707)
		);
		float weights[9] = float[](
			0.227027,
			0.121622,
			0.121622,
			0.121622,
			0.121622,
			0.071622,
			0.071622,
			0.071622,
			0.071622
		);

		for (int i = 0; i < 9; i++) {
			vec2 sample_uv = clamp(uv + offsets[i] * texel, vec2(0.001), vec2(0.999));
			sum += textureLod(screen_texture, sample_uv, mip).rgb * weights[i];
			weight_total += weights[i];
		}

		// Secondary wider ring for soft bokeh-like abstract shapes on overhead lights.
		vec2 outer_texel = texel * 1.9;
		vec3 outer = vec3(0.0);
		outer += textureLod(screen_texture, clamp(uv + vec2(1.0, 0.0) * outer_texel, vec2(0.001), vec2(0.999)), mip).rgb;
		outer += textureLod(screen_texture, clamp(uv + vec2(-1.0, 0.0) * outer_texel, vec2(0.001), vec2(0.999)), mip).rgb;
		outer += textureLod(screen_texture, clamp(uv + vec2(0.0, 1.0) * outer_texel, vec2(0.001), vec2(0.999)), mip).rgb;
		outer += textureLod(screen_texture, clamp(uv + vec2(0.0, -1.0) * outer_texel, vec2(0.001), vec2(0.999)), mip).rgb;
		outer *= 0.25;

		vec3 blurred = mix(sum / weight_total, outer, 0.35 * blur_strength);

		// Subtle soft eye-strain vignette when glasses are off.
		float dist = distance(uv, vec2(0.5));
		float vig = smoothstep(0.45, 0.92, dist) * 0.28 * blur_strength;
		blurred *= (1.0 - vig);

		COLOR = vec4(blurred, 1.0);
	}
}
