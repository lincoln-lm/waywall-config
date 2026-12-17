#version 300 es
precision highp float;
precision highp int;

in vec2 f_src_pos;
flat in ivec3 f_line;

uniform sampler2D u_texture;
uniform int u_cur_time;

out vec4 fragColor;

const float threshold = 0.01;
const vec3 TEXT_COLOR = vec3(0.866, 0.866, 0.866);

const ivec4 anchor = ivec4(ANCHOR);

bool is_text(ivec2 p, ivec2 size) {
    vec3 c = texelFetch(u_texture, clamp(p, ivec2(0), size - 1), 0).rgb;
    return all(lessThan(abs(c - TEXT_COLOR), vec3(threshold)));
}

void main() {
    int line_end = f_line.x;
    int x_end = f_line.y;
    int y_end = f_line.z;
    if (line_end == 0 || x_end == 0 || y_end == 0) {
        fragColor = vec4(0.0);
        return;
    }

    ivec2 size = textureSize(u_texture, 0);
    ivec2 pos = ivec2(f_src_pos * vec2(size)) - anchor.xy;
    pos.x -= (anchor.z - line_end) / 2;
    if (pos.x < 0) {
        fragColor = vec4(0.0);
        return;
    }

    ivec2 ofs_pos = pos + anchor.xy;
    if (is_text(ofs_pos, size)) {
        if (pos.x < x_end) {
            fragColor = vec4(1.0, 0.0, 0.0, 1.0);
        }
        else if (pos.x < y_end) {
            fragColor = vec4(0.0, 1.0, 0.0, 1.0);
        }
        else {
            fragColor = vec4(0.5, 0.5, 1.0, 1.0);
        }
        return;
    }
    if (is_text(ofs_pos - 2, size)) {
        fragColor = vec4(0.09, 0.04, 0.027, 1.0);
        return;
    }
    fragColor = vec4(0.0);
}