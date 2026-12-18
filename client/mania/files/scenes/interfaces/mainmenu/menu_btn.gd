extends Button

# =========== FUNCTIONS ===============
# CUSTOM FUNCTIONS:
#region ANIMATIONS
## ANIMATIONS:
## Plays a hover animation
## (Signal Function)
func _on_hover():
	# Define the hover animation
	var hover_animation: Array = [
		ToolkitAnimator.Builder.change_property("sequential", 0.2, "offset_transform_scale", 
		self, Vector2(1.1, 1.1), Tween.TRANS_QUAD, Tween.EASE_OUT)
	]
	# Play the hover animation
	ToolkitAnimator.play_animation(hover_animation, 1, "mainmenu_%s_hover" % name.to_lower())
## ANIMATIONS:
## Play a unhover aniamtion
## (Signal Function)
func _on_unhover():
	# Define the hover animation
	var hover_animation: Array = [
		ToolkitAnimator.Builder.change_property("sequential", 0.2, "offset_transform_scale", 
		self, Vector2.ONE, Tween.TRANS_QUAD, Tween.EASE_OUT)
	]
	# Play the hover animation
	ToolkitAnimator.play_animation(hover_animation, 1, "mainmenu_%s_unhover" % name.to_lower())
#endregion
# =====================================
