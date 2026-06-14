shader_type canvas_item;

uniform float speed : hint_range(0.1, 5.0) = 1.0; // Скорость переливания

void fragment() {
    // Исходный цвет текстуры (если она есть)
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Три ключевых цвета
    vec3 red    = vec3(1.0, 0.0, 0.0);   // красный
    vec3 orange = vec3(1.0, 0.5, 0.0);   // оранжевый
    vec3 purple = vec3(0.7, 0.0, 1.0);   // фиолетовый
    
    // Циклическое время (полный цикл - 3 условные единицы)
    float t = mod(TIME * speed, 3.0);
    vec3 mixed_color;
    
    if (t < 1.0) {
        // От красного к оранжевому
        float f = t;               // 0..1
        mixed_color = mix(red, orange, f);
    } else if (t < 2.0) {
        // От оранжевого к фиолетовому
        float f = t - 1.0;         // 0..1
        mixed_color = mix(orange, purple, f);
    } else {
        // От фиолетового обратно к красному
        float f = t - 2.0;         // 0..1
        mixed_color = mix(purple, red, f);
    }
    
    // Применяем цвет как оттенок (умножение на исходный цвет текстуры)
    COLOR = tex_color * vec4(mixed_color, 1.0);
}