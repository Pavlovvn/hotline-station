shader_type canvas_item;

// Скорость перелива (можно менять из кода)
uniform float speed = 1.0;

// Текстура-градиент (одномерная, по горизонтали)
uniform sampler2D gradient;

void fragment() {
    // Время, масштабированное скоростью
    float t = TIME * speed;
    
    // Получаем цвет из градиента, циклически повторяя (fract)
    vec2 uv = vec2(fract(t), 0.5);
    vec4 gradient_color = texture(gradient, uv);
    
    // Умножаем на исходный цвет спрайта (если он белый, то просто заменяем)
    COLOR = gradient_color * texture(TEXTURE, UV);
}