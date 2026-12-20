extends Node

# ========= OVERVIEW ==============
## MANIACONSTANT:
## - Mania Constant is Project.Mania's centralized source for constant values that
## remains fixed, unchanging (and shouldn't be changed), and are referenced throughout
## the entire game.
# =================================

# ====== SCENE DEPENDENCIES ========
## The scenes required by ManiaHub.
const HUB_DEPENDENCIES: Array = [
	"jukebox", "musicvisualizer", "background", "titlescreen", 
	"globaloverlay", "mainmenu", "navigationbar", "mapselect"]
# ==================================

# ========= ASSETS ============
const SUPPORTED_ASSET_FORMATS: Array = [
	# Textures
	"png", "jpg", "jpeg", "webp", "svg",
	# Audios
	"mp3", "wav", "ogg", 
	# Fonts
	"ttf", "otf", 
	# Godot Resources
	"tres", "res", 
	# JSON DATA
	"json"
]
# =============================

# ========== FORMATS ==============
const MAP_FORMAT: Dictionary = {
	"title": "",
	"charter": {
		"name": "",
		"uuid": ""
	},
	"ID": "",
	"mapVersion": 0,
	"gameVersion": "0.0.0",
	"map": {
		"audio": {
			"title": "",
			"artist": "",
			"file": "",
			"previewStart": 0.0,
			"previewEnd": 0.0,
		},
		"visuals": {
			"cover": "",
			"background": "",
		},
		"charts": {}
	}
}
const SKIN_FORMAT: Dictionary = {}
# ===============================

# ========= MAP SELECT ==============
## How far the player needs to drag before triggering a scroll in the map select screen
const SELECT_SCROLL_THRESHOLD: float = 70.0
# ===================================
