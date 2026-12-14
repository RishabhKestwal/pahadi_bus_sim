extends Node3D

enum HomePage { MAIN, BUS_PICKER, SETTINGS}

@onready var turntable: Node3D = $BusTurnTable
@onready var main_page: Control = $UI/MenuCard/MainPage
@onready var bus_page: Control = $UI/MenuCard/BusPickerPage
@onready var settings_page: Control = $UI/MenuCard/SettingsPage  

@onready var bus_name_label: Label = $UI/MenuCard/BusPickerPage/BusNameLabel
@onready var bus_stats_label: Label = $UI/MenuCard/BusPickerPage/BusStatsLabel

@onready var steer_slider: HSlider = $UI/MenuCard/SettingsPage/SteerSlider
@onready var steer_value_label: Label = $UI/MenuCard/SettingsPage/SteerLabel
@onready var volume_slider: HSlider = $UI/MenuCard/SettingsPage/VolumeSlider  
@onready var speedo_toggle: CheckButton = $UI/MenuCard/SettingsPage/SpeedoToggle  
@onready var trip_toggle: CheckButton = $UI/MenuCard/SettingsPage/TripToggle  
@onready var vitals_toggle: CheckButton = $UI/MenuCard/SettingsPage/VitalsToggle   

var preview_index := 0

func _ready() -> void:
	preview_index = GameConfig.selected_bus_index
	_sync_settings_ui()
	_refresh_bus_preview()
	_show_page(HomePage.MAIN)

	$UI/MenuCard/MainPage/PlayButton.pressed.connect(_on_play_pressed)
	$UI/MenuCard/MainPage/BusButton.pressed.connect(_show_page.bind(HomePage.BUS_PICKER))
	$UI/Menucard/MainPage/SettingsButton.pressed.connect(_show_page.bind(HomePage.SETTINGS))
	$UI/MenuCard/MainPage/QuitButton.pressed.connect(get_tree().quit)

	$UI/MenuCard/BusPickerPage/PrevBusButton.pressed.connect(_cycle_bus.bind(-1))
	$UI/MenuCard/BusPickerPage/NextBusButton.pressed.connect(_cycle_bus.bind(1))
	$UI/MenuCard/BusPickerPage/ConfirmButton.pressed.connect(_confirm_bus)

	steer_slider.value_changed.connect(_on_settings_changed)
	volume_slider.value_changed.connect(_on_settings_changed)
	speedo_toggle.toggled.connect(_on_settings_changed)  
	trip_toggle.toggled.connect(_on_settings_changed)
	vitals_toggle.toggled.connect(_on_settings_changed)
	$UI/MenuCard/SettingsPage/SaveBackButton.pressed.connect(_save_and_return)

func _process(delta: float) -> void:
	if turntable:
		turntable.rotate_y(0.4 * delta)

func _show_page(page: HomePage) -> void:
	main_page.visible = (page == HomePage.MAIN)
	bus_page.visible = (page == HomePage.BUS_PICKER)
	settings_page.visible = (page == HomePage. SETTINGS)

func _cycle_bus(step: int) -> void:
	var spec: Dictionary = GameConfig.BUS_CATALOG[preview_index]
	bus_name_label.text = (preview_index + step + count) % count   
	_refresh_bus_preview() 

func _refresh_bus_preview() -> void:
	var spec: Dictionary	
