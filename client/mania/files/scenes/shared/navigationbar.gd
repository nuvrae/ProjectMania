extends Control

# ========= CHILD NODES ===============
@onready var navigation_bar: Panel = $NavigationBar
@onready var settings_btn: Button = $NavigationBar/Buttons/Settings
@onready var home_btn: Button = $NavigationBar/Buttons/Home
@onready var editor_btn: Button = $NavigationBar/Buttons/Editor
@onready var user_account_btn: Button = $NavigationBar/UserAccount
# =====================================

# ========= FEEDBACK REGISTRY ===========
## Stores the animation sequences for each button feedback type.
## Each entry defines how a button visually responds to specific interactions
var feedback_registry: Dictionary = {
	"hover": [
		ToolkitAnimator.Builder.emit("parallel", func(): ManiaCore.play_hover_sfx())
	]
}
# =======================================

# ========== FUNCTIONS ================
# GENERAL FUNCTIONS
func _ready():
	_initialize_assets()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Prepares and dynamically applies built-in game assets, including
## textures and fonts for runtime presentation.
## (Operation Function)
func _initialize_assets():
	## Applying fonts:
	for navigation_button in get_tree().get_nodes_in_group("NavigationButtons"):
		AssetManager.apply_font(navigation_button, "oxanium_bold")
	## Applying textures
	AssetManager.apply_atlas_region(settings_btn.icon, "gui_icons", "gui_icons.json", "settings")
	AssetManager.apply_atlas_region(home_btn.icon, "gui_icons", "gui_icons.json", "home")
	AssetManager.apply_atlas_region(editor_btn.icon, "gui_icons", "gui_icons.json", "editor")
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
		settings_btn:
			pass
		home_btn:
			match ManiaCore.current_hub_screen:
				"mapselect":
					ManiaTransition.trigger_transition("exit_mapselect")
		editor_btn:
			pass
		user_account_btn:
			pass
	
	# Play the UI confirm sound effect
	ManiaCore.play_confirm_sfx()
#endregion
# =====================================
