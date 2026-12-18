extends Button

# =========== FUNCTIONS ===============
# GENERAL FUNCTIONS:
func _ready():
	# Listen for any changes in the user settings
	ManiaUser.settings_updated.connect(_on_user_settings_updated)

# CUSTOM FUNCTIONS:
#region SFX
## SFX:
## Plays a hover sound effect
## (Signal Function)
func _on_hover():
	# Play a hover sound effect
	ToolkitAudio.play_on_channel(
		AssetManager.asset_registry.get("sounds").get("ui-hover-sfx"),
		"sfx",
		ManiaConfig.UI_SFX_CHANNEL,
		true
	)
#endregion
#region USER SETTINGS
## USER SETTINGS:
## A collection of settings we're actively observing for changes.
## Used to filter incoming setting updates and ignore irrelevant ones.
var observed_settings: Array = ["sound_volume"]

## USER SETTINGS:
## Called when the user's settings has been modified
## (Signal Function)
func _on_user_settings_updated(updated_setting: String):
	# Check if the updated setting is something we're actively listening for
	# and not a request to synchronize all settings.
	if not updated_setting in observed_settings and updated_setting != "all":
		# Not our setting, not our business
		return 
	
	# Retrieve the settings we're only interested in, don't bring bs
	var sound_volume = ManiaUser.settings.get("audio", {}).get("sound_volume", 1.0)
	
	# Apply the newly updated settings
	ToolkitAudio.change_channel_volume("sfx", ManiaConfig.UI_SFX_CHANNEL, sound_volume)
#endregion
# =====================================
