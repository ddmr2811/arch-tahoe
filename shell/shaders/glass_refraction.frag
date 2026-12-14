#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec4 region;
    float radius;
    float bevel;
    float strength;
    float dispersion;
    float blur;
    float rim;
};

layout(binding = 1) uniform sampler2D source;

float roundedBox(vec2 p, vec2 halfSize, float r, out vec2 normal)
{
    vec2 q = abs(p) - halfSize + r;
    vec2 s = vec2(p.x < 0.0 ? -1.0 : 1.0, p.y < 0.0 ? -1.0 : 1.0);
    if (q.x > 0.0 && q.y > 0.0)
        normal = s * normalize(q);
    else
        normal = q.x > q.y ? vec2(s.x, 0.0) : vec2(0.0, s.y);
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main()
{
    vec2 halfSize = size * 0.5;
    vec2 p = qt_TexCoord0 * size - halfSize;
    vec2 normal;
    float r = min(radius, min(halfSize.x, halfSize.y));
    float dist = roundedBox(p, halfSize, r, normal);
    float coverage = clamp(0.5 - dist, 0.0, 1.0);
    if (coverage <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }

    float edge = clamp(1.0 + dist / max(bevel, 1.0), 0.0, 1.0);
    float lens = edge * edge * (3.0 - 2.0 * edge);
    vec2 pxToUv = region.zw / size;
    vec2 uv = region.xy + qt_TexCoord0 * region.zw;
    vec2 shift = normal * strength * lens * pxToUv;

    vec2 sampleUv = uv + shift;
    vec2 step = blur * pxToUv;
    vec3 color = texture(source, sampleUv).rgb * 0.2;
    color += texture(source, sampleUv + vec2( step.x, 0.0)).rgb * 0.1;
    color += texture(source, sampleUv + vec2(-step.x, 0.0)).rgb * 0.1;
    color += texture(source, sampleUv + vec2(0.0,  step.y)).rgb * 0.1;
    color += texture(source, sampleUv + vec2(0.0, -step.y)).rgb * 0.1;
    color += texture(source, sampleUv + step * 0.7071).rgb * 0.1;
    color += texture(source, sampleUv - step * 0.7071).rgb * 0.1;
    color += texture(source, sampleUv + vec2(step.x, -step.y) * 0.7071).rgb * 0.1;
    color += texture(source, sampleUv + vec2(-step.x, step.y) * 0.7071).rgb * 0.1;

    float red = texture(source, uv + shift * (1.0 + dispersion)).r;
    float blue = texture(source, uv + shift * (1.0 - dispersion)).b;
    color.r = mix(color.r, red, lens);
    color.b = mix(color.b, blue, lens);
    color += rim * lens * lens;

    fragColor = vec4(clamp(color, 0.0, 1.0), 1.0) * coverage * qt_Opacity;
}
