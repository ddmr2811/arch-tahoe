#version 440

layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 qt_TexCoord0;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 startRect;
    vec4 endRect;
    float progress;
};

out gl_PerVertex { vec4 gl_Position; };

void main()
{
    vec2 uv = qt_MultiTexCoord0;
    float funnel = smoothstep(0.0, 0.45, progress);
    float slide = smoothstep(0.25, 1.0, progress);
    float span = max(endRect.y - startRect.y, 1.0);

    float y = min(startRect.y + uv.y * startRect.w + slide * span, endRect.y);
    float depth = clamp((y - startRect.y) / span, 0.0, 1.0);
    float pull = funnel * smoothstep(0.0, 1.0, depth);

    float left = mix(startRect.x, endRect.x - endRect.z * 0.5, pull);
    float right = mix(startRect.x + startRect.z, endRect.x + endRect.z * 0.5, pull);

    qt_TexCoord0 = uv;
    gl_Position = qt_Matrix * vec4(mix(left, right, uv.x), y, 0.0, 1.0);
}
