shader_type spatial;
render_mode cull_disabled;

vec3 colour(vec2 uv) {
    int h = int(uv.x * 3.0);
    vec3 c = h == 0 ? vec3(0.81, 0.07, 0.15)
           : h == 1 ? vec3(1.0, 1.0, 1.0)
                    : vec3(0.0, .15, 0.33);
    return c;
}

void fragment() {
    ALBEDO = colour(UV);
}
