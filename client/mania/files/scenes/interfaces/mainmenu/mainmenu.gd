extends Control

# ========= CHILD NODES ===============
@onready var maincontent_container: VBoxContainer = $MainContent
@onready var game_name: RichTextLabel = $MainContent/GameName
@onready var play_btn: Button = $MainContent/Play
@onready var skins_btn: Button = $MainContent/Skins
@onready var import_btn: Button = $MainContent/Import
@onready var exit_btn: Button = $MainContent/Exit
# =====================================

# ========= FEEDBACK REGISTRY ===========
## Stores the animation sequences for each button feedback type.
## Each entry defines how a button visually responds to specific interactions
var feedback_registry: Dictionary = {
	"hover": [
		ToolkitAnimator.Builder.change_property("sequential", 0.2, "offset_transform_scale", 
		null, Vector2(1.1, 1.1), Tween.TRANS_QUAD, Tween.EASE_OUT),
		ToolkitAnimator.Builder.emit("parallel", func(): ManiaCore.play_hover_sfx())
	],
	"unhover": [
		ToolkitAnimator.Builder.change_property("sequential", 0.2, "offset_transform_scale", 
		null, Vector2.ONE, Tween.TRANS_QUAD, Tween.EASE_OUT)
	]
}
# =======================================

# ========== FUNCTIONS ================
# GENERAL FUNCTIONS
func _ready():
	_apply_interface_fonts()
	ensure_content_offscreen()
func _process(_delta):
	# Ensure that while the player is at the map select screen
	# the main menu is always off screen
	ensure_mainmenu_offscreen()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Assign the built in font to the UI elements using AssetManager
## (Operation Function)
func _apply_interface_fonts():
	## Applying fonts:
	for main_content in maincontent_container.get_children():
		AssetManager.apply_font(main_content, "oxanium_bold")
#endregion
#region UI
## UI:
## Ensures that the main menu is positioned off screen regardless of any screen size
## while the player is in the map select screen.
## (Operation Function)
func ensure_mainmenu_offscreen():
	# Only proceed if the player is at the map select screen
	if not ManiaCore.current_hub_screen == "mapselect":
		return
	# Only proceed once the transition is done playing
	if ToolkitAnimator.is_animation_active("transition_enter_mapselect"):
		return
	
	# Retrieve the value of the player's gui scale setting
	var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
	# Retrieve the current screen size of the player to 
	# ensure the main menu will be fully off screen
	var offscreen_position = -get_viewport().get_visible_rect().size.x / gui_scale
	
	# Now apply the calculated offscreen position
	position.x = offscreen_position
## UI:
## Ensures that the main content is positioned off screen regardless of any screen size
## while the player is in the titlescreen.
## (Operation Function)
func ensure_content_offscreen():
	# Wait for the game to process to ensure that the ManiaHub has enough time to
	# initialize itself and the current hub screen value.
	await get_tree().process_frame
	
	# For the time the player is in the titlescreen, ensure that the main contents
	# is positioned off screen regardless of any screen size
	while ManiaCore.current_hub_screen == "titlescreen":
		# Retrieve the player's current screen size
		var screen_size = get_viewport().get_visible_rect().size
		# Retrieve the value of the player's gui scale setting
		var gui_scale = ManiaUser.get_user_setting("visual/gui_scale")
		
		# Position all the main contents at the very edge of the player screen
		# to ensure that it's always off screen
		for main_content in maincontent_container.get_children():
			main_content.offset_transform_position.x = (screen_size.x / 2) / gui_scale
		
		# Wait for the game to process before proceeding with the loop
		await get_tree().process_frame
#endregion
#region JUICY
## JUICY:
## Connected to every main menu button, this function handles their feedback.
## The signal provides the source button and the exact feedback type to execute
## (hover, confirm, etc.), so each button knows how to respond
## (SignalFunction)
func _play_button_feedback(source_button: Button, feedback_type: String):
	# Retrieve the exact animation feedback we need to play
	var feedback_animation: Array = feedback_registry.get(feedback_type, [])
	
	# Ensure that we actually successfully retrieved the requested animation feedback
	# before proceeding
	if feedback_animation.is_empty():
		return
	
	# Play the animation feedback
	ToolkitAnimator.play_animation(feedback_animation, 1, "", source_button)
#endregion
#region ACTIONS
## ACTIONS:
## Handles the actions associated with the main menu buttons.
## (Signal Function)
func _handle_mainmenu_actions(source_button: Control):
	# Determine which action should be xecuted based on the source button
	match source_button:
		play_btn:
			ManiaTransition.trigger_transition("enter_mapselect")
		skins_btn:
			pass
		import_btn:
			pass
		exit_btn:
			pass
	
	# Play the UI confirm sound effect
	ManiaCore.play_confirm_sfx()
#endregion
# =====================================
