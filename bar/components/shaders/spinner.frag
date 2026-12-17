#version 440
// Compile: /usr/lib/qt6/bin/qsb --qt6 -o spinner.frag.qsb spinner.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float size;
    float thickness;
    float start;
    float sweep;
    float pixel;
    vec4 fillColor;
    vec4 trackColor;
};

float cover(float d) { return clamp(0.5 - d / pixel, 0.0, 1.0); }

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float r = (size - thickness) / 2.0 - pixel;
    float ring = abs(length(p) - r) - thickness / 2.0;

    // Center the arc on the x axis
    float mid = start + sweep / 2.0;
    vec2 q = vec2(cos(mid) * p.x + sin(mid) * p.y, abs(cos(mid) * p.y - sin(mid) * p.x));
    float h = sweep / 2.0;
    float arc = atan(q.y, q.x) < h ? ring : length(q - r * vec2(cos(h), sin(h))) - thickness / 2.0;

    float t = cover(ring) * trackColor.a;
    float a = cover(arc) * fillColor.a;
    fragColor = (vec4(trackColor.rgb, 1.0) * t * (1.0 - a) + vec4(fillColor.rgb, 1.0) * a) * qt_Opacity;
}
