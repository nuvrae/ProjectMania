extends RefCounted

# ============ OVERVIEW =================
## ANIMATION BUILDER:
## The Animation Builder provide a convenient way to generate animation data 
## without having to manually construct the keyframes themselves.
# =======================================

# ========== ANIMATION BUILDERS ================
static func delay(
	duration: float = 0.01,
) -> Dictionary:
	return {
		"type": "delay",
		"params": {
			"duration": duration
		}
	}
static func move(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null, 
	target_position: Vector2 = Vector2.ZERO, 
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "move",
		"params": {
			"target_node": target_node,
			"target_position": target_position,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func slide(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null, 
	distance: float = 0.0,
	direction: Vector2 = Vector2.ZERO, 
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "slide",
		"params": {
			"target_node": target_node,
			"distance": distance,
			"direction": direction,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func nudge(
	type: String = "sequential",
	target_node: Node = null,
	target_property: NodePath = NodePath(),
	target_offset: Variant = null,
	nudge_duration: float = 0.01,
	return_duration: float = 0.01,
	nudge_trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	nudge_ease: Tween.EaseType = Tween.EASE_IN_OUT,
	return_trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	return_ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "nudge",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"target_offset": target_offset,
			"nudge_duration": nudge_duration,
			"return_duration": return_duration,
			"nudge_trans": nudge_trans,
			"nudge_ease": nudge_ease,
			"return_trans": return_trans,
			"return_ease": return_ease,
			"delay": delay
		}
	}
static func scale(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null,
	target_scale: Vector2 = Vector2.ONE,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "scale",
		"params": {
			"target_node": target_node,
			"target_scale": target_scale,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func rotate(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null,
	target_angle: float = 0.0,
	rotation_direction: String = "clockwise",
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "rotate",
		"params": {
			"target_node": target_node,
			"target_angle": target_angle,
			"rotation_direction": rotation_direction,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func fade(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null,
	target_opacity: float = 1.0,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "fade",
		"params": {
			"target_node": target_node,
			"target_opacity": target_opacity,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func orbit(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null,
	center_point: Vector2 = Vector2.ZERO,
	radius: float = 100.0,
	orbit_angle: float = 0.0,
	rotation_speed_deg: float = 360.0,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "orbit",
		"params": {
			"target_node": target_node,
			"center_point": center_point,
			"radius": radius,
			"orbit_angle": orbit_angle,
			"rotation_speed_deg": rotation_speed_deg,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func shake(
	type: String = "sequential",
	duration: float = 0.01,
	target_property: NodePath = NodePath(),
	target_node: Node = null,
	intensity: float = 10.0,
	frequency: float = 20.0,
	decay_trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	decay_ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "shake",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"intensity": intensity,
			"frequency": frequency,
			"duration": duration,
			"decay_trans": decay_trans,
			"decay_ease": decay_ease,
			"delay": delay
		}
	}
static func wave(
	type: String = "sequential",
	duration: float = 0.01,
	target_property: NodePath = NodePath(),
	target_node: Node = null,
	frequency: float = 1.0,
	amplitude: float = 10.0,
	start_phase: float = 0.0,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "wave",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"frequency": frequency,
			"amplitude": amplitude,
			"duration": duration,
			"start_phase": start_phase,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func follow_path(
	type: String = "sequential",
	duration: float = 0.01,
	target_node: Node = null,
	path: Path2D = null,
	start_progress: float = 0.0,
	end_progress: float = 1.0,
	follow_rotation: bool = false,
	wrap_around: bool = false,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "follow_path",
		"params": {
			"target_node": target_node,
			"path": path,
			"start_progress": start_progress,
			"end_progress": end_progress,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"follow_rotation": follow_rotation,
			"wrap_around": wrap_around,
			"delay": delay
		}
	}
static func change_property(
	type: String = "sequential",
	duration: float = 0.01,
	target_property: NodePath = NodePath(),
	target_node: Node = null,
	target_value: Variant = null,
	trans: Tween.TransitionType = Tween.TRANS_LINEAR,
	ease: Tween.EaseType = Tween.EASE_IN_OUT,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "change_property",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"target_value": target_value,
			"duration": duration,
			"trans": trans,
			"ease": ease,
			"delay": delay
		}
	}
static func emit(
	type: String = "sequential",
	target_callable: Callable = Callable(),
	delay: float = 0.0,
) -> Dictionary:
	return {
		"type": type,
		"preset": "emit",
		"params": {
			"target_callable": target_callable,
			"delay": delay
		}
	}
static func snap(
	type: String = "sequential",
	target_node: Node = null,
	target_property: NodePath = NodePath(),
	target_value: Variant = null,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "snap",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"target_value": target_value,
			"delay": delay
		}
	}
static func hold(
	type: String = "sequential",
	target_node: Node = null,
	target_property: NodePath = NodePath(),
	target_value: Variant = null,
	hold_duration: float = 0.01,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "hold",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"target_value": target_value,
			"hold_duration": hold_duration,
			"delay": delay
		}
	}
static func curve(
	type: String = "sequential",
	target_node: Node = null,
	target_property: NodePath = NodePath(),
	target_value: Variant = null,
	duration: float = 0.01,
	custom_curve: Curve = null,
	delay: float = 0.0
) -> Dictionary:
	return {
		"type": type,
		"preset": "curve",
		"params": {
			"target_node": target_node,
			"target_property": target_property,
			"target_value": target_value,
			"duration": duration,
			"custom_curve": custom_curve,
			"delay": delay
		}
	}
# ==============================================
