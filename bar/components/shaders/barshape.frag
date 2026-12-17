#version 440
// Compile: /usr/lib/qt6/bin/qsb --qt6 -o barshape.frag.qsb barshape.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float w;
    float h;
    float barHeight;
    float popupLeft;
    float popupRight;
    float popupHeight;
    float radius;
    float power;
    vec4 fillColor;
};

// Distance to a Hyprland style corner
float curve(vec2 v, float r) {
    vec2 p = abs(v) / max(r, 0.001);
    float l = max(pow(pow(p.x, power) + pow(p.y, power), 1.0 / power), 0.001);
    vec2 grad = vec2(pow(p.x / l, power - 1.0), pow(p.y / l, power - 1.0));
    return (l - 1.0) * r / length(grad);
}

// Inverted corner, q points away from the joint
float scoop(vec2 q, float r) {
    float box = max(max(q.x, q.y) - r, -4.0 - q.x);
    return max(box, -curve(q - r, r));
}

// 1 a little before the popup touches the edge, avoids a thin slit
float closing(float gap) {
    return clamp((radius - gap) / (radius - 6.0), 0.0, 1.0);
}

// One side of the popup, x measured from the screen edge
float side(vec2 p, float gap, float r) {
    // Fill the gap as the popup reaches the edge
    float k = closing(gap);
    float top = barHeight + popupHeight * k;
    float d = max(p.x - gap - 8.0, p.y - top);

    float edge = mix(min(radius, gap / 2.0), radius, k);
    edge = mix(radius, edge, clamp(popupHeight / radius, 0.0, 1.0));
    d = min(d, scoop(vec2(p.x, p.y - top), edge));

    float s = min(r, gap / 2.0) * (1.0 - k);
    if (s > 0.01) d = min(d, scoop(vec2(gap - p.x, p.y - top), s));
    return d;
}

// Popup body, one half
float body(vec2 p, float gap, float r) {
    float bottom = barHeight + popupHeight;
    float c = min(r, gap) * (1.0 - closing(gap));
    float left = gap < 0.5 ? -100.0 : gap;
    if (c > 0.01 && p.x < left + c && p.y > bottom - c)
        return curve(p - vec2(left + c, bottom - c), c);
    return max(left - p.x, p.y - bottom);
}

void main() {
    vec2 p = qt_TexCoord0 * vec2(w, h);
    vec2 m = vec2(w - p.x, p.y);
    float d = p.y - barHeight;

    if (popupHeight > 0.01) {
        float gapL = max(popupLeft, 0.0);
        float gapR = max(w - popupRight, 0.0);
        float r = min(radius, popupHeight / 2.0);
        d = min(d, max(body(p, gapL, r), body(m, gapR, r)));
        d = min(d, min(side(p, gapL, r), side(m, gapR, r)));
    } else {
        d = min(d, min(scoop(vec2(p.x, d), radius), scoop(vec2(m.x, d), radius)));
    }

    float cover = clamp(0.5 - d / fwidth(p.x), 0.0, 1.0);
    // fillColor is premultiplied
    fragColor = fillColor * cover * qt_Opacity;
}
