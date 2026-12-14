extends CanvasLayer

@export var bus: VehicleBody3D
@export var game_manager: Node
@export var bus_vitals: Node
 

@onready var speed_label: Label = $Dashboard/VBoxContainer/SpeedLabel 
@onready var gear_label: Label= $Dashboard/VBoxContainer/GearLabel
@onready var money_label: Label=$TripPanel/MoneyLabel

@onready var setup_panel: PanelContainer = $RouteSetupPanel
@onready var from_input: LineEdit = $RouteSetupPanel/VBoxContainer/FromInput
@onready var to_input: LineEdit = $RouteSetupPanel/VBoxContainer/ToInput
@onready var distance_input: SpinBox = $RouteSetupPanel/VBoxContainer/DistanceInput  
@onready var start_button: Button = $RouteSetupPanel/VBoxContainer/StartButton

var current_rupees := 0
var current_passengers := 0
var last_message = ""

func _ready() -> void:
	set_hud_visibility(GameConfig.show_speedometer, GameConfig.show_trip_panel)
	$Dashboard/VBoxContainer/FuelBar.visible = GameConfig.show_vitals
	$Dashboard/VBoxContainer/HealthBar.visible = GameConfig.show_vitals
	$Dashboard/VBoxContainer/TempLabel.visible = GameConfig.show_vitals
	
	if bus_vitals:
		bus_vitals.vitals_changed.connect(_on_vitals_changed)
		bus_vitals.bus_disabled.connect(_on_bus_disabled)

	if game_manager:
		game_manager.status_updated.connect(_on_status_updated)
	if start_button:
		start_button.pressed.connect(_on_start_pressed)

func _process(_delta: float) -> void:
	if bus:
		speed_label.text = "%d km/h" % int(bus.current_speed_kmh)
		gear_label.text = "Gear: %s" % bus.current_gear

	if game_manager:
		money_label.text = "%s -> %s | Left: %.2f km\n₹%d | %s" % [
			game_manager.start_place,
			game_manager.destination_place,
			game_manager.get_remaining_km(),
			current_rupees,
			last_message
		]

func _on_start_pressed() -> void:
	if game_manager:
		game_manager.start_route(from_input.text, to_input.text, distance_input.value)  
	setup_panel.hide()

func _on_status_updated(rupees: int, passengers: int, message: String) -> void:
	current_rupees = rupees
	current_passengers = passengers
	last_message = message
 
	if bus_vitals:
		bus_vitals.vitals_changed.connect(_on_vitals_changed)
		bus_vitals.bus_disabled.connect(_on_bus_disabled)
		$GameOverPanel/VBoxContainer/RestartButton.pressed.connect(_on_restart_pressed)   
		$GameOverPanel/VBoxContainer/HomeButton.pressed.connect(_on_home_pressed)     

func _on_vitals_changed(fuel: float, max_fuel: float, hp: float, temp_c: float) -> void:
	$Dashboard/VBoxContainer/FuelBar.max_value = max_fuel
	$Dashboard/VBoxContainer/FuelBar.value = fuel
	$Dashboard/VBoxContainer/HealthBar.value = hp
	$Dashboard/VBoxContainer/TempLabel.text = "Engine: %d°C" % int(temp_c)

func _on_bus_disabled(reason: String) -> void:
	$GameOverPanel/VBoxContainer/ReasonLabel.text = reason
	if game_manager:
		$GameOverPanel/VBoxContainer/StatsLabel.text = "Driven: %.2f km | Earned: ₹%d " % [
			game_manager.total_distance_km, game_manager.rupees
		]
	$GameOverPanel.show()
	
func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_home_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/home_screen.tscn")
	
func set_hud_visibility(show_speedo: bool, show_trip: bool) -> void:
	$Dashboard.visible = show_speedo
	$TripPanel.visible = show_trip

		
