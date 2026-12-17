#version 440
// Compile: /usr/lib/qt6/bin/qsb --qt6 -o wavy.frag.qsb wavy.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float size;
    float baseRadius;
    float waveAmplitude;
    float waves;
    float angle;
    float pixel;
    vec4 fillColor;
};

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float edge = baseRadius + waveAmplitude * sin(waves * (atan(p.y, p.x) - angle));
    float a = clamp((edge - length(p)) / pixel + 0.5, 0.0, 1.0) * fillColor.a * qt_Opacity;
    fragColor = vec4(fillColor.rgb * a, a);
}
