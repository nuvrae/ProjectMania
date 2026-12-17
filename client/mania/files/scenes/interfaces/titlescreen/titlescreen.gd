extends Control

# ========== CHILD NODES =============
@onready var legal_notices: Label = $LegalNotices
@onready var build_info: Label = $BuildInfo
@onready var start_prompt: Label = $StartPrompt
# ====================================

# =========== FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	_apply_interface_fonts()
	_display_legal_notices()
	_display_technical_information()
	_play_start_prompt_animation()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Assign the built in font to the UI elements using AssetManager
## (Operation Function)
func _apply_interface_fonts():
	# Applying fonts
	AssetManager.apply_font(legal_notices, "oxanium_bold")
	AssetManager.apply_font(build_info, "oxanium_bold")
	AssetManager.apply_font(start_prompt, "oxanium_bold")
#endregion
#region INFORMATION
## INFORMATION:
## Displays the legal information about the game during runtime
## (Operation Function)
func _display_legal_notices():
	# Retrieve required information
	var current_year = Time.get_date_dict_from_system().year
	var godot_version: String = "%s.%s.%s" % [
		Engine.get_version_info().major,
		Engine.get_version_info().minor,
		Engine.get_version_info().patch
	]
	
	# Display legal notices
	legal_notices.text = "© %d Nuvrae | Licensed under MIT\nPOWERED BY GODOT %s" % [
		current_year, godot_version
	]
## INFORMATION:
## Displays the technical information regarding the game during runtime
## (Operation Function)
func _display_technical_information():
	# Retrieve the technical details about the game during runtime
	var game_version = ProjectSettings.get_setting("application/config/version").to_upper()
	var user_platform = OS.get_name().to_upper()
	
	# Display them on screen
	build_info.text = "PROJECT.MANIA %s\nPLATFORM: %s" % [game_version, user_platform]
#endregion
#region ANIMATIONS:
## ANIMATIONS:
## Plays the start prompt fade in and out animation
## (Operation Function)
func _play_start_prompt_animation():
	# Define the start prompt animation
	var start_prompt_animation: Array = [
		# Fade out
		ToolkitAnimator.Builder.fade("sequential", 1.0, start_prompt, 0.2,
		Tween.TRANS_SINE, Tween.EASE_IN),
		# Fade in
		ToolkitAnimator.Builder.fade("sequential", 1.0, start_prompt, 1.0,
		Tween.TRANS_SINE, Tween.EASE_IN)
	]
	# Play the animation
	ToolkitAnimator.play_animation(start_prompt_animation, -1, "titlescreen_start_prompt")
#endregion
# ======================================
