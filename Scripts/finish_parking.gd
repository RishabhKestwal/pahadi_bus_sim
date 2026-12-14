extends Area3D

@export var game_manager: Node
@export var park_hold_seconds := 1.2

var bus_inside: VehicleBody3D = null
var park_timer:= 0.0
var won := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body is VehicleBody3D and not won:
		bus_inside = body

func _on_body_exited(body: Node3D) -> void:
	if body == bus_inside:
		bus_inside = null
		park_timer = 0.0

func _process(delta: float) -> void:
	if won or not bus_inside or not game_manager:
		return

	var stopped : bool = bus_inside.current_speed_kmh < 2.0
	var parked : bool = Input.is_action_pressed("handbrake") or bus_inside.current_gear == "N"
	if stopped and parked:
		park_timer += delta
		if park_timer >= park_hold_seconds:
			won = true
			game_manager.finish_route()
	else:
		park_timer = 0.0 


