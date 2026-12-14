extends Node

signal vitals_changed(fuel: float, max_fuel: float, health: float, temp_C: float)
signal bus_disabled(reason: String)
signal impact_occurred(damage: float, impact_speed: float)

@export var bus: VehicleBody3D
@export var max_fuel_liters := 120.0
@export var base_burn_per_sec := 0.8   #according to my calculations it will burn in around 2.5 mins
@export var max_health := 100.0    
@export var min_crash_speed := 4.5 
@export var overheat_temp := 108.0

var fuel_liters := 150.0
var health := 100.0
var engine_temp_c := 72.0
var prev_velocity := Vector3.ZERO
var is_disabled := false

func _ready() -> void:
	max_fuel_liters  = GameConfig.BUS_CATALOG[GameConfig.selected_bus_index]["fuel"]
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

	if not is_disabled: 
		_update_fuel(delta, gas)
		_update_temperature(delta, gas, speed_ms)
		_apply_engine_state()

	

	prev_velocity = bus.linear_velocity
	_emit_vitals()

func _update_fuel(delta: float, gas: float) -> void:
	if not bus.can_drive:
		return

	var hill_grade := clampf(bus.global_transform.basis.z.y, 0.0, 0.6)
	var load_factor := 0.25 + (gas * (1.0 + hill_grade * 2.5))
	fuel_liters = maxf(0.0, fuel_liters - base_burn_per_sec * load_factor * delta)

	if fuel_liters <= 0.0:
		_disable_bus("Out of diesel! Push/tow or restart the game from beginning")

func _update_temperature(delta: float, gas: float, speed_ms: float) -> void:
	var cooling := 2.2 + (speed_ms * 0.15)    
	var heating := gas * 5.0 * (1.3 if bus.current_gear in ["1" , "2"] else 0.8)
	engine_temp_c = clampf(engine_temp_c + (heating - cooling) * delta, 65.0, 125.0)

func _apply_engine_state() -> void:
	if engine_temp_c >= overheat_temp:
		bus.power_multiplier = 0.45
	else:
		bus.power_multiplier = 1.0
	
func _on_bus_collision(_body: Node) -> void:
	if not bus or is_disabled:
		return
	var impact_speed := (prev_velocity - bus.linear_velocity).length()
	if impact_speed < min_crash_speed:
		return
	
	var damage := (impact_speed - min_crash_speed) * 4.5
	health = maxf(0.0, health - damage)
	impact_occurred.emit(damage, impact_speed)

	if health <= 0.0:
		_disable_bus("Bus's engine has damaged and failed to work, restart the game and drive safely")

func _disable_bus(reason: String) -> void:
	is_disabled = true 
	bus.power_multiplier = 0.0
	bus.can_drive = false
	bus_disabled.emit(reason)

func _emit_vitals() -> void:
	vitals_changed.emit(fuel_liters, max_fuel_liters, health, engine_temp_c)
