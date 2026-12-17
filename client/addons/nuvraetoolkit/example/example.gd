extends Node2D
## Nuvrae Toolkit V3.0.0 animation examples.
##
## Press the keys below to preview individual examples:
## 1: Entrance sequence
## 2: Attention nudge + shake
## 3: Wave + fade
## 4: Snap + hold
## 5: Custom curve
## 6: Orbit
## 7: Color transition

@onready var target_node = $Target
func _ready() -> void:
	play_entrance()
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1:
			play_entrance()
		KEY_2:
			play_attention()
		KEY_3:
			play_wave_and_fade()
		KEY_4:
			play_snap_and_hold()
		KEY_5:
			play_custom_curve()
		KEY_6:
			play_orbit()
		KEY_7:
			play_color_transition()

## Demonstrates sequential and parallel keyframes, move, scale, and fade.
func play_entrance() -> void:
	var animation = [
		ToolkitAnimator.Builder.snap(
			"sequential", target_node, "scale", Vector2.ZERO
		),
		ToolkitAnimator.Builder.snap(
			"sequential", target_node, "modulate:a", 0.0
		),
		ToolkitAnimator.Builder.snap(
			"sequential", target_node, "position", target_node.position - Vector2(100.0, 0.0)
		),
		ToolkitAnimator.Builder.snap(
			"sequential", target_node, "scale", target_node.scale - Vector2(0.1, 0.1)
		),
		ToolkitAnimator.Builder.move(
			"sequential", 0.8, target_node, target_node.position,
			Tween.TRANS_BACK, Tween.EASE_OUT
		),
		ToolkitAnimator.Builder.scale(
			"parallel", 0.8, target_node, Vector2.ONE,
			Tween.TRANS_BACK, Tween.EASE_OUT
		),
		ToolkitAnimator.Builder.fade(
			"parallel", 0.55, target_node, 1.0,
			Tween.TRANS_CUBIC, Tween.EASE_OUT
		),
		ToolkitAnimator.Builder.delay(0.2),
		ToolkitAnimator.Builder.rotate(
			"sequential", 0.35, target_node, 20.0, "clockwise",
			Tween.TRANS_SINE, Tween.EASE_OUT
		),
		ToolkitAnimator.Builder.rotate(
			"sequential", 0.45, target_node, 0.0, "counterclockwise",
			Tween.TRANS_SINE, Tween.EASE_IN_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_entrance")
## Demonstrates dynamic-property presets: nudge and shake.
func play_attention() -> void:
	var animation = [
		ToolkitAnimator.Builder.nudge(
			"sequential",
			target_node,
			"position:x",
			28.0,
			0.16,
			0.24,
			Tween.TRANS_BACK,
			Tween.EASE_OUT,
			Tween.TRANS_SINE,
			Tween.EASE_IN_OUT
		),
		ToolkitAnimator.Builder.shake(
			"sequential",
			0.55,
			"position:x",
			target_node,
			12.0,
			24.0,
			Tween.TRANS_CUBIC,
			Tween.EASE_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_attention")
## Demonstrates wave and fade running concurrently.
func play_wave_and_fade() -> void:
	var animation = [
		ToolkitAnimator.Builder.wave(
			"sequential",
			2.0,
			"position:y",
			target_node,
			1.5,
			18.0,
			0.0,
			Tween.TRANS_SINE,
			Tween.EASE_IN_OUT
		),
		ToolkitAnimator.Builder.fade(
			"parallel", 2.0, target_node, 0.35,
			Tween.TRANS_SINE, Tween.EASE_IN_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_wave_fade")
## Demonstrates instant property changes and timed restoration.
func play_snap_and_hold() -> void:
	var animation = [
		ToolkitAnimator.Builder.snap(
			"sequential", target_node, "scale", Vector2(1.25, 1.25)
		),
		ToolkitAnimator.Builder.hold(
			"sequential",
			target_node,
			"modulate",
			Color(1.0, 0.75, 0.35, 1.0),
			0.65
		),
		ToolkitAnimator.Builder.delay(0.15),
		ToolkitAnimator.Builder.scale(
			"sequential", 0.3, target_node, Vector2.ONE,
			Tween.TRANS_BACK, Tween.EASE_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_snap_hold")
## Demonstrates a custom Curve resource driving a lerp-able property.
func play_custom_curve() -> void:
	var custom_curve := Curve.new()
	custom_curve.add_point(Vector2(0.0, 0.0))
	custom_curve.add_point(Vector2(0.25, 0.08))
	custom_curve.add_point(Vector2(0.7, 0.92))
	custom_curve.add_point(Vector2(1.0, 1.0))
	var animation = [
		ToolkitAnimator.Builder.curve(
			"sequential",
			target_node,
			"position:x",
			target_node.position.x + 180.0,
			1.1,
			custom_curve
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_custom_curve")
## Demonstrates the orbit preset around a point in the scene.
func play_orbit() -> void:
	var animation = [
		ToolkitAnimator.Builder.orbit(
			"sequential",
			2.0,
			target_node,
			target_node.position,
			90.0,
			0.0,
			360.0,
			Tween.TRANS_LINEAR,
			Tween.EASE_IN_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_orbit")
## Demonstrates interpolating a Color property with change_property.
func play_color_transition() -> void:
	var animation = [
		ToolkitAnimator.Builder.change_property(
			"sequential",
			0.8,
			"modulate",
			target_node,
			Color(0.35, 0.75, 1.0, 1.0),
			Tween.TRANS_CUBIC,
			Tween.EASE_IN_OUT
		),
		ToolkitAnimator.Builder.delay(0.25),
		ToolkitAnimator.Builder.change_property(
			"sequential",
			0.8,
			"modulate",
			target_node,
			Color.WHITE,
			Tween.TRANS_CUBIC,
			Tween.EASE_IN_OUT
		)
	]
	ToolkitAnimator.play_animation(animation, 1, "example_color_transition")
