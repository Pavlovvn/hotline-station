shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(1.0);      // белый сверху
uniform vec4 bottom_color : source_color = vec4(0.16,0.85,0.90, 1.0); // голубой снизу

void fragment() {
    // Берём исходный цвет текстуры (она белая, поэтому просто умножаем)
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Смешиваем цвета по вертикали: UV.y = 0 (верх) -> top_color, UV.y = 1 (низ) -> bottom_color
    vec4 gradient_color = mix(top_color, bottom_color, UV.y);
    
    // Умножаем текстуру на градиент, сохраняя альфу
    COLOR = vec4(tex_color.rgb * gradient_color.rgb, tex_color.a);
}