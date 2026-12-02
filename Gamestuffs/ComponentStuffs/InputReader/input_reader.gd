extends Node
class_name InputReader

func get_horizontal_axis() -> float:
	return Input.get_axis("left", "right")

func get_vertical_axis() -> float:
	return Input.get_axis("up", "down")

func get_input_vector() -> Vector2:
	return Input.get_vector("left", "right", "up", "down").normalized()
