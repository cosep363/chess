shader_type canvas_item;
// Oxblood damask wallpaper with a soft gaslight glow.
void fragment() {
    vec2 px = FRAGCOORD.xy / 46.0;
    vec2 cell = fract(px + vec2(0.0, 0.5 * mod(floor(px.x), 2.0))) - 0.5;
    float petal = length(cell) * (1.0 + 0.35 * cos(atan(cell.y, cell.x) * 4.0));
    float motif = smoothstep(0.02, 0.0, abs(petal - 0.30) - 0.025) + smoothstep(0.10, 0.07, petal);
    float stripe = step(0.93, fract(px.x));
    float glow = 1.0 - smoothstep(0.1, 0.9, distance(UV, vec2(0.5, 0.35)));
    vec3 base = mix(vec3(0.095, 0.030, 0.040), vec3(0.235, 0.075, 0.090), glow);
    COLOR = vec4(base + vec3(0.075, 0.055, 0.022) * motif + vec3(0.02, 0.012, 0.005) * stripe, 1.0);
}
