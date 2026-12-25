shader_type canvas_item;

uniform float dir = 0.0;
uniform float layer_count = 0.0;
uniform vec4 color1 : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 color2 : source_color = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec4 gradient_bottom : source_color = vec4(0.0, 1.0, 1.0, 1.0);

float lengthdir_x(float len, float dir_deg) {
    return len * cos(radians(dir_deg));
}

void fragment() {
    vec4 col = vec4(0.0);
    vec2 uv = UV;
    vec2 center = vec2(0.5, 0.5);

    // Многослойная прорисовка
    for (int i = 0; i < 20; i++) {
        if (float(i) >= layer_count) break;

        float scale = 0.8 + float(i) * 0.005;
        float angle_deg = lengthdir_x(2.0, dir * 0.25 + float(i) * 6.0);
        float angle_rad = radians(angle_deg);

        float blend1 = 0.5 + lengthdir_x(0.5, dir);
        float blend2 = float(i) * 0.05;
        vec3 c1 = mix(color1.rgb, color2.rgb, blend1);
        vec3 c2 = mix(color2.rgb, color1.rgb, blend1);
        vec3 layer_color = mix(c1, c2, blend2);

        vec2 offset = uv - center;
        float c = cos(angle_rad);
        float s = sin(angle_rad);
        mat2 rot = mat2(vec2(c, s), vec2(-s, c));
        vec2 new_uv = center + rot * (offset / scale);
        vec4 tex = texture(TEXTURE, new_uv);

        col.rgb += tex.rgb * layer_color * tex.a;
        col.a = max(col.a, tex.a);
    }

    // Чёрная тень со смещением
    // Преобразуем ivec2 в vec2 явно
    vec2 tex_size = vec2(textureSize(TEXTURE, 0));
    vec2 shadow_uv = uv - (1.0 / tex_size);
    vec4 shadow_tex = texture(TEXTURE, shadow_uv);
    col.rgb += shadow_tex.rgb * vec3(0.0) * shadow_tex.a;
    col.a = max(col.a, shadow_tex.a);

    // Финальный текст с вертикальным градиентом
    vec4 final_tex = texture(TEXTURE, uv);
    vec3 final_color = mix(vec3(1.0), gradient_bottom.rgb, uv.y);
    col.rgb = mix(col.rgb, final_tex.rgb * final_color, final_tex.a);
    col.a = max(col.a, final_tex.a);

    COLOR = col;
}