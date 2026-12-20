extends Control

# ======== TRANSITION REGISTRY ============
## Stores the callable functions for each registered screen transition
var transition_registry: Dictionary = {
	"enter_hub": _transition_enter_hub,
	"enter_mainmenu": _transition_enter_mainmenu,
	"enter_mapselect": _transition_enter_mapselect,
	"exit_mapselect": _transition_exit_mapselect
}
# =========================================

# ========== NODE REGISTRY ===========
## Stores references to the nodes required by the transition system
var node_registry: Dictionary = {}
# ====================================

# =========== TRANSITIONS ================
#region TRANSITIONS
## TRANSITIONS:
## The introductory entrance animation that plays at the start of each game session
## (Operation Function)
func _transition_enter_hub():
	# Ensure that this transition only happens at the start of the game
	if not ManiaCore.current_hub_screen == "":
		return
	
	# Update the screen tracker
	ManiaCore.current_hub_screen = "titlescreen"
	
	# Create a dedicated transition overlay that sits on top of everything
	var transition_overlay = ColorRect.new()
	transition_overlay.z_index = 4096
	add_child(transition_overlay)
	
	# Ensure that the transition overlay covers and conceals the entire scene
	transition_overlay.color = Color.BLACK
	transition_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Retrieve the reference to the ManiaHub scene
	var maniahub = node_registry["maniahub"]
	
	# Set the initial atmosphere before the actual introductory animation plays
	maniahub.scale = Vector2(1.3, 1.3)
	maniahub.rotation_degrees = 3.0
	
	# Define the introductory entrance animation
	var intro_animation: Array = [
		ToolkitAnimator.Builder.delay(0.35),
		ToolkitAnimator.Builder.scale(
			"sequential", 2.4, maniahub, Vector2.ONE, Tween.TRANS_QUINT, Tween.EASE_OUT),
		ToolkitAnimator.Builder.fade(
			"parallel", 2.0, transition_overlay, 0.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT),
		ToolkitAnimator.Builder.rotate(
			"parallel", 2.0, maniahub, 0.0, "clockwise", Tween.TRANS_QUART, Tween.EASE_OUT),
	]
	
	# And then play the animation
	await ToolkitAnimator.play_animation(intro_animation, 1, "transition_enter_hub")
	
	# After the animation plays remove the transition overlay entirely
	transition_overlay.queue_free()
## TRANSITIONS:
## The player switches to the main menu, transtioning from the game's title screen
## (Operation Function)
func _transition_enter_mainmenu():
	# Ensure that this transition only happens when the player is at the title screen
	if not ManiaCore.current_hub_screen == "titlescreen":
		return
	
	# Update the screen tracker
	ManiaCore.current_hub_screen = "mainmenu"
	
	# Retrieve the nodes required for the transition
	var music_visualizer = node_registry["musicvisualizer"].logo
	var titlescreen = node_registry["titlescreen"]
	var mainmenu = node_registry["mainmenu"]
	var navigation_bar = node_registry["navigationbar"].navigation_bar
	
	# Calculate the horizontal distance required to position the music visualizer
	# at 20% of the screen size after the slide animation completes
	var visualizer_slide_distance = abs(
		get_viewport().get_visible_rect().size.x * 0.20 - music_visualizer.position.x)
	
	# Define the animations required to complete the transition
	var visualizer_slide: Array = [
		# Sliding aside and scaling the music visualizer a little
		ToolkitAnimator.Builder.slide("sequential", 1.0, music_visualizer, visualizer_slide_distance,
		Vector2.LEFT, Tween.TRANS_BACK, Tween.EASE_OUT),
		ToolkitAnimator.Builder.scale("parallel", 1.0, music_visualizer, Vector2(1.1, 1.1), 
		Tween.TRANS_BACK, Tween.EASE_OUT),
	]
	var titlescreen_fade: Array = [
		# Fading out the title screen
		ToolkitAnimator.Builder.fade("parallel", 0.5, titlescreen, 0.0, 
		Tween.TRANS_SINE, Tween.EASE_OUT),
	]
	var mainmenu_entrance: Array = [
		# Sliding in the main contents and buttons of the main menu one by one
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		mainmenu.game_name, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.5), # GAME NAME
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		mainmenu.play_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.6), # PLAY BUTTON,
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		mainmenu.skins_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.7), # SKINS BUTTON,
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		mainmenu.import_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.8), # IMPORT BUTTON,
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		mainmenu.exit_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.9) # EXIT BUTTON,
	]
	var navigation_slide: Array = [
		# Sliding in the navigation bar
		ToolkitAnimator.Builder.move("parallel", 0.8, navigation_bar, 
		Vector2.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT, 0.5)
	]
	
	# And then play the animation chronologically
	await ToolkitAnimator.play_animation(
		visualizer_slide + titlescreen_fade + mainmenu_entrance + navigation_slide,
		1, "transition_enter_mainmenu"
	)
## TRANSITIONS:
## The player switches to the map select screen, transtioning from the main menu
## (Operation Function)
func _transition_enter_mapselect():
	# Ensure that this transition only happens when the player is at the main menu
	if not ManiaCore.current_hub_screen == "mainmenu":
		return
	
	# Before proceeding, check if the exit equivalent of this 
	# transition is playing, if so then stop it and override it
	if ToolkitAnimator.is_animation_active("transition_exit_mapselect"):
		ToolkitAnimator.stop_animation("transition_exit_mapselect")
	
	# Update the screen tracker
	ManiaCore.current_hub_screen = "mapselect"
	
	# Retrieve the nodes required for the transition
	var mainmenu = node_registry["mainmenu"]
	var music_visualizer = node_registry["musicvisualizer"]
	var mapselect = node_registry["mapselect"]
	
	# Retrieve the value of the player's gui scale setting
	var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
	# Retrieve the current screen size of the player to 
	# ensure the main menu will slide out fully off screen
	var offscreen_position = -get_viewport().get_visible_rect().size.x / gui_scale
	
	# Define the animations required to complete the transition
	var mainmenu_slide_out: Array = [
		ToolkitAnimator.Builder.move("sequential", 1.0, mainmenu, 
		Vector2(offscreen_position, mainmenu.position.y), Tween.TRANS_QUAD, Tween.EASE_OUT),
		ToolkitAnimator.Builder.move("parallel", 1.0, music_visualizer, 
		Vector2(offscreen_position, music_visualizer.position.y), Tween.TRANS_QUAD, Tween.EASE_OUT),
	]
	var mapselect_slide_in: Array = [
		ToolkitAnimator.Builder.move("parallel", 1.0, mapselect, 
		Vector2.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT),
	]
	
	# And then play the animation chronologically
	await ToolkitAnimator.play_animation(
		mainmenu_slide_out + mapselect_slide_in,
		1, "transition_enter_mapselect"
	)
## TRANSITIONS:
## The player switches to the main menu, transtioning from the map select screen
## (Operation Function)
func _transition_exit_mapselect():
	# Ensure that this transition only happens when the player is at the map select screen
	if not ManiaCore.current_hub_screen == "mapselect":
		return
	
	# Before proceeding, check if the enter equivalent of this 
	# transition is playing, if so then stop it and override it
	if ToolkitAnimator.is_animation_active("transition_enter_mapselect"):
		ToolkitAnimator.stop_animation("transition_enter_mapselect")
	
	# Update the screen tracker
	ManiaCore.current_hub_screen = "mainmenu"
	
	# Retrieve the nodes required for the transition
	var mainmenu = node_registry["mainmenu"]
	var music_visualizer = node_registry["musicvisualizer"]
	var mapselect = node_registry["mapselect"]
	
	# Retrieve the value of the player's gui scale setting
	var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
	# Retrieve the current screen size of the player to 
	# ensure the map select screen will slide out fully off screen
	var offscreen_position = get_viewport().get_visible_rect().size.x / gui_scale
	
	# Define the animations required to complete the transition
	var mainmenu_slide_in: Array = [
		ToolkitAnimator.Builder.move("sequential", 1.0, mainmenu, 
		Vector2.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT),
		ToolkitAnimator.Builder.move("parallel", 1.0, music_visualizer, 
		Vector2.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT),
	]
	var mapselect_slide_out: Array = [
		ToolkitAnimator.Builder.move("parallel", 1.0, mapselect, 
		Vector2(offscreen_position, mapselect.position.y), 
		Tween.TRANS_QUAD, Tween.EASE_OUT),
	]
	
	# And then play the animation chronologically
	await ToolkitAnimator.play_animation(
		mainmenu_slide_in + mapselect_slide_out,
		1, "transition_exit_mapselect"
	)
#endregion
# ========================================

# ============= FUNCTIONS ================
# CUSTOM FUNCTIONS:
#region TRANSITION PLAYBACK
## TRANSITION PLAYBACK:
## Calls the requested transition animation
## (Helper Function)
func trigger_transition(transition_id: String):
	# Ensure that the specified transition ID is actually valid
	if not transition_registry.has(transition_id):
		push_error(("[Project.Mania] Whoopsie daisy! That transition doesn't exist silly! " +
		"You specified '%s' which is actually not a thing at all! Please use a valid one! ")
		% transition_id)
		return
	
	await transition_registry[transition_id].call()
#endregion
# ========================================
