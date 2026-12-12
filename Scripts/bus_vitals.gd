extends Node

signal vitals_changed(fuel: float, max_fuel: float, health: float, temp_C: float)
signal bus_disabled(reason: String)
signal impact_occurred(damage: float, impact_speed: float)

@export var bus: VehicleBody3D
@export var max_fuel_liters := 120.0
@export var base_burn_per_sec := 0.8 
@export var min_crash_speed := 4.5 
@export var overheat_temp :- 108.0

var fuel_liters := 150.0
var health := 100
var engine_temp_c := 72.0
var prev_velocity := Vector3.ZERO
var is_disabled := false

func _ready() -> void:
	fuel_liters = max_fuel_liters
	health = max_health 
	if bus: 
		bus.contact_monitor = true
		bus.max_contacts_reported = 4
		bus.body_entered.connect(_on_bus_collision)
	_emit_vitals()

func _physics_process(delta: float) -> void:
	if not bus:
		return
	
	var speed_ms := bus.linear_velocity.length()
	var gas := Input.get_action_strength("accelerate") if bus.can_drive else 0.0