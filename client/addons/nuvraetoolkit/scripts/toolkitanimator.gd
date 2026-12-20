extends Node

# ========== TABLE OF CONTENTS =============
## 1. OVERVIEW
## 2. USAGE
## 3. REGISTRY
## 4. ACTIVE ANIMATIONS
## 5. BUILDER
## 6. PRESET FUNCTIONS
## 7. ANIMATION PLAYBACK
## 8. HELPERS
# ==========================================

# ========== OVERVIEW ================
## TOOLKIT ANIMATOR:
## - The Animator is an autoload that serves as the Toolkit's centralized animation playback
## manager, designed to simplify animation execution through data-driven definitions,
## eliminating the need for individual systems to manage their own animation logic.
## - It manages animation execution, sequencing, and playback internally.
# ====================================

# ========== USAGE ================
## USAGE:
## - The Animation System supports three ways of defining animations:
##   1. AnimatorData resources
##   2. Raw Arrays containing animation keyframes
##   3. Animation Builder methods
##
## - AnimatorData resources provide a reusable way to store animation
## timelines as Godot resources.
##
## - Raw Arrays allow users to manually construct animation timelines
## using Dictionaries containing the required keyframe properties.
##
## - The Animation Builder provides convenient static methods for
## generating animation keyframes without manually constructing
## their Dictionaries.
##
## - Each Builder method corresponds to a registered animation preset
## and automatically generates a properly structured keyframe Dictionary.
##
## - Builder methods accept the keyframe type and preset parameters
## as arguments, allowing users to customize the generated keyframes.
##
## - Generated keyframes can be assembled into an Array to construct
## a complete animation timeline.
##
## - Animation Builder methods are accessible through:
##   `ToolkitAnimator.Builder`
##
## - All three approaches ultimately produce animation data that can
## be processed by the same Animation System.
##
## EXAMPLE:
## - Creating an animation timeline using the Animation Builder:
##
##   var timeline = [
##       ToolkitAnimator.Builder.wave("sequential", 1.0, "position:x", $ColorRect, 1.0, 100.0)
##   ]
##
##   ToolkitAnimator.play_animation(timeline, "", -1)
##
## - Each animation consists of an Array of keyframes, with every
## keyframe represented by a Dictionary containing the following:
##   - type: Determines how the keyframe is executed.
##   - preset: Determines which registered animation preset is executed.
##   - params: Contains the parameters required by the selected preset.
##
## - The Animation System supports three keyframe types:
##   1. sequential: Executes the keyframe after the previous keyframe finishes.
##   2. parallel: Executes the keyframe alongside the previous keyframe.
##   3. delay: Introduces a pause in the animation timeline.
##
## - A delay keyframe requires a `params` Dictionary but doesn't require
## a preset. Its duration is specified through `params["duration"]`,
## defaulting to `0.0` if the duration parameter isn't provided.
##
## - Delay can also be set directly into the parameters of each keyframe! Allowing
## for more flexibility between sequential and parallel keyframes! This is generally recommended
## if you dont want parallel animations to break.
##
## - Animation presets are resolved through the preset registry.
## Each registered preset defines how its parameters are interpreted
## and how the corresponding animation is executed.
##
## - Target nodes can be specified directly through a keyframe's parameters.
## If no target is provided, the Animation System falls back to the
## `default_target` argument supplied when calling `play_animation()`.
##
## - A target specified directly within a keyframe takes priority over
## the default target.
##
## - Presets that operate independently do not require a target node.
##
## - Target properties are determined through the preset registry.
## Presets with dynamically defined target properties retrieve their
## property path directly from their parameters using `target_property`.
##
## - The Animation System supports indexed property paths through
## `get_indexed()` and `set_indexed()`, allowing properties such as
## `modulate:a` to be accessed and modified.
##
## - Each animation can be assigned a playback ID, allowing individual
## animation instances to be controlled independently.
## If no playback ID is provided, one is generated automatically.
##
## - Explicit playback IDs must be unique among currently active animations.
## Once an animation finishes or is stopped, its playback ID is released.
##
## - The `loops` argument determines how many times an animation timeline
## is executed. A value of `0` or `-1` represents infinite looping.
##
## - Animation playback can be controlled through the following methods:
##   1. stop_animation(): Stops an active animation and releases its ID.
##   2. toggle_playback(): Pauses or resumes an active animation.
##
## - Animation keyframes are duplicated before execution to prevent
## modifications made during playback from affecting the original timeline.
##
## - The Animation System captures the original values of affected
## properties to support restoration between animation iterations.
##
## - When looping is enabled, captured property values are restored
## between iterations so that each iteration begins from the same
## original property state.
##
## IMPORTANT:
## - The `move`, `slide`, and `nudge` presets use relative offsets.
## Their resulting values are calculated from the property's current
## value rather than repeatedly forcing it to its original value.
##
## - The `change_property` preset interpolates toward an explicitly
## specified target value. It is not a relative offset operation.
##
## - The `wave` preset applies a sine-shaped offset to the target property.
## Its `trans` and `ease` parameters affect the progression of the wave's
## phase rather than the resulting sine-wave offset.
##
## - Non-linear transitions and easing modes can accelerate or decelerate
## the oscillation rate throughout playback while preserving the total
## phase displacement of the animation.
##
## - Consequently, the specified frequency represents the average
## oscillation rate when non-linear transitions or easing modes are used.
##
## - The total number of oscillations is determined by multiplying
## frequency by duration. For example, a frequency of 2 Hz and a
## duration of 6 seconds produces 12 complete oscillations.
##
## - The `wave` preset applies its final sine-wave offset without
## independently restoring the target property's original value
## after a single playback.
##
## - Consequently, the final property value depends on the starting
## phase and the total phase displacement of the animation.
##
## - When looping is enabled, the Animation System's property restoration
## mechanism handles restoration between playback iterations.
##
## - The `follow_path` preset requires a valid `Path2D` node and a
## compatible `Node2D` target.
##
## - The `follow_path` preset creates temporary path-following nodes
## during playback and removes them after the animation finishes.
##
## - The path's curve is duplicated before use, preventing modifications
## made during playback from affecting the original curve.
##
## - The `follow_path` preset applies movement incrementally, preserving
## the target node's existing position relative to the path's movement.
##
## - The `follow_path` preset can optionally rotate the target toward
## its movement direction through the `follow_direction` parameter.
##
## - The `wrap_around` parameter determines whether the target wraps
## around the path when reaching its end.
##
## - The `emit` preset operates independently of target nodes and
## property tracking.
##
## - The `snap` preset can't loop infinitely by itself and produces a loop error.
##
## - `snap` automatically snaps a node's property to the specified value with no
## interpolation or tweening.
##
## - When multiple keyframes using the `snap` preset are placed consecutively,
## they must all use the `sequential` type for the snap effect to apply correctly.
##
## - The `hold` preset instantly snaps a property to a specified value and returns instantly to
## its original value after a set amount of duration.
## 
## - The `hold` preset captures the property's original value when its keyframe
## is reached. Meaning external changes are ignored and overwritten when the property is restored.
##
## - The `curve` preset allows users to manipulate an interpolation using a curve resource.
## so naturally it can't take in transition or easing types.
## 
## - `curve` uses lerp() internally, so it only works on lerp-able property types: 
## floats, int, vectors, and colors. Though I generally wouldn't pass an integer.
##
## - Stopping an animation kills its active tween and releases its
## playback ID. It does not automatically restore modified properties.
##
## - Pausing and resuming an animation preserves its current playback
## state rather than restarting the timeline.
##
## RAW ARRAY STRUCTURE:
## - Animations can be defined manually using an Array of Dictionaries,
## without requiring the Animation Builder or an AnimatorData resource.
##
## - Each Dictionary represents an individual keyframe and contains
## the following properties:
##   - type: Determines how the keyframe is executed.
##   - preset: Determines which animation preset is executed.
##   - params: Contains the parameters required by the selected preset.
##
## - The following example demonstrates a basic animation timeline:
##
## var animation = [
##     {
##         "type": "sequential",
##         "preset": "move",
##         "params": {
##             "target_node": $Sprite2D,
##             "target_offset": Vector2(100, 0),
##             "duration": 1.0
##         }
##     },
##     {
##         "type": "parallel",
##         "preset": "rotate",
##         "params": {
##             "target_node": $Sprite2D,
##             "target_rotation": 360.0,
##             "duration": 1.0
##         }
##     },
##     {
##         "type": "delay",
##         "params": {
##             "duration": 0.5
##         }
##     },
##     {
##         "type": "sequential",
##         "preset": "scale",
##         "params": {
##             "target_node": $Sprite2D,
##             "target_scale": Vector2(2, 2),
##             "duration": 0.5
##         }
##     }
## ]
##
## - In this example:
##   1. The sprite moves horizontally.
##   2. The sprite rotates alongside the movement.
##   3. The timeline waits for half a second.
##   4. The sprite scales up after the delay.
##
## - The `type` property determines the execution order and relationship
## between keyframes, while `preset` and `params` determine the animation
## behavior and its configuration.
## 
## BASIC API EXAMPLES:
## - The following examples demonstrate how to use the Animation
## System's playback and animation control methods.
##
## 1. PLAYING AN ANIMATION:
##
## - Animations can be played by passing an AnimatorData resource
## or a raw Array directly into `play_animation()`.
##
## var animation_id = ToolkitAnimator.play_animation(animation)
##
## - An optional default target can also be provided. This target is
## used by keyframes that don't specify their own target node.
##
## var animation_id = ToolkitAnimator.play_animation(
##     animation,
##     "",
##     1,
##     $Sprite2D
## )
##
## 2. ASSIGNING A PLAYBACK ID:
##
## - A custom playback ID can be supplied to identify and control
## a specific animation instance.
##
## var animation_id = ToolkitAnimator.play_animation(
##     animation,
##     "intro_animation"
## )
##
## - Explicit playback IDs must not already be in use by another
## active animation.
##
## 3. LOOPING AN ANIMATION:
##
## - The `loops` argument determines how many times the animation
## timeline should be executed.
##
## - For example, the following animation plays three times:
##
## ToolkitAnimator.play_animation(animation, "", 3)
##
## - Passing `0` or `-1` enables infinite looping:
##
## ToolkitAnimator.play_animation(animation, "", 0)
##
## 4. STOPPING AN ANIMATION:
##
## - An active animation can be stopped using its playback ID.
##
## ToolkitAnimator.stop_animation(animation_id)
##
## - Stopping an animation terminates its active tween and releases
## its playback ID. Modified target properties are not automatically
## restored.
##
## 5. PAUSING AND RESUMING AN ANIMATION:
##
## - The playback state of an animation can be toggled using
## `toggle_playback()`.
##
## - Calling the method on a playing animation pauses it:
##
## ToolkitAnimator.toggle_playback(animation_id)
##
## - Calling it again resumes the animation from its paused state.
##
## - The method returns a String indicating the resulting playback
## state: `"paused"` or `"playing"`.
##
# =================================

# ========== REGISTRY ===============
## The preset registry serves as the central reference for all registered
## animation presets, their associated callable functions, and their target
## property behavior.
var preset_registry: Dictionary = {
	"move": {
		"callable": _preset_move,
		"target_property": "position"
	},
	"slide": {
		"callable": _preset_slide,
		"target_property": "position"
	},
	"nudge": {
		"callable": _preset_nudge,
		"target_property": "dynamic"
	},
	"scale": {
		"callable": _preset_scale,
		"target_property": "scale"
	},
	"rotate": {
		"callable": _preset_rotate,
		"target_property": "rotation_degrees"
	},
	"fade": {
		"callable": _preset_fade,
		"target_property": "modulate:a"
	},
	"orbit": {
		"callable": _preset_orbit,
		"target_property": "position"
	},
	"shake": {
		"callable": _preset_shake,
		"target_property": "dynamic"
	},
	"wave": {
		"callable": _preset_wave,
		"target_property": "dynamic"
	},
	"follow_path": {
		"callable": _preset_follow_path,
		"target_property": "global_position"
	},
	"change_property": {
		"callable": _preset_change_property,
		"target_property": "dynamic"
	},
	"emit": {
		"callable": _preset_emit,
		"target_property": "independent"
	},
	"snap": {
		"callable": _preset_snap,
		"target_property": "dynamic"
	},
	"hold": {
		"callable": _preset_hold,
		"target_property": "dynamic"
	},
	"curve": {
		"callable": _preset_curve,
		"target_property": "dynamic"
	}
}
## The type registry defines the supported animation types and their
## corresponding tween operations
var type_registry: Dictionary = {
	"sequential": func(tween: Tween): return tween.chain,
	"parallel": func(tween: Tween): return tween.parallel,
	"delay": func(tween: Tween): return tween.tween_interval
}
# ==========================================

# ========= ACTIVE ANIMATIONS =============
## Tracks all active animations and their associated playback ID and tween instance
var active_animations: Dictionary = {}
# =========================================

# =========== BUILDER ===============
## The animation builder is used to simplify construction of keyframes.
const Builder = preload("res://addons/nuvraetoolkit/scripts/resources/animationbuilder.gd")
# ===================================

# ========== PRESET FUNCTIONS ============
#region PRESET FUNCTIONS
## PRESET: MOVE
## Moves the target node into a specified position.
## 
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_position: The destination position (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
## 
## (Operation Function)
func _preset_move(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_position", "duration"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Execute the animation
	tween.tween_property(
		params["target_node"], 
		"position", 
		params["target_position"], 
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: SLIDE
## Slides the target node from its original position to a specified distance.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - distance: The positional offset applied to the target node (float).
## - direction: The direction which the node slides out to (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween.
## - ease: The easing mode used by the tween.
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_slide(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["distance", "direction", "duration"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Calculate the positional offset based on the specified direction and distance
	var slide_offset: Vector2 = params["direction"] * params["distance"]
	
	# Execute the animation relative to the node's original position
	tween.tween_property(
		params["target_node"],
		"position",
		slide_offset,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).as_relative().set_delay(params["delay"])
## PRESET: NUDGE
## Temporarily offsets a target property's original value by a specified
## target value, before returning it to its original value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will receive the nudge. (NodePath)
## - target_offset: The offset added to the property's original value to determine the final nudged value.
## - nudge_duration: How long the nudge animation takes.
## - return_duration: How long the return animation takes.
## - nudge_trans: The transition type used for the nudge animation. (Tween.TransitionType)
## - nudge_ease: The easing mode used for the nudge animation. (Tween.EasingType)
## - return_trans: The transition type used for the return animation. (Tween.TransitionType)
## - return_ease: The easing mode used for the return animation. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_nudge(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "target_offset", "nudge_duration", "return_duration",
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"nudge_trans": Tween.TRANS_LINEAR,
		"nudge_ease": Tween.EASE_IN_OUT,
		"return_trans": Tween.TRANS_LINEAR,
		"return_ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the current original value of the specified property before any modifications
	var original_property_value = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property and the target value uses the same value type
	if not typeof(original_property_value) == typeof(params["target_offset"]):
		push_error("[Toolkit]: Whoops! It looks like the specified target value doesn't match " + 
		"the type of the target property. " +
		"Make sure both values use the same type!")
		return
	
	# Create a lambda function that handles both the nudge and return animations
	var do_nudge = func(elapsed_time: float):
		# Track the current value
		var current_value: Variant
		# Calculate the target value reached after applying the nudge offset
		var nudge_target_value = original_property_value + params["target_offset"]
		# Calculate the offset required to return to the original value
		var return_offset = original_property_value - nudge_target_value
		
		# Calculate the elapsed time within the nudge animation, clamped
		# to its specified duration
		var elapsed_nudge = clamp(elapsed_time, 0.0, params["nudge_duration"])
		# Calculate the elapsed time within the return animation, clamped
		# to its specified duration
		var elapsed_return = clamp(elapsed_time - params["nudge_duration"], 0.0, params["return_duration"])
		
		# HANDLE NUDGE
		if elapsed_time <= params["nudge_duration"]:
			current_value = Tween.interpolate_value(
				original_property_value,
				params["target_offset"],
				elapsed_nudge,
				params["nudge_duration"],
				params["nudge_trans"],
				params["nudge_ease"]
			)
		# HANDLE RETURN
		else:
			current_value = Tween.interpolate_value(
				nudge_target_value,
				return_offset,
				elapsed_return,
				params["return_duration"],
				params["return_trans"],
				params["return_ease"]
			)
		
		# Apply the calculated value to the specified target property
		params["target_node"].set_indexed(
			params["target_property"],
			current_value
		)
	
	# Execute the nudge animation
	tween.tween_method(
		do_nudge,
		0.0,
		params["nudge_duration"] + params["return_duration"],
		params["nudge_duration"] + params["return_duration"]
	).set_delay(params["delay"])
## PRESET: SCALE
## Scales the target node towards a specified scale value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_scale: The specified scale (Vector2).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_scale(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_scale", "duration"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Execute the animation
	tween.tween_property(
		params["target_node"],
		"scale",
		params["target_scale"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: ROTATE
## Rotates the target node towards a specified angle.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_angle: The specified rotation angle in degrees (float).
## - rotation_direction: The direction of rotation (clockwise or counterclockwise).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_rotate(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_angle", "rotation_direction",
		"duration"
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Determine the final rotation angle based on the specified rotational direction
	var final_angle: float
	match params["rotation_direction"]:
		"clockwise":
			final_angle = params["target_angle"]
		"counterclockwise":
			final_angle = -params["target_angle"]
		_:
			push_error("[Toolkit]: It appears that an invalid rotation direction was provided! " +
			"The only valid ones are 'clockwise' and 'counterclockwise'! " +
			"Please use either one!")
			return
	
	# Execute the animation
	tween.tween_property(
		params["target_node"],
		"rotation_degrees",
		final_angle,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: FADE
## Gradually fade the target node's opacity into a specified opacity.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_opacity: The specified opacity value (float, 0.0–1.0).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_fade(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_opacity", "duration"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Execute the animation
	tween.tween_property(
		params["target_node"],
		"modulate:a",
		params["target_opacity"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: ORBIT
## Makes the target node revolve around a specified center point.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - center_point: The center position of the orbit (Vector2).
## - radius: The distance between the target node and the orbit center (float).
## - orbit_angle: The initial angle of the orbit in degrees (float).
## - rotation_speed_deg: The angular rotation speed in degrees per second (float).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_orbit(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"center_point", "radius", "orbit_angle",
		"rotation_speed_deg", "duration"
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Calculate the total angular distance the target node will travel based on its rotation speed and animation duration
	var rotation_distance = params["rotation_speed_deg"] * params["duration"]
	
	# Create a lambda function responsible for calculating and updating the target node's position throughout the orbit
	var update_orbit = func(angle_degrees: float):
		# Convert the current orbit angle from degrees into radians
		var angle_radians = deg_to_rad(angle_degrees)
	
		# Calculate the target node's positional offset relative to the orbit's center point
		var orbit_offset = Vector2(
			cos(angle_radians),
			sin(angle_radians)
		) * params["radius"]
	
		# Apply the calculated orbit position to the target node
		params["target_node"].position = params["center_point"] + orbit_offset
	
	# Animate the orbit angle from its initial value to the calculated final angle
	# (This ensures that each loop follows the same orbital path)
	tween.tween_method(
		update_orbit,
		params["orbit_angle"],
		params["orbit_angle"] + rotation_distance,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: SHAKE
## Applies a shaking animation by repeatedly offsetting the target node's target property value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will receive the shaking effect. (NodePath)
## - intensity: The maximum offset applied during the shake (float, int).
## - frequency: How frequent the shake actually happens (float, Hz).
## - duration: The animation duration in seconds.
## - decay_trans: The transition type applied to the decay. (Tween.TransitionType)
## - decay_ease: The ease type applied to the decay. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_shake(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "intensity", "frequency",
		"duration"
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"decay_trans": Tween.TRANS_LINEAR,
		"decay_ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the current original value of the specified property before any modifications
	var original_property_value = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property's value is numeric
	if not original_property_value is float and not original_property_value is int:
		push_error("[Toolkit]: Please ensure that the target property you specified for the shake preset " +
		"contains a numeric value like a float or an integer! As the shake " +
		"operation requires a number to calculate and apply randomized offsets. " +
		"Skipping operation for now.")
		return
	
	# Store the previous shake frequency index to determine when a new shake should occur
	var previous_shake_idx = {"value": -1}
	
	# Store the current decay progress to dynamically adjust the shake intensity
	var decay_progress = {"value": 0.0}
	# NOTE: Dictionaries allow their stored values to be modified inside lambda functions
	
	# Create a lambda function responsible for generating and applying randomized shake offsets
	# at the specified frequency intervals
	var do_shake = func(elapsed_time: float):
		# Calculate the current shake index based on the elapsed playback time
		# and the specified frequency
		var shake_idx = floori(elapsed_time * params["frequency"])
		
		# Calculate the remaining shake intensity based on the decay progress
		var current_intensity: float = lerp(
			params["intensity"],
			0.0,
			decay_progress["value"]
		)
		
		# Compare whether we reached a new shake threshold
		if shake_idx != previous_shake_idx["value"]:
			previous_shake_idx["value"] = shake_idx
			
			# Generate a randomized offset based on the specified shake intensity
			var shake_offset: float = randf_range(-1.0, 1.0) * current_intensity
			
			# Apply the generated randomized shake offsets to the target property
			params["target_node"].set_indexed(
				params["target_property"], 
				original_property_value + shake_offset
			)
	
	# Create another lambda function responsible for updating the shared decay progress
	var do_decay = func(progress):
		decay_progress["value"] = progress
	
	# Animate the decay progress alongside the shake animation using the specified transition and easing
	tween.tween_method(
		do_decay,
		0.0,
		1.0,
		params["duration"]
	).set_trans(params["decay_trans"]).set_ease(params["decay_ease"])
	
	# Animate the shake function alongside the decay animation over the specified duration
	tween.parallel().tween_method(
		do_shake,
		0.0,
		params["duration"],
		params["duration"]
	).set_delay(params["delay"])
## PRESET: WAVE
## Applies a periodic, sine-shaped offset to a specified property of the target node
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The specified property that will receive the sine-shaped offset.
## - frequency: Determines how many oscillation occur per second, measured in hertz. (float)
## - amplitude: Determines the peak value of the sine-shaped offset.
## - start_phase: Defines the initial angular position of the sine wave, measured in degrees.
## - duration: Determines how long the sine wave runs.
## - trans: The transition type used when the wave is being interpolated. (Tween.TransitionType)
## - ease: The easing mode used used when the wave is being interpolated. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_wave(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "frequency", "amplitude", 
		"duration",
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"start_phase": 0.0,
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the current original value of the specified property before any modifications
	var original_property_value = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property's value is numeric
	if not original_property_value is float and not original_property_value is int:
		push_error("[Toolkit]: Please ensure that the target property you specified for the wave preset " +
		"contains a numeric value like a float or an integer! As the wave " +
		"operation requires a number to apply the sine-shaped offset value. " +
		"Skipping operation for now.")
		return
	
	# Define a lambda function that calculates the sine-shaped offset
	# and applies it to the target property
	var do_wave = func(elapsed_time: float):
		# Retrieve the specified starting phase
		var start_phase = deg_to_rad(params["start_phase"])
		# Calculate the maximum oscillation phase based on the animation's duration
		var maximum_phase = start_phase + TAU * params["frequency"] * params["duration"]
		
		# Calculate the total phase change throughout the animation
		var phase_change = maximum_phase - start_phase
		
		# Calculate the current interpolated value of the current phase
		var current_phase = Tween.interpolate_value(
			start_phase, phase_change, elapsed_time, params["duration"], params["trans"], params["ease"]
		)
		
		# Calculate the sine-wave offset using the specified amplitude
		var sine_offset = params["amplitude"] * sin(current_phase)
		
		# Apply the calculated offset to the target property's original value
		params["target_node"].set_indexed(
			params["target_property"], 
			original_property_value + sine_offset
		)
	
	# Animate the sine wave across its full duration
	tween.tween_method(
		do_wave,
		0.0,
		params["duration"],
		params["duration"]
	).set_delay(params["delay"])
## PRESET: FOLLOW PATH
## Moves a target node through a predefined path with a Path2D
## (NOTE: Follow Path does not restore or preserve's target node's original position
## as it only applies positional changes from a PathFollow2D)
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - path: The path that the target node will follow. (Path2D)
## - start_progress: Determines where the target node starts following along the path. (0.0-1.0)
## - end_progress: Determins where the target node stops following along the path. (0.0-1.0)
## - follow_rotation: Determines whether the target node should follow the rotation of the path. (bool)
## - wrap_around: Determines whether reaching the end of the path wraps the
## target node back to its beginning instead of stopping at the endpoint. (bool)
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_follow_path(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"path", "start_progress", "end_progress", 
		"duration",
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"follow_rotation": false,
		"wrap_around": false,
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Ensure that the provided path is a valid path
	if not params["path"] is Path2D:
		push_error("[Toolkit]: Please actually provide a valid path for the follow path preset! " +
		"It only takes in a Path2D node and a Path2D node only! Nothing in betweens.")
		return
	
	# Create an independent copy of the provided path to avoid modifying its original curve
	var path_instance: Path2D = Path2D.new()
	path_instance.curve = params["path"].curve.duplicate()
	
	# Create a PathFollow2D to calculate positions along the duplicated path
	var path_follower = PathFollow2D.new()
	
	# Apply the specified path wrapping behavior
	path_follower.loop = params["wrap_around"]
	
	# Attach the path follower to its corresponding path instance
	path_instance.add_child(path_follower)
	
	# Add the path instance as a sibling of the target node
	# This ensures the path exists within the scene tree for position calculations
	if not params["target_node"] == get_tree().current_scene:
		# Though if the target node is the scene root, simply add the path instance as a child
		params["target_node"].add_sibling(path_instance)
	else:
		params["target_node"].add_child(path_instance)
	
	# Match the temporary path's global transform to the original path
	# without this there might be some unwanted transform!
	path_instance.global_transform = params["path"].global_transform
	
	# Normalize the specified starting and ending progress
	var start_progress: float = clampf(params["start_progress"], 0.0, 1.0)
	var end_progress: float = clampf(params["end_progress"], 0.0, 1.0)
	
	# Initialize the instance at the specified starting position along the path
	path_follower.progress_ratio = start_progress
	
	# Create a variable that track's the path's previous position
	var path_previous_pos: Dictionary = {"value": path_follower.global_position}
	
	# Create a custom lambda function that applies the positional change of the path follower
	# without the target node snapping to the path's actual position.
	var follow_path = func(progress: float):
		# Update the progress ratio of the path follower
		path_follower.progress_ratio = progress
		
		# Calculate the change in position of the path follower
		var positional_change: Vector2 = path_follower.global_position - path_previous_pos["value"]
		
		# Apply the positional change to the target node
		params["target_node"].global_position += positional_change
		# Apply the path's follower rotation to the target node too if requested
		# (Why don't we calculate the rotational change instead? It's intentional for predictability!)
		if params["follow_rotation"]:
			params["target_node"].rotation_degrees = path_follower.rotation_degrees
		
		# Store the path follower's current position for the next positional update
		path_previous_pos["value"] = path_follower.global_position
	
	# Animate the path follower's progress over time, allowing its positional changes
	# to be continuously transferred to the target node.
	tween.tween_method(
		follow_path, 
		start_progress,
		end_progress,
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"])
	
	# Reset the previous position tracker to the path's current starting position
	# This prevents the next loop from calculating its movement using the
	# previous loop's final position, avoiding unwanted positional offsets.
	tween.tween_callback(
		func():
			path_previous_pos = {"value": path_follower.global_position}
	).set_delay(params["delay"])
	
	# Automatically remove the temporary path instance once the animation finishes
	await tween.finished
	path_instance.queue_free()
## PRESET: CHANGE PROPERTY
## Gradually change the target node's specific property's value into a specified value.
##
## PARAMETERS:
## - target_node: The node that will be animated.
## - target_property: The property that will be modified (NodePath).
## - target_value: The target value (Variant).
## - duration: The animation duration in seconds.
## - trans: The transition type used by the tween. (Tween.TransitionType)
## - ease: The easing mode used by the tween. (Tween.EasingType)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_change_property(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = [
		"target_property", "target_value",
		"duration"
	]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {
		"trans": Tween.TRANS_LINEAR,
		"ease": Tween.EASE_IN_OUT,
		"delay": 0.0
	}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Execute the animation relative to the property's original value
	# (This ensures that each loop starts from the original property value)
	tween.tween_property(
		params["target_node"],
		params["target_property"],
		params["target_value"],
		params["duration"]
	).set_trans(params["trans"]).set_ease(params["ease"]).set_delay(params["delay"])
## PRESET: EMIT
## Executes a specified callable when the animation timeline reaches this event.
##
## PARAMETERS:
## - target_callable: The callable to be executed.
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_emit(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_callable"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {"delay": 0.0}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Schedule the execution of the specified callable in the animation timeline
	tween.tween_callback(
		params["target_callable"]
	).set_delay(params["delay"])
## PRESET: SNAP
## Snaps the target node's target property into the specified value.
##
## PARAMETERS:
## - target_node: The node that has the target property.
## - target_property: The property to snap to the specified value to.
## - target_value: The specified value for the snap.
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_snap(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_property", "target_value"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {"delay": 0.0}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Snap the target property to the specified value
	tween.tween_callback(
		func():
			params["target_node"].set_indexed(
				params["target_property"],
				params["target_value"]
		)
	).set_delay(params["delay"])
## PRESET: SNAP
## Instantly snaps a target property to a specified value and holds it there for a
## specified amount of duration before returning instantly to its original value.
##
## PARAMETERS:
## - target_node: The node that has the target property.
## - target_property: The target property that will snap to the specified value before returning.
## - target_value: The specified value to snap and hold.
## - hold_duration: How long the property stays to the target value before returning to its original value.
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_hold(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_property", "target_value", "hold_duration"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {"delay": 0.0}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the original value of the specified property before any modifications
	var original_property_value = params["target_node"].get_indexed(params["target_property"])
	
	# Create a lambda function that handles the snap, holding, and return
	var do_hold = func(elapsed_time: float):
		# If the current elapsed time is below the hold duration, snap and hold to the target value
		if elapsed_time < params["hold_duration"]:
			params["target_node"].set_indexed(
				params["target_property"],
				params["target_value"]
			)
		# Otherwise return to the original value
		else:
			params["target_node"].set_indexed(
				params["target_property"],
				original_property_value
			)
	
	# Execute the hold
	tween.tween_method(
		do_hold,
		0.0,
		params["hold_duration"],
		params["hold_duration"]
	).set_delay(params["delay"])
## PRESET: CURVE
## Interpolates a node's property towards a specified target value using a
## custom interpolation curve.
## (NOTE: THIS PRESET DOES NOT USE BUILT-IN TRANSITION OR EASING TYPES)
##
## PARAMETERS:
## - target_node: The node that has the target property.
## - target_property: The property to be interpolated.
## - target_value: The value to interpolate towards.
## - duration: How long the interpolation takes.
## - custom_curve: The custom curve resource used to control the interpolation. (Curve)
## - delay: The time in seconds to wait before executing this keyframe.
##
## (Operation Function)
func _preset_curve(tween: Tween, params: Dictionary):
	# Define the parameters required for the animation to execute
	var required_parameters = ["target_property", "target_value", "duration", "custom_curve"]
	# Define optional parameters and their default values when not specified
	var optional_parameters = {"delay": 0.0}
	
	# Validate that all required parameters have been provided
	for parameter in required_parameters:
		if parameter not in params:
			push_error(("[Toolkit]: It appears that a required parameter is missing! " +
			"Please check if you've defined '%s' correctly!")
			% parameter)
			return
	# Assign default values to optional parameters that haven't been specified
	for parameter in optional_parameters:
		if parameter not in params:
			params[parameter] = optional_parameters[parameter]
	
	# Retrieve the original value of the specified property before any modifications
	var original_property_value = params["target_node"].get_indexed(params["target_property"])
	
	# Ensure that the target property is lerp-able
	if not typeof(original_property_value) in [
		TYPE_FLOAT, TYPE_INT, TYPE_VECTOR2, TYPE_VECTOR2I,
		TYPE_VECTOR3, TYPE_VECTOR3I, TYPE_COLOR,
	]:
		push_error("[Toolkit]: The curve preset requires a property that can be lerped with lerp()! " + 
		"This includes: floats, integers, vectors, and colors. " + 
		"Please make sure that the property you're trying to interpolate " +
		"matches those value types!")
		return
	
	# Ensure that the supplied curve is actually valid
	if params["custom_curve"] == null or not is_instance_valid(params["custom_curve"]):
		push_error("[Toolkit]: Please supply a valid curve resource to the curve preset! " + 
		"Skipping operation for now.")
		return
	
	# Create a lambda function that interpolates the target property over to the specified target value
	# using the supplied custom interpolation curve.
	var do_curve = func(elapsed_time: float):
		# Turn the elapsed time into a normalized value (0.0-1.0)
		var normalized_time = elapsed_time / params["duration"]
		# Sample the custom curve to determine the interpolation progress
		var curve_progress = params["custom_curve"].sample_baked(normalized_time)
		# Interpolate the target property using the calculated curve progress
		params["target_node"].set_indexed(
			params["target_property"],
			lerp(original_property_value, params["target_value"], curve_progress)
		)
	
	# Execute the interpolation
	tween.tween_method(
		do_curve,
		0.0,
		params["duration"],
		params["duration"]
	).set_delay(params["delay"])
#endregion
# ========================================

# ========== FUNCTIONS ===============
#region ANIMATION PLAYBACK
## ANIMATION PLAYBACK:
## Serves as the primary execution layer for animations, responsible for 
## managing the system's execution order.
## It accepts either an AnimatorData resource or a raw array defining
## the animation timeline.
## (Main Function)
func play_animation(
	animation: Variant, # The animation to be executed (AnimatorData or raw array)
	loops: int = 1, # The number of times the animation should be played
	playback_id: String = "", # The unique identifier assigned to the animation for playback tracking and management
	default_target: Variant = null, # The fallback target when a target node isn't specified
):
	# Check if the specified playback ID is valid
	if not _is_playback_id_valid(playback_id):
		return
	
	# Resolve the animation timeline based on the provided data type
	var timeline: Variant
	if animation is Array:
		timeline = animation
	elif animation is AnimatorData:
		timeline = animation.timeline
	
	# Check whether the received animation is a valid animation timeline
	if not _is_animation_valid(timeline, playback_id):
		return
	
	# Generate a new playback ID if it isn't specified, otherwise just use the provided one
	playback_id = playback_id if not playback_id.is_empty() else _generate_playback_id()
	
	# Create a new tween instance that'll be responsible for executing the animation
	var tween = create_tween()
	
	# Store the original property values for animation restoration
	var original_states: Dictionary = {}
	
	# Apply looping if specified
	_apply_loops(tween, loops, playback_id)
	# Register the animation as active, assigning it with its 
	# corresponding playback ID and tween instance
	active_animations[playback_id] = {"tween": tween,}
	
	# Execute the animation by processing each keyframe in the animation timeline
	# and applying their corresponding animation instruction
	for keyframe_idx in range( timeline.size() ):
		# Retrieve the current keyframe's data from the animation timeline
		var keyframe: Dictionary = timeline[keyframe_idx]
		
		# Create an independent copy of the keyframe for execution
		# This allows the system to inject or modify runtime values, such as the resolved target node,
		# without affecting the original animation data
		var execution_keyframe = keyframe.duplicate(true) as Dictionary
		
		# Extract the keyframe's execution properties
		var type: String = execution_keyframe.get("type", "")
		var preset: String = execution_keyframe.get("preset", "")
		var params: Dictionary = execution_keyframe.get("params", {})
		
		# Select the appropriate tween method based on the keyframe's execution type
		var tween_method = type_registry[type].call(tween)
		
		# Handle delay keyframes separately, as they don't require preset execution
		if type == "delay":
			# Append a time interval to the tween, defaulting to zero if no duration is specified
			tween_method.call(params.get("duration", 0.0))
			# Skip further processing and move on to the next keyframe
			continue
		
		# Resolve the keyframe's target node
		var target_node = _get_resolved_target_node(
			keyframe_idx, playback_id, execution_keyframe, default_target)
		
		# Ensure a target node was resolved, unless the preset operates independently
		if target_node == null and not preset_registry[preset]["target_property"] == "independent":
			# Skip further processing and move on to the next keyframe
			continue
		
		# Assign the resolved target node to the keyframe's execution parameters
		params["target_node"] = target_node
		
		# Retrive the callable function registered for the specified preset
		var preset_callable = preset_registry[preset]["callable"]
		
		# Capture the original value of the target node's property before the preset modifies it
		var original_property_state: Variant = _get_original_property_value(
			keyframe_idx, playback_id, params, preset)
		
		# If it failed to capture anything, skip further execution and move on to the next keyframe
		if original_property_state.is_empty():
			continue
		
		# Preserve the target node's original property state (Except for presets
		# that's independent and doesn't require a target node/property to execute)
		if not preset_registry[preset]["target_property"] == "independent":
			# Initialize the target node's original property state registry if it
			# hasn't been registered yet 
			if not original_states.has(target_node):
				original_states[target_node] = {}
				
			# Store the original property state for restoration between loops
			# IF it hasn't been captured yet
			if not original_states[target_node].has(
				original_property_state["target_property"]
			):
				original_states[target_node][original_property_state["target_property"]] = (
					original_property_state["original_value"])
		
		# Execute the preset operation using the selected tween method and its parameters
		preset_callable.call(tween_method.call(), params)
	
	# Define a lambda function that restores the captured original property values
	# of each target node when an animation loop finishes
	var restore_state: Callable = func():
		for target_node in original_states.keys():
			for target_property in original_states[target_node]:
				# Restore the target node's original property value
				target_node.set_indexed(
					target_property,
					original_states[target_node][target_property]
				)
	
	# Call the restoration function to ensure the next loop starts from the animation's initial state
	if loops != 1 and loops != 0:
		tween.tween_callback(restore_state)
	
	# Wait for the animation to finish before triggering the animation's cleanup process
	await tween.finished
	active_animations.erase(playback_id)
## ANIMATION PLAYBACK:
## Stops an active animation by killing its associated tween instance
## (NOTE: STOPPING AN ANIMATION DOESN'T RESET ITS TARGET'S PROPERTIES
## TO THEIR ORIGINAL VALUES OR RESTART THE ANIMATION FROM THE BEGINNING!)
## (Operation Function)
func stop_animation(
	playback_id: String # The identifier used to identify the exact animation to stop
):
	# Verify that the requested playback ID exists in the active animations
	if not active_animations.has(playback_id):
		push_error(("[Toolkit]: The animation you're trying to stop with the playback ID '%s' " +
			"doesn't appear to exist! It may have already finished playing, been stopped, " +
			"or was never started in the first place. " +
			"Please double-check the playback ID and try again!")
		% playback_id)
		return
	
	# Immediately terminate the tween associated with the requested playback ID
	active_animations[playback_id]["tween"].kill()
	# Emit the finished signal to force trigger the animation's cleanup process
	active_animations[playback_id]["tween"].finished.emit()
## ANIMATION PLAYBACK:
## Toggles the playback of an active animation.
## (Returns the resulting playback state: "playing" or "paused")
## (Operation Function)
func toggle_playback(
	playback_id: String # The identifier used to identify the exact animation to stop
) -> Variant:
	# Verify that the requested playback ID exists in the active animations
	if not active_animations.has(playback_id):
		push_error(("[Toolkit]: The animation you're trying to toggle with the playback ID '%s' " +
			"doesn't appear to exist or is no longer active! " +
			"It may have already finished playing, been stopped, or was never started in the first place. " +
			"Please double-check the playback ID and try again!")
		% playback_id)
		return null
	
	# Create a variable that tracks the animation's playback state
	var playback_state: String
	
	# Toggling the playback state of the animation
	if active_animations[playback_id]["tween"].is_running():
		# Pause the animation if its tween is currently running
		active_animations[playback_id]["tween"].pause()
		playback_state = "paused"
	else:
		# Resume the animation if its tween is currently paused
		active_animations[playback_id]["tween"].play()
		playback_state = "playing"
	
	# Return the updated playback state of the animation
	return playback_state
#endregion
# ====================================

# =========== HELPERS ==============
#region HELPERS
## HELPERS -> ANIMATION PLAYBACK:
## Checks whether a playback ID already exists
## (Helper Function)
func _is_playback_id_valid(playback_id: String) -> bool:
	if not playback_id.is_empty() and active_animations.has(playback_id):
		push_error(("[Toolkit]: The playback ID '%s' is already assigned to another animation! " +
		"Please choose a different one!") % playback_id)
		return false # Inform about the failed validation
	
	# Confirm that the playback ID is valid
	return true
## HELPERS -> ANIMATION PLAYBACK:
## Checks whether an animation represents a valid animation timeline
## (Core Function)
func _is_animation_valid(
	timeline: Variant, # The animation timeline to be validated
	playback_id: String # The unique identifier associated with the animation (Used for debugging in this function)
) -> bool:
	# Ensure that the animation timeline is actually an array
	if not timeline is Array:
		push_error(("[Toolkit]: STOP RIGHT THERE!! The timeline you provided for animation '%s' " +
		"doesn't appear to be valid! It should be an array containing a collection of dictionaries. " +
		"Please double-check the format and try again!")
		% playback_id)
		return false
	
	# Ensure the animation timeline contains at least one keyframe
	if timeline.is_empty():
		push_error(("[Toolkit]: The animation you provided with the playback ID '%s' doesn't seem to contain anything! " +
		"Please provide a valid animation!") % playback_id)
		return false # Inform about the failed validation
	
	# Iterate through each keyframe to validate its structure and contents
	for keyframe_idx in range(timeline.size()):
		# Retrieve the keyframe data using its corresponding index
		var keyframe = timeline[keyframe_idx]
		
		# Ensure the keyframe follows the expected Dictionary structure
		if not keyframe is Dictionary:
			push_error(("[Toolkit]: Keyframe %s inside the animation you provided with the playback ID '%s' " +
			"doesn't appear to be a dictionary! Please follow the correct format for keyframes!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the keyframe contains the required animation data
		if keyframe.is_empty():
			push_error(("[Toolkit]: Keyframe %s inside the animation you provided with the playback ID '%s' " +
			"appears to be empty! Please follow the correct format for keyframes!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Retrieve the required keyframe properties for validation
		var type = keyframe.get("type", null)
		var preset = keyframe.get("preset", null)
		var params = keyframe.get("params", null)
		
		# Ensure the keyframe defines its animation type
		if type == null:
			push_error(("[Toolkit]: Keyframe %s inside the animation you provided with the playback ID '%s' " +
			"appears to be missing the 'type' value. Please follow the correct format for keyframes!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the animation type actually defines a supported type
		elif type not in type_registry.keys():
			push_error(("[Toolkit]: The animation type specified in keyframe %s for playback ID '%s' is unsupported. " +
			"Please check for any typos and ensure that the animation type matches one of the supported types!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Validate the preset requirement, allowing delay keyframes to omit it
		if preset == null:
			# Check whether the keyframe represents a delay operation
			if not type == "delay":
				push_error(("[Toolkit]: Keyframe %s inside the animation you provided with the playback ID '%s' " +
				"doesn't seem to contain a 'preset' value. Please follow the correct format for keyframes!")
				% [keyframe_idx, playback_id])
				return false # Inform about the failed validation
		
		# Ensure the preset value is actually a valid preset
		elif preset not in preset_registry.keys():
			push_error(("[Toolkit]: The preset type specified in keyframe %s for playback ID '%s' isn't valid. " +
			"Please check for any typos and use a valid preset type!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the keyframe defines its required animation parameters
		if params == null:
			push_error(("[Toolkit]: Keyframe %s inside the animation you provided with the playback ID '%s' " +
			"doesn't seem to contain the required animation parameters. 
			Please follow the correct format for keyframes!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
		
		# Ensure the provided animation parameters follow the expected Dictionary structure
		elif not params is Dictionary:
			push_error(("[Toolkit]: The provided animation parameters inside keyframe %s within the animation '%s' " +
			"doesn't appear to be a dictionary. Please follow the correct format for keyframes!")
			% [keyframe_idx, playback_id])
			return false # Inform about the failed validation
	
	# Confirm that the animation is valid
	return true
## HELPERS -> ANIMATION PLAYBACK:
## Generates a unique playback animation identifier
## (Core Function)
func _generate_playback_id() -> String:
	# Generate a random playback ID that is not already in use
	var playback_id: int = randi()
	while active_animations.has( str(playback_id) ):
		playback_id = randi()
	
	# Return the generated playback ID
	return str(playback_id)
## HELPERS -> ANIMATION PLAYBACK:
## Applies a specified amount of loops to a tween instance
## (Core Function)
func _apply_loops(
	tween: Tween, # The tween instance to apply the loops to
	loops: int, # The specified amount of loops
	playback_id: String # The unique identifier associated with the animation (Used for debugging in this function)
):
	# Apply the specified number of animation loops
	# If the specified number is in the negatives, loop infinitely
	if loops < 0:
		tween.set_loops()
	elif loops == 0:
		push_warning(("[Toolkit]: You requested zero animation loops for an animation with the playback ID '%s'. " +
		"That's not quite how this works! " +
		"Please specify a positive number for a set number of loops, " +
		"or a negative number for infinite looping. " +
		"For now, the animation will fall back to normal playback.")
		% playback_id)
	else:
		tween.set_loops(loops)
## HELPERS -> ANIMATION PLAYBACK:
## Resolves the target node from a keyframe, using the default target as a fallback when necessary.
## (Core Function)
func _get_resolved_target_node(
	keyframe_idx: int, # The index of the keyframe being processed (Used for debugging in this function)
	playback_id: String, # The playback ID of the animation containing the keyframe (Used for debugging in this function)
	keyframe: Dictionary, # The keyframe's data containing its defined parameters
	default_target: Variant, # Fallback target node to use if the keyframe doesn't specify a target
) -> Variant:
	# Initialize an empty reference for the resolved target node
	var resolved_target: Variant
	
	# Exit early for presets that doesn't require a target node to execute
	if preset_registry[keyframe["preset"]]["target_property"] == "independent":
		return null
	
	# Check whether the keyframe parameters specified a target node
	if keyframe["params"].get("target_node") == null:
		# Fall back to the provided default target if none was specified
		if default_target == null:
			# Abort resolution if neither a keyframe target nor a default target is available
			push_error(("[Toolkit]: Failed to retrive the target node! It looks like you forgot to assign it! " +
			"Keyframe %s doesn't specify a target, and no default target was provided " +
			"for the animation with playback ID '%s'. " +
			"Please assign a target node and try again. " +
			"Aborting animation playback.")
			% [keyframe_idx, playback_id])
			return null
		
		# Assign the default target as the resolved target node
		resolved_target = default_target
	
	# Otherwise, use the target node specified in the keyframe parameters
	else:
		# Ensure the specified target node isn't null before proceeding
		if keyframe["params"]["target_node"] == null:
			push_error(("[Toolkit]: Looks like we couldn't find a suitable target node to work with in keyframe %s " +
			"within the animation with playback ID '%s'. Please actually assign a target node!")
			% [keyframe_idx, playback_id])
			return null
		
		# Assign the specified target node as the resolved target
		resolved_target = keyframe["params"]["target_node"]
	
	# Ensure that the resolved node is valid 
	if not resolved_target is Node or not is_instance_valid(resolved_target):
		push_error(("[Toolkit]: The target node specified in keyframe %s within the animation with playback ID '%s' " +
			"doesn't appear to be valid! Please assign a valid target node and try again!")
			% [keyframe_idx, playback_id])
		return null
	
	# Return the resolved target node
	return resolved_target
## HELPERS -> ANIMATION PLAYBACK:
## Captures the original value of a property a preset targets before any modifications
## (Core Function)
func _get_original_property_value(
	keyframe_idx: int, # The index of the keyframe being processed (Used for debugging in this function)
	playback_id: String, # The playback ID of the animation containing the keyframe (Used for debugging in this function)
	params: Dictionary, # The keyframe's parameters
	preset: String # The specified preset operation
) -> Dictionary:
	# Handle presets with dynamically specified target properties
	if preset_registry[preset]["target_property"] == "dynamic":
		# Get the target property directly inside the keyframe's parameters
		var target_property = params.get("target_property", null)
		
		# Ensure that there's a defined target property
		if target_property == null:
			push_error(("[Toolkit]: There's a missing target property in keyframe %s using the preset '%s' " +
				"within the animation with the playback ID '%s'! " +
				"The preset requires a target property to determine which node property to animate. " +
				"Please assign a valid target property and try again!")
			% [keyframe_idx, preset, playback_id])
			return {}
		
		# Retrieve and capture the target property's original value
		var original_property_value: Variant = params["target_node"].get_indexed(target_property)
		
		# Ensure that the target node actually has the specified target property
		if original_property_value == null:
			push_error(("[Toolkit]: The specified target property '%s' in keyframe %s using the preset '%s' " +
				"within the animation with playback ID '%s' doesn't exist on the target node! " +
				"Please check the property name and ensure it belongs to the specified node.")
			% [target_property, keyframe_idx, preset, playback_id])
			return {}
		
		# Retrieve and return the captured original value
		return {
			"target_property": target_property,
			"original_value": original_property_value
		}
	
	# Handle presets that operate independently of a target property and doesn't modify anything
	elif preset_registry[preset]["target_property"] == "independent":
		return {
			"I'M STILL INDEPENDENT MOTHERFUCKERS!! AOICHXOZHCA": "YOU CANT STOP ME. HAHAHUCHZOU"
		}
	
	# Otherwise for the other presets use the defined target property in the preset registry
	# And retrieve its original value before returning it
	return {
		"target_property": preset_registry[preset]["target_property"],
		"original_value": params["target_node"].get_indexed(preset_registry[preset]["target_property"])
	}
#endregion
# ====================================

# ========== UTILITIES ===============
## UTILITIES:
## Checks whether a specific animation ID is current active
## (Utility Function)
func is_animation_active(playback_id: String):
	if active_animations.has(playback_id):
		return true
	return false
# ====================================
