extends CanvasLayer

@export var bus: VehicleBody3D
@export var game_manager: Node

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
	if game_manager:
		game_manager.status_updated.connect(_on_status_updated)
	if start_button:
		start_button.pressed.connect(_on_start_pressed)

func _process(delta: float) -> void:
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
 

 