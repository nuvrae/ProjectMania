extends Control

# ========= LOADED INTERFACES =========
## Stores references to the UI interfaces currently loaded within ManiaHub.
var loaded_interfaces: Dictionary = {}
# ======================================

# ========== STATE ==============
## Stores and tracks the name of the screen currently being active.
var current_screen: String = ""
# ===============================

# ========== FUNCTIONS ================
# GENERAL FUNCTIONS:
func _ready():
	_initialize_hub()
	_enter_hub()
func _input(event):
	# Transitioning from the titlescreen to the mainmenu
	if event is InputEventMouse and event.is_pressed():
		if current_screen == "titlescreen":
			_enter_mainmenu()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Initializes ManiaHub by instantiating its required UI elements,
## components, and interfaces.
## (Main Function)
func _initialize_hub():
	# Load all scenes required by the hub at runtime
	for stage in ManiaConstant.HUB_DEPENDENCIES:
		loaded_interfaces[stage] = StageRegistry.load_scene(self, stage)
#endregion
#region TRANSITIONS
## TRANSITIONS:
## Plays the introductory transition animation before revealing the hub.
## (Operation Function)
func _enter_hub():
	# Update the screen tracker
	current_screen = "titlescreen"
	
	# Create a dedicated transition overlay that sits on top of everything
	var transition_overlay = ColorRect.new()
	transition_overlay.z_index = 4096
	add_child(transition_overlay)
	
	# Ensure that the transition overlay covers and conceals the entire scene
	transition_overlay.color = Color.BLACK
	transition_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	# Set the initial atmosphere before the actual introductory animation plays
	scale = Vector2(1.3, 1.3)
	rotation_degrees = 3.0
	
	# Define the introductory animation
	var intro_animation: Array = [
		ToolkitAnimator.Builder.delay(0.35),
		ToolkitAnimator.Builder.scale(
			"sequential", 2.4, self, Vector2.ONE, Tween.TRANS_QUINT, Tween.EASE_OUT),
		ToolkitAnimator.Builder.fade(
			"parallel", 2.0, transition_overlay, 0.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT),
		ToolkitAnimator.Builder.rotate(
			"parallel", 2.0, self, 0.0, "clockwise", Tween.TRANS_QUART, Tween.EASE_OUT),
	]
	
	# And then play the animation
	await ToolkitAnimator.play_animation(intro_animation, 1, "hub_intro_animation")
	# After the animation plays remove the transition overlay entirely
	transition_overlay.queue_free()
## TRANSITIONS:
## Plays the transition animation between the titlescreen and the mainmenu
## (Operation Function)
func _enter_mainmenu():
	# Update the screen tracker
	current_screen = "mainmenu"
	
	# Retrieve the nodes required for the transition
	var music_visualizer = loaded_interfaces["musicvisualizer"]
	var titlescreen = loaded_interfaces["titlescreen"]
	var mainmenu = loaded_interfaces["mainmenu"]
	
	# Calculate the horizontal distance required to position the music visualizer
	# at 20% of the screen size after the slide animation completes
	var visualizer_slide_distance = (
		get_viewport().get_visible_rect().size.x * 0.20 - music_visualizer.position.x)
	
	# Define the entrance animation for the main menu
	var entrance_mainmenu: Array = [
		# Sliding and scaling the music visualizer
		ToolkitAnimator.Builder.slide("sequential", 1.0, music_visualizer, visualizer_slide_distance,
		Vector2.LEFT, Tween.TRANS_BACK, Tween.EASE_OUT),
		ToolkitAnimator.Builder.scale("parallel", 1.0, music_visualizer, Vector2(1.1, 1.1), 
		Tween.TRANS_BACK, Tween.EASE_OUT),
		
		# Fading out the title screen
		ToolkitAnimator.Builder.fade("parallel", 0.5, titlescreen, 0.0, 
		Tween.TRANS_SINE, Tween.EASE_OUT),
		
		# Tell the main menu to play its introductory animation
		ToolkitAnimator.Builder.emit("parallel", mainmenu.enter_mainmenu)
	]
	
	# Play the entrance animation
	ToolkitAnimator.play_animation(entrance_mainmenu, 1, "title_to_mainmenu")
#endregion
# ===========================================
