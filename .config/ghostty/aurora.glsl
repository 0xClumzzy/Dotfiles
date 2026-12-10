// aurora.glsl - slow aurora borealis drifting behind the terminal text.
// Soft, blurred ribbons in green/cyan/violet; subtle enough for daily use.
// Tweak: AURORA_INTENSITY below (0.0 - 1.0).

#define AURORA_INTENSITY 0.55

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
        mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
        u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 4; i++) {
        v += amp * noise(p);
        p = p * 2.02 + vec2(13.7, 7.3);
        amp *= 0.5;
    }
    return v;
}

// One soft ribbon layer: a wobbling band carved out of flowing noise.
float ribbon(vec2 p, float t, float seed) {
    float wobble = fbm(p * vec2(0.6, 1.4) + vec2(t * 0.35, seed));
    float wave = sin(p.x * 1.4 + wobble * 3.0 + seed * 5.0 + t * 0.6);
    float band = pow(0.5 + 0.5 * wave, 4.0);
    float flow = fbm(p * vec2(0.9, 2.1) + vec2(-t * 0.25, seed * 3.0 + t * 0.2));
    return band * smoothstep(0.30, 0.80, flow + 0.25 * band);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float aspect = iResolution.x / iResolution.y;
    vec2 p = vec2(uv.x * aspect * 1.6, uv.y * 1.6);
    float t = iTime * 0.12;

    // Aurora hangs from the top of the sky and fades out lower down.
    // (Ghostty's y axis points down: uv.y = 0 is the top.)
    float vert = smoothstep(0.0, 0.35, uv.y) * (1.0 - smoothstep(0.45, 1.0, uv.y));
    vert = mix(0.35, 1.0, vert);

    vec3 col = vec3(0.0);
    // green-teal base curtain
    col += vec3(0.10, 0.85, 0.45) * ribbon(p + vec2(0.0, 0.15), t, 0.0) * 0.9;
    // cyan mid layer drifting the other way
    col += vec3(0.20, 0.65, 0.95) * ribbon(p * 1.25 + vec2(0.8, -0.1), t * 1.15, 1.7) * 0.7;
    // violet crown
    col += vec3(0.60, 0.35, 0.95) * ribbon(p * 1.6 + vec2(-0.6, 0.3), t * 0.85, 3.4) * 0.5;

    // slow breathing glow
    col *= 0.85 + 0.15 * sin(iTime * 0.4);
    col *= vert;

    // Composite: keep the text exactly as rendered, tint only the background.
    vec4 term = texture(iChannel0, uv);
    float lum = dot(term.rgb, vec3(0.299, 0.587, 0.114));
    float textMask = smoothstep(0.10, 0.45, lum);
    vec3 outCol = term.rgb + col * (1.0 - textMask) * AURORA_INTENSITY;

    fragColor = vec4(outCol, term.a);
}
