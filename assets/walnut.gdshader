shader_type canvas_item;
void fragment() {
    vec2 p = UV;
    float halo = max(0.0, 1.0 - length((p - vec2(0.30, 0.18)) * vec2(1.0, 0.8)));
    vec3 base = mix(vec3(0.055, 0.071, 0.095), vec3(0.11, 0.14, 0.18), halo * 0.65);
    float grain = fract(sin(dot(floor(p * vec2(1200.0, 900.0)), vec2(12.9898,78.233))) * 43758.5453);
    COLOR = vec4(base + (grain - 0.5) * 0.012, 1.0);
}
