shader_type canvas_item;
uniform float skew = 0.2;

void vertex() {
	VERTEX.x += VERTEX.y * skew;
} 