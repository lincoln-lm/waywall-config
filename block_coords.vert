#version 300 es
precision highp float;
precision highp int;

in vec2 v_src_pos;
in vec2 v_dst_pos;

uniform vec2 u_src_size;
uniform vec2 u_dst_size;
uniform sampler2D u_texture;

out vec2 f_src_pos;
flat out ivec3 f_line; // (line_end, x_end, y_end)

const ivec4 anchor = ivec4(ANCHOR);
const float threshold = 0.01;
const vec3 TEXT_COLOR = vec3(0.866, 0.866, 0.866);
const int LINE_END_COUNTER_MAX = 30;
const int SPACE_WIDTH = 9;

bool is_text(ivec2 p) {
    vec3 c = texelFetch(u_texture, p, 0).rgb;
    return all(lessThan(abs(c - TEXT_COLOR), vec3(threshold)));
}

void main() {
    gl_Position.x = 2.0 * (v_dst_pos.x / u_dst_size.x) - 1.0;
    gl_Position.y = 1.0 - 2.0 * (v_dst_pos.y / u_dst_size.y);
    gl_Position.zw = vec2(1.0);

    f_src_pos = v_src_pos / u_src_size;

    int line_end_counter = LINE_END_COUNTER_MAX;
    int line_end = 0;
    int x_end = 0;
    int y_end = 0;
    for (int x = 0; x < anchor.z; x++) {
        bool has_text = false;
        for (int y = 0; y < anchor.w; y += 3) {
            if (is_text(ivec2(x + anchor.x, y + anchor.y))) {
                has_text = true;
                break;
            }
        }
        if (line_end_counter == LINE_END_COUNTER_MAX - SPACE_WIDTH) {
            if (x_end == 0) {
                x_end = x;
            } else if (y_end == 0) {
                y_end = x;
            }
        }
        if (has_text) {
            line_end_counter = LINE_END_COUNTER_MAX;
        } else {
            line_end_counter--;
        }
        if (line_end_counter <= 0) {
            line_end = x - line_end_counter;
            break;
        }
    }
    f_line = ivec3(line_end, x_end, y_end);
}