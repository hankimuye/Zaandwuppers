shader_type spatial;
render_mode specular_disabled;

// World-space joints keep adjacent blocks aligned without external textures.
uniform vec3 tint : source_color;
uniform bool paving;
varying vec3 pos;
varying vec3 axis;

void vertex() {
    pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    axis = abs(MODEL_NORMAL_MATRIX * NORMAL);
}

float variation(vec2 cell) {
    vec3 p = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

void fragment() {
    vec2 uv = axis.x > 0.5 ? pos.zy : pos.xy;
    if (axis.y > 0.5) {
        uv = pos.xz;
    }
    uv /= paving ? vec2(1.6, 1.25) : vec2(1.1, 0.48);
    uv.x += mod(floor(uv.y), 2.0) * 0.5;
    float shade = variation(floor(uv));
    vec2 edge = 0.5 - abs(fract(uv) - 0.5);
    float gap = smoothstep(0.002, 0.014, min(edge.x, edge.y));
    ALBEDO = tint * mix(0.93, 1.04, shade) * mix(0.83, 1.0, gap);
    // A flush painted compass marks the open centre of the yard.
    if (paving && axis.y > 0.9 && abs(pos.y) < 0.01) {
        vec2 p = abs(pos.xz - vec2(0.0, 0.8));
        float r = length(p);
        vec3 blue = vec3(0.10, 0.38, 0.42);
        vec3 gold = vec3(0.89, 0.47, 0.13);
        vec3 paint = ALBEDO;
        if (r < 2.26) {
            if (r > 2.18 || (r < 2.09 && r > 1.93)) {
                paint = blue;
            }
            vec2 d = vec2(p.x + p.y, abs(p.y - p.x)) * 0.707107;
            if (d.x + 3.9 * d.y < 1.43) {
                paint = gold;
            }
            if (max(p.x, p.y) + 3.2 * min(p.x, p.y) < 1.82) {
                paint = blue;
            }
            if (r < 0.32) {
                paint = gold;
            }
            ALBEDO = mix(ALBEDO, paint * mix(0.80, 1.0, gap), 0.91);
        }
    }
    float base = smoothstep(0.0, 0.7, pos.y);
    float upper = smoothstep(3.0, 3.45, pos.y);
    if (axis.y < 0.1) {
        ALBEDO *= (0.82 + 0.18 * base);
        if (pos.y >= 3.0) {
            ALBEDO *= 0.88 + 0.12 * upper;
        }
    }
    ROUGHNESS = 1.0;
}
