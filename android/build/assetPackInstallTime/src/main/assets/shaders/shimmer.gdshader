shader_type canvas_item;

uniform float speed = 1.0;
uniform vec2 direction = vec2(1.0, 0.0);
uniform float width_factor = 0.15;
uniform vec4 shimmer_color : source_color = vec4(1.0, 0.9, 0.6, 1.0);
uniform float intensity = 0.7;
uniform bool loop = true;

// New timing controls
uniform float active_time = 1.2;
uniform float pause_time = 1.0;
uniform float fade_ratio = 0.18;
void fragment() {
    // 1. Capture the Modulate/Self_Modulate color from the node
    vec4 modulate_color = COLOR/texture(TEXTURE, UV);
    
    vec2 uv = UV;
    vec2 dir = normalize(direction);

    // motion coordinate along direction
    float motion = dot(uv, dir);

    // compute time within cycle
    float cycle = max(0.0001, active_time + pause_time);
    float t_in_cycle = loop ? mod(TIME, cycle) : TIME;

    // progress through the active phase
    float active_phase = clamp(t_in_cycle / max(0.0001, active_time), 0.0, 1.0);

    // smooth fade in/out
    float fi = clamp(fade_ratio, 0.0, 0.5);
    float fade_in = smoothstep(0.0, fi, active_phase);
    float fade_out = smoothstep(1.0, 1.0 - fi, active_phase);
    float fade = fade_in * fade_out;

    // compute shimmer position
    float pos = loop ? fract(active_phase * speed) : fract(TIME * speed);

    // distance from the shimmer line and band shape
    float dist = abs(motion - pos);
    float band = smoothstep(width_factor, 0.0, dist);

    // 2. Fetch the texture and Apply the Modulate color immediately
    vec4 base = texture(TEXTURE, uv) * modulate_color;

    // 3. Calculate intensity
    // We multiply by base.a so the shimmer doesn't appear in transparent areas
    float shimmer_strength = band * intensity * fade * base.a;

    // 4. Blend shimmer over the TINTED base
    vec3 out_rgb = mix(base.rgb, shimmer_color.rgb*modulate_color.rgb, shimmer_strength);

    // 5. Output final color
    COLOR.rgb = out_rgb;
    COLOR.a = base.a;
}