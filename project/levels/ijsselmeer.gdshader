shader_type spatial;
render_mode unshaded;
varying vec2 pos;

void vertex() {
    pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
    vec2 p = pos;
    float t = TIME * 0.8;
    float d = min(abs(p.y - 20.0), abs(p.y + 6.0));
    d = max(d, abs(p.x) - 27.0);
    float ripple = sin(p.y * 3.8 + 1.2 * sin(p.x * 2.8 + t) + t);
    float wave = sin(7.0 * p.y - t + ripple + 0.7 * sin(p.x * 2.0 + t));
    float caustic = sin(p.x * 2.0 + p.y * 3.5 + t) + sin(p.x * 3.8 - p.y * 4.0 - t);
    vec3 sea = mix(vec3(0.046,0.69,0.66), vec3(0.009,0.23,0.49),
            smoothstep(0.0, 12.0, d + 0.65 * ripple));
    sea += vec3(0.015,0.075,0.08) * step(0.55, wave);
    float foam = max(1.0 - smoothstep(0.3,0.48,d - 0.15 * wave), step(1.2,caustic) * step(0.92,wave));
    ALBEDO = mix(mix(sea, vec3(0.78,1.0,1.0), foam), vec3(0.38,0.7,0.87),
            smoothstep(40.0, 160.0, length(p - CAMERA_POSITION_WORLD.xz)));
}
