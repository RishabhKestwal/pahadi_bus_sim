extends Node

const SETTINGS_PATH := "user://settings.cfg"
#Bus specs per design index so choosing bus improved the fell of the overall game :>
const BUS_CATALOG := [
	{"name": "Uttarakhand Roadways", "power": 3200.0, "fuel": 120.0, "steer_max": 0.44},
	{"name": "Himanchal Roadways", "power": 3500.0, "fuel": 150.0, "steer_max": 0.40},
	{"name": "Keralam Roadways", "power": 3800.0, "fuel": 110.0, "steer_max": 0.42},
]

var selected_bus_index := 0
var steer_sensitivity := 2.2
var show_speedometer := true
var show_trip_panel := true
var show_vitals := true
var master_volume := 0.85

func _ready() -> void:
	load_settings()
	apply_audio()

func apply_audio() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(clampf(master_volume, 0.001, 1.0)))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("bus", "selected_index", selected_bus_index)
	cfg.set_value("controls", "steer_sensitivity", steer_sensitivity)
	cfg.set_value("hud", "show_speedometer", show_speedometer)
	cfg.set_value("hud", "show_trip_panel", show_trip_panel)
	cfg.set_value("hud", "show_vitals", show_vitals)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	selected_bus_index = cfg.get_value("bus", "selected_index", 0)
	steer_sensitivity = cfg.get_value("controls", "steer_sensitivity", 2.2)
	show_speedometer = cfg.get_value("hud", "show_speedometer", true)
	show_trip_panel = cfg.get_value("hud", "show_trip_panel", true)
	show_vitals = cfg.get_value("hud", "show_vitals", true) 
	master_volume = cfg.get_value("audio", "master_volume", 0.85)

