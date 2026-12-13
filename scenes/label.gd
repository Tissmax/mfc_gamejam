extends Label

func _ready() -> void:
	GameManager.satisfaction_changed.connect(_on_new_satisfaction)

func _on_new_satisfaction(s: float):
	text = format_number(int(s))

func format_number(n: int, separator: String = ".") -> String:
	var s := str(abs(n))
	var result := ""
	while s.length() > 3:
		result = separator + s.substr(s.length() - 3) + result
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + result