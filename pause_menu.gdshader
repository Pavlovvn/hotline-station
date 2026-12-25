shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
    vec2 uv = SCREEN_UV;
    // Сдвиг каналов
    float r = texture(screen_texture, uv + vec2(0.003, 0.0)).r;
    float b = texture(screen_texture, uv - vec2(0.003, 0.0)).b;
    float g = texture(screen_texture, uv).g;
    // Шум и джиттер
    float noise = fract(sin(dot(uv * TIME, vec2(12.9898, 78.233))) * 43758.5453);
    uv.x += (noise - 0.5) * 0.01; // Небольшой горизонтальный сдвиг
    // Сканлайны
    float scanline = sin(uv.y * 400.0) * 0.04;
    COLOR = vec4(r - scanline, g - scanline, b - scanline, 1.0);
}