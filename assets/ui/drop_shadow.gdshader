shader_type canvas_item;

uniform vec2 shadow_offset = vec2(3.0, 5.0);
uniform float shadow_softness = 4.0;
uniform vec4 shadow_color : source_color = vec4(0.16, 0.22, 0.17, 0.26);

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (base.a >= 0.999) {
		COLOR = base;
	} else {
		float shadow = 0.0;
		vec2 texel = TEXTURE_PIXEL_SIZE;
		vec2 spread = texel * max(shadow_softness, 0.0) * 0.75;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 sample_uv = clamp(UV + shadow_offset * texel + vec2(float(x), float(y)) * spread, vec2(0.0), vec2(1.0));
				shadow = max(shadow, texture(TEXTURE, sample_uv).a);
			}
		}
		float shadow_alpha = shadow * shadow_color.a;
		vec3 rgb = mix(shadow_color.rgb, base.rgb, base.a);
		COLOR = vec4(rgb, max(base.a, shadow_alpha));
	}
}
