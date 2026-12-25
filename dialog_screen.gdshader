shader_type canvas_item;

// Цвета заданы напрямую (эквивалент #FA37FF и #379CFF)
uniform vec4 color_a : source_color = vec4(0.980, 0.216, 1.0, 1.0); // #FA37FF
uniform vec4 color_b : source_color = vec4(0.216, 0.612, 1.0, 1.0); // #379CFF

// Скорость анимации (0 = не анимировать)
uniform float speed : hint_range(0.0, 10.0) = 1.0;

void fragment() {
    float t = (sin(TIME * speed) + 1.0) * 0.5; // плавные колебания 0..1
    COLOR = mix(color_a, color_b, t);
}