extends Node2D

var world_style := "sunrise"
var world_styles := {
	"sunrise": {
		"sky": Color("#fef3c7"),
		"mist": Color("#fb923c22"),
		"ground": Color("#7c2d12"),
		"platform": Color("#ea580c")
	},
	"forest": {
		"sky": Color("#dcfce7"),
		"mist": Color("#22c55e22"),
		"ground": Color("#14532d"),
		"platform": Color("#16a34a")
	},
	"midnight": {
		"sky": Color("#0f172a"),
		"mist": Color("#38bdf822"),
		"ground": Color("#1e3a8a"),
		"platform": Color("#22d3ee")
	}
}

@onready var sky: ColorRect = $Background/Sky
@onready var mist: ColorRect = $Background/Mist
@onready var info: Label = $UI/Info
@onready var floor_visual: Polygon2D = $Floor/Visual
@onready var p1_visual: Polygon2D = $Platform1/Visual
@onready var p2_visual: Polygon2D = $Platform2/Visual
@onready var p3_visual: Polygon2D = $Platform3/Visual
@onready var player = $Player

func _ready() -> void:
	$UI/PComet.pressed.connect(_on_p_comet_pressed)
	$UI/PStone.pressed.connect(_on_p_stone_pressed)
	$UI/PGhost.pressed.connect(_on_p_ghost_pressed)
	$UI/WSunrise.pressed.connect(_on_w_sunrise_pressed)
	$UI/WForest.pressed.connect(_on_w_forest_pressed)
	$UI/WMidnight.pressed.connect(_on_w_midnight_pressed)
	apply_world_style("sunrise")
	refresh_info()

func apply_world_style(name: String) -> void:
	if not world_styles.has(name):
		return
	world_style = name
	var s: Dictionary = world_styles[name]
	sky.color = s["sky"]
	mist.color = s["mist"]
	floor_visual.color = s["ground"]
	p1_visual.color = s["platform"]
	p2_visual.color = s["platform"]
	p3_visual.color = s["platform"]
	refresh_info()

func refresh_info() -> void:
	info.text = "Player: Comet Stone Ghost | World: Sunrise Forest Midnight"

func _on_p_comet_pressed() -> void:
	player.apply_style("comet")

func _on_p_stone_pressed() -> void:
	player.apply_style("stone")

func _on_p_ghost_pressed() -> void:
	player.apply_style("ghost")

func _on_w_sunrise_pressed() -> void:
	apply_world_style("sunrise")

func _on_w_forest_pressed() -> void:
	apply_world_style("forest")

func _on_w_midnight_pressed() -> void:
	apply_world_style("midnight")