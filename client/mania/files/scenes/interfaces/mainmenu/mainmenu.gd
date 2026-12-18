extends Control

# ========= CHILD NODES ===============
# NAVIGATION BAR:
@onready var navigation_bar: Panel = $NavigationBar
@onready var settings_btn: Button = $NavigationBar/Buttons/Settings
@onready var home_btn: Button = $NavigationBar/Buttons/Home
@onready var editor_btn: Button = $NavigationBar/Buttons/Editor
@onready var user_account_btn: Button = $NavigationBar/UserAccount
# MAIN CONTENT:
@onready var game_name: RichTextLabel = $MainContent/GameName
@onready var play_btn: Button = $MainContent/Play
@onready var skins_btn: Button = $MainContent/Skins
@onready var import_btn: Button = $MainContent/Import
@onready var exit_btn: Button = $MainContent/Exit
# =====================================

# ========== FUNCTIONS ================
# GENERAL FUNCTIONS
func _ready():
	_initialize_assets()
	ensure_content_offscreen()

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
	for main_content in get_tree().get_nodes_in_group("MainContent"):
		AssetManager.apply_font(main_content, "oxanium_bold")
	## Applying textures
	AssetManager.apply_atlas_region(settings_btn.icon, "gui_icons", "gui_icons.json", "settings")
	AssetManager.apply_atlas_region(home_btn.icon, "gui_icons", "gui_icons.json", "home")
	AssetManager.apply_atlas_region(editor_btn.icon, "gui_icons", "gui_icons.json", "editor")
#endregion
#region TRANSITIONS
## TRANSITIONS:
## Plays the introductory transition animation for the mainmenu
## (Operation Function)
func enter_mainmenu():
	# Define the introductory animation
	var intro_mainmenu: Array = [
		## SLIDING THE NAVIGATOR BAR IN
		ToolkitAnimator.Builder.delay(0.5),
		ToolkitAnimator.Builder.move("sequential", 0.8, navigation_bar, 
		Vector2.ZERO, Tween.TRANS_QUAD, Tween.EASE_OUT),
		
		## SLIDING THE MAIN CONTENTS IN
		# GAME NAME:
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		game_name, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.1),
		
		# PLAY BUTTON:
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		play_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.2),
		
		# SKINS BUTTON:
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		skins_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.3),
		
		# IMPORT BUTTON:
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		import_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.4),
		
		# EXIT BUTTON:
		ToolkitAnimator.Builder.change_property("parallel", 1.0, "offset_transform_position:x",
		exit_btn, 0.0, Tween.TRANS_BACK, Tween.EASE_OUT, 0.5),
	]
	
	# Play the intro animation
	ToolkitAnimator.play_animation(intro_mainmenu, 1, "title_to_mainmenu_intro_mainmenu")
#endregion
#region UI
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
		
		# Use the screen size to position the main contents off screen
		for main_content in get_tree().get_nodes_in_group("MainContent"):
			main_content.offset_transform_position.x = screen_size.x / 2
		
		# Wait for the game to process before proceeding with the loop
		await get_tree().process_frame
#endregion
# =====================================
