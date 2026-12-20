extends Button

# ======== CHILD NODES =============
@onready var mapcover: TextureRect = $Margins/EntryContainer/MapCover
@onready var maptitle: Label = $Margins/EntryContainer/MapData/MapTitle
@onready var mapcharter: Label = $Margins/EntryContainer/MapData/MapCharter
@onready var songcredits: Label = $Margins/EntryContainer/MapData/SongCredits
# ==================================

# ============ DATA ================
var map_data: Dictionary
# ==================================

# ========= FUNCTIONS ==============
# CUSTOM FUNCTIONS:
#region INITIALIZATION
## INITIALIZATION:
## Initializes a map entry and updates its displayed information
## to reflect the map assigned to it.
## (Operation Function)
func _initialize_map_entry():
	# Retrieve the properties of the map
	var map_path = map_data["map_path"]
	var cover_path = map_data["manifest"]["map"]["visuals"]["cover"]
	var map_title = map_data["manifest"]["title"]
	var charter_name = map_data["manifest"]["charter"]["name"]
	var song_title = map_data["manifest"]["map"]["audio"]["title"]
	var song_artist = map_data["manifest"]["map"]["audio"]["artist"]
	
	# Load the cover of the map
	mapcover.texture = ToolkitUtilities.load_texture(
		map_path.path_join(cover_path), Vector2(140, 140))
	# Update the text of each label with its corresponding information
	maptitle.text = map_title
	mapcharter.text = "by %s" % charter_name
	songcredits.text = "%s, by %s" % [song_title, song_artist]
#endregion
# ==================================
