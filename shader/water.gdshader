shader_type canvas_item;

uniform vec4 foam_color : source_color = vec4(1.0);
uniform float speed = 1.5;
uniform float segments = 30.0;  // menos = tramos más grandes
uniform float steps = 4.0;      // niveles de "pixelado" en el grosor

float hash(float x){
    return fract(sin(x * 12.9898) * 43758.5453);
}

void fragment(){
    // 0 = costa, 1 = extremo exterior de la línea
    float d = abs(UV.y - 0.5) * 2.0;
    d = floor(d * steps) / steps;  // saltos escalonados, look pixel art

    float n = hash(floor(UV.x * segments));
    float band = 0.4 + 0.4 * sin(TIME * speed + n * 6.28);

    COLOR = d < band ? foam_color : vec4(0.0);
}