extends Control

# ========= OVERVIEW =============
## JUKEBOX:
## - Jukebox is Project.Mania's built-in audio player, responsible for
## playing the jukebox playlist and handling playlist navigation.
# ================================

# ========== CHILD NODES =============
@onready var backdrop: Panel = $Backdrop
@onready var song_title: Label = $Title
@onready var song_artist: Label = $Artist
@onready var play_button: Button = $Play
@onready var next_button: Button = $Next
@onready var previous_button: Button = $Previous
@onready var playback_slider: HSlider = $PlaybackSlider
# ====================================

# ========== STATE ==============
## Tracks the index of the song currently active in the jukebox's playlist
var current_jukebox_song_idx: int = -1
## Tracks the playback progress of the song currently active in the jukebox's playlist
var current_jukebox_song_progress: float = 0.0
## Track whether the playback slider is currently being dragged
var is_playback_being_dragged: bool = false
## Track the current paused state of the jukebox's assigned music channel
var is_channel_paused: bool = false
# ===============================

# =========== FUNCTIONS ==============
# GENERAL FUNCTIONS:
func _ready():
	initialize_assets()
	next_song()
	# Listen for any changes in the user settings
	ManiaUser.settings_updated.connect(_on_user_settings_updated)
	# Connect the jukebox channel's finished signal to automatically play the next track upon completion
	ToolkitAudio.connect_channel_signal("music", ManiaConfig.JUKEBOX_CHANNEL, "finished", next_song)
	# Listen for any dragging in the playback slider
	playback_slider.drag_started.connect(func(): is_playback_being_dragged = true)
	playback_slider.drag_ended.connect(func(_v): is_playback_being_dragged = false)
func _process(_delta):
	_display_song_progress()
func _input(_event):
	# Handle jukebox playlist navigation through keys
	if Input.is_action_just_pressed("JUKEBOX_NEXT"):
		next_song()
	if Input.is_action_just_pressed("JUKEBOX_PREVIOUS"):
		previous_song()
	if Input.is_action_just_pressed("JUKEBOX_PLAY"):
		toggle_playlist_playback()

# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Prepares and dynamically applies built-in game assets, including
## textures and fonts for runtime presentation.
## (Operation Function)
func initialize_assets():
	# Applying fonts
	AssetManager.apply_font(song_title, "oxanium_bold")
	AssetManager.apply_font(song_artist, "oxanium_bold")
	# Applying textures
	AssetManager.apply_atlas_region(play_button.icon, "gui_icons", "gui_icons.json", "playing")
	AssetManager.apply_atlas_region(previous_button.icon, "gui_icons", "gui_icons.json", "previous")
	AssetManager.apply_atlas_region(next_button.icon, "gui_icons", "gui_icons.json", "next")
#endregion
#region UI MANAGEMENT
## UI MANAGEMENT:
## Updates the jukebox UI to reflect the current active song track in the jukebox playlist.
## (Operation Function)
func _update_song_info():
	# Exit early if the jukebox playlist is empty
	if ManiaCore.jukebox_playlist.is_empty():
		return
	
	song_title.text = ManiaCore.jukebox_playlist[
		current_jukebox_song_idx].get("title", "Unknown")
	song_artist.text = "by %s" % [ 
		ManiaCore.jukebox_playlist[current_jukebox_song_idx].get("artist", "Unknown") ]
## UI MANAGEMENT:
## Displays the playback progress of the current active song track in the jukebox playlist.
## (Operation Function)
func _display_song_progress():
	# Exit early if the jukebox channel is paused
	if is_channel_paused:
		return
	# Exit early if the jukebox playlist is empty
	if ManiaCore.jukebox_playlist.is_empty():
		return
	# Exit early if the jukebox channel isn't actually playing anything
	if not ToolkitAudio.is_channel_busy("music", ManiaConfig.JUKEBOX_CHANNEL):
		return
	
	# Retrieve the playback progress of the current active song track
	current_jukebox_song_progress = ToolkitAudio.get_playback_progress("music", ManiaConfig.JUKEBOX_CHANNEL)
	# Only display that retrieved progress if our slider isn't being dragged
	if not is_playback_being_dragged:
		playback_slider.set_value_no_signal(current_jukebox_song_progress)
#endregion
#region JUKEBOX
## JUKEBOX:
## Toggles the playback of the current track in the jukebox playlist
## (Operation Function)
func toggle_playlist_playback():
	# Ensure that the playback progress still gets displayed even while the current track is paused
	_display_song_progress()
	
	# Pause the jukebox audio channel and retrieve its new paused state
	is_channel_paused = ToolkitAudio.toggle_channel_playback("music", ManiaConfig.JUKEBOX_CHANNEL)
	
	# Update the icon of the play button to reflect the new paused state of the jukebox channel
	if is_channel_paused:
		AssetManager.apply_atlas_region(play_button.icon, "gui_icons", "gui_icons.json",  "paused")
	else:
		AssetManager.apply_atlas_region(play_button.icon, "gui_icons", "gui_icons.json", "playing")
## JUKEBOX:
## Advances to the next track in the jukebox playlist
## (Operation Function)
func next_song():
	# Exit early if the jukebox playlist is empty
	if ManiaCore.jukebox_playlist.is_empty():
		_update_song_info()
		return
	
	# Stop the playback of the current track only if the jukebox channel 
	# is actually playing something
	if ToolkitAudio.is_channel_busy("music", ManiaConfig.JUKEBOX_CHANNEL):
		ToolkitAudio.stop_channel_playback("music", ManiaConfig.JUKEBOX_CHANNEL)
	
	# Wrap around to the first track if we reach the very end of the jukebox playlist
	if current_jukebox_song_idx >= (ManiaCore.jukebox_playlist.size() - 1):
		current_jukebox_song_idx = 0
	# Otherwise advance through the playlist normally
	else:
		current_jukebox_song_idx += 1
	
	# Play the newly selected song through the jukebox's assigned music channel
	ToolkitAudio.play_on_channel(
		ManiaCore.jukebox_playlist[current_jukebox_song_idx]["song"],
		"music",
		ManiaConfig.JUKEBOX_CHANNEL
	)
	
	# Ensure that the play button has its icon set to "playing"
	AssetManager.apply_atlas_region(play_button.icon, "gui_icons", "gui_icons.json", "playing")
	
	# Refresh the displayed information on the jukebox to reflect the newly selected song
	_update_song_info()
## JUKEBOX:
## Move back to the next track in the jukebox playlist
## (Operation Function)
func previous_song():
	# Exit early if the jukebox playlist is empty
	if ManiaCore.jukebox_playlist.is_empty():
		_update_song_info()
		return
	
	# Stop the playback of the current track only if the jukebox channel 
	# is actually playing something
	if ToolkitAudio.is_channel_busy("music", ManiaConfig.JUKEBOX_CHANNEL):
		ToolkitAudio.stop_channel_playback("music", ManiaConfig.JUKEBOX_CHANNEL)
	
	# Wrap around to the last track if the current track is the first in the playlist
	if current_jukebox_song_idx <= 0:
		current_jukebox_song_idx = ManiaCore.jukebox_playlist.size() - 1
	# Otherwise, move to the previous track normally
	else:
		current_jukebox_song_idx -= 1
	
	# Play the newly selected song through the jukebox's assigned music channel
	ToolkitAudio.play_on_channel(
		ManiaCore.jukebox_playlist[current_jukebox_song_idx]["song"],
		"music",
		ManiaConfig.JUKEBOX_CHANNEL
	)
	
	# Ensure that the play button has its icon set to "playing"
	AssetManager.apply_atlas_region(play_button.icon, "gui_icons", "gui_icons.json", "playing")
	
	# Refresh the displayed information on the jukebox to reflect the newly selected song
	_update_song_info()
## JUKEBOX:
## Updates the current song's playback position to match the slider's new value after being dragged.
## (Signal Function)
func _on_playback_dragged(_v):
	# Advance to the next song if we've reached the maximum progress
	if playback_slider.value == 1.0:
		next_song()
		return
	
	# Ensure that the audio channel isn't paused before updating the playback position
	if is_channel_paused:
		toggle_playlist_playback()
	
	# Update the playback position of the current song track active in the jukebox playlist
	ToolkitAudio.change_playback_progress("music", ManiaConfig.JUKEBOX_CHANNEL, playback_slider.value)
#endregion
#region USER SETTINGS
## USER SETTINGS:
## A collection of settings we're actively observing for changes.
## Used to filter incoming setting updates and ignore irrelevant ones.
var observed_settings: Array = ["jukebox_volume"]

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
	var jukebox_volume = ManiaUser.settings.get("audio", {}).get("jukebox_volume", 1.0)
	
	# Apply the newly updated settings
	ToolkitAudio.change_channel_volume("music", ManiaConfig.JUKEBOX_CHANNEL, jukebox_volume)
# ====================================
