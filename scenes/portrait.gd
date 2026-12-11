extends TextureRect

var current_satisfaction
var texture_by_satisfaction: Dictionary[int, String] = {
	0:"icon.svg",
	25:"assets/images.jpg",
	50:"icon.svg",
	75:"assets/images.jpg"
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(_delta: float) -> void:
	if current_satisfaction <= 25:
		_change_texture(0)
	if current_satisfaction > 25 and current_satisfaction <= 50:
		_change_texture(25)
	if current_satisfaction > 50 and current_satisfaction <= 75:
		_change_texture(50)
	if current_satisfaction > 75:
		_change_texture(75)

func _change_texture(value: int):
	if texture_by_satisfaction[value] == texture.resource_path:
		return
	texture = load(texture_by_satisfaction[value])
