extends Node
class_name CenterOnScrollContainer

@export_category("Components")
@export var scroll_container: ScrollContainer

var selection_tween: Tween

func center_on_control(control: Control):
	var target_scroll = (
		control.position.y
		- scroll_container.size.y * 0.5
		+ control.size.y * 0.5
	)
	
	if selection_tween and selection_tween.is_valid():
		selection_tween.kill()
	
	selection_tween = create_tween()
	selection_tween.set_trans(Tween.TRANS_QUART)
	selection_tween.set_ease(Tween.EASE_OUT)

	selection_tween.tween_property(
		scroll_container,
		"scroll_vertical",
		target_scroll,
		0.5
	)
