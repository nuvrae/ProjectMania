extends Node

# ======== OVERVIEW ============
## MANIACORE:
## - ManiaCore serves as the central manager of Project.Mania.
## It's responsible for the game's global state, 
## shared data, and systems that's used throughout the game.
# ==============================

# ========= GLOBAL STATE ============
## Stores and tracks the name of the screen currently active in the ManiaHub
var current_hub_screen: String = ""
# ===================================

# ========= GLOBAL DATA =============
## The jukebox playlist is a collection of song tracks sourced from the map registry, 
## alongside their associated audio streams and song metadata.
## It's played exclusively by the jukebox only.
var jukebox_playlist: Array = []
# =============================

# ========== FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	_create_jukebox_playlist()
	# Listen for any changes in the user settings
	ManiaUser.settings_updated.connect(_on_user_settings_updated)

# CUSTOM FUNCTIONS:
#region JUKEBOX
## JUKEBOX:
## Creates the jukebox playlist and populates it with audio streams.
## Ensuring that it's ready for runtime playback.
## (Operation Function)
func _create_jukebox_playlist():
	# Clear the existing jukebox playlist before proceeding
	jukebox_playlist.clear()
	
	# Wait for the map registry to be ready before proceeding
	if not MapManager.is_map_registry_ready:
		await MapManager.map_registry_ready
	
	# Create a local copy of the map registry to preserve the original collection,
	# then shuffle the copy to randomize the playlist for each session.
	var registry = MapManager.map_registry.values().duplicate(true)
	registry.shuffle()
	
	# Create the playlist
	for map in registry:
		# Prevent the loop from exceeding the maximum playlist size
		if jukebox_playlist.size() >= ManiaConfig.MAX_JUKEBOX_PLAYLIST_SIZE:
			return
		
		# Construct the full path leading to the song file in storage
		var song_path: String = map["map_path"].path_join(map["manifest"]["map"]["audio"]["file"])
		
		# Resolve the song file into an audio stream
		var song_stream: AudioStream
		song_stream = ToolkitUtilities.load_audio(song_path)
		
		# Construct a playlist entry containing the song's metadata and audio stream
		var playlist_entry: Dictionary = {
			"title": map["manifest"]["map"]["audio"]["title"],
			"artist": map["manifest"]["map"]["audio"]["artist"],
			"song": song_stream
		}
		
		# Add the constructed entry to the jukebox playlist
		jukebox_playlist.append(playlist_entry)
#endregion
#region USER SETTINGS
## USER SETTINGS:
## A collection of settings we're actively observing for changes.
## Used to filter incoming setting updates and ignore irrelevant ones.
var observed_settings: Array = ["gui_scale", "sound_volume"]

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
	var gui_scale = ManiaUser.settings.get("visual", {}).get("gui_scale", 1.0)
	var sound_volume = ManiaUser.settings.get("audio", {}).get("sound_volume", 1.0)
	
	# Apply the newly updated settings
	_set_global_gui_scale(gui_scale)
	ToolkitAudio.change_channel_volume("sfx", ManiaConfig.UI_SFX_CHANNEL, sound_volume)
	ToolkitAudio.change_channel_volume("sfx", ManiaConfig.UI_HOVER_CHANNEL, sound_volume)
	ToolkitAudio.change_channel_volume("sfx", ManiaConfig.UI_CONFIRM_CHANNEL, sound_volume)
	ToolkitAudio.change_channel_volume("sfx", ManiaConfig.UI_ERROR_CHANNEL, sound_volume)
#endregion
#region DISPLAY SETTINGS
## UI OPERATIONS:
## Adjusts the global GUI scaling factor and applies it to all the interfaces in the game.
## (Utility Function)
func _set_global_gui_scale(gui_scale: float):
	# We'll use Godot's built-in content scale factor found under
	# Project Settings > Display > Window > Stretch to apply
	# the requested GUI scale globally across the entire game
	get_tree().root.content_scale_factor = clamp(
		gui_scale, 
		ManiaConfig.MINIMUM_GUI_SCALE, 
		ManiaConfig.MAXIMUM_GUI_SCALE
	) # Prevents the UI from overscaling too much
	
	# THE REST OF THIS FUNCTION IS DEPRACATED
	# BECAUSE I JUST LEARNED THAT THIS THING FUCKING EXISTS
	# AND THAT I WASTED MY ENTIRE DAY FIGURING OUT HOW TO MAKE
	# GUI SCALING WORK ONLY FOR THIS MF TO DO BASICALLY WHAT I WANTED
	# And it was right under my fucking nose...
	# Literally inside project settings.
	
	# Clamp the received gui scale value so it doesn't overscale too much
	# gui_scale = clamp(gui_scale, 0.5, 1.0)
	
	# Scale the interface visually
	# interface.scale = Vector2.ONE * gui_scale
	
	# Then compensate for the scaled result by stretching the interface
	# to cover the entire screen while being visually scaled
	# interface.size = interface.get_viewport_rect().size / gui_scale
	
	# Why does this work?
	# Because every interface in Project.Mania has a parent Control node
	# with full-rect anchors, I can manipulate the entire interface through
	# its parent instead of scaling each UI element individually.
	# This also helps keep everything properly positioned on the screen
	# and prevents UI elements from getting misplaced.
	# This makes the parent Control node the central point for UI scaling and positioning.
#endregion
#region SOUND FX
## SOUND FX:
## Plays the specified UI hover sound effect
## (Operation Function)
func play_hover_sfx():
	ToolkitAudio.play_on_channel(
		AssetManager.sfx_library["ui-hover-sfx"], "sfx", ManiaConfig.UI_HOVER_CHANNEL, true
	)
## SOUND FX:
## Plays the specified UI confirm sound effect
## (Operation Function)
func play_confirm_sfx():
	ToolkitAudio.play_on_channel(
		AssetManager.sfx_library["ui-confirm-sfx"], "sfx", ManiaConfig.UI_CONFIRM_CHANNEL, true
	)
#endregion
# ===================================
