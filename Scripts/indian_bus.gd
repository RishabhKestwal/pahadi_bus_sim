extends VehicleBody3D

# Table for LOOKUP: 0=R, 1=N, 2=1st, 3= 2nd, 4= 3rd, 5= 4th
const GEAR_NAME := ["R", "N", "1", "2", "3", "4"]
const GEAR_MAX_SPEED := [20.0, 0.0, 18.0, 34.0, 50.0, 68.0]
const GEAR_TORQUE := [0.75, 0.0, 1.5, 1.15, 0.9, 0.72]

@export_group("Bus Power & Brakes")
@export var max_engine_force :=3200.0
@export var max_speed_kmh := 65.0
@export var reverse_power_ratio:=0.6

@export_group("Brakes & Steering")
@export var max_brake_force := 110.0
@export var max_steer_angle := 0.42
@export var steer_speed := 2.2

@export_group("Stability")
@export var custom_centre_of_mass := Vector3(0.0, -0.6, 0.0)

var current_speed_kmh := 0.0
var can_drive := false
var current_gear := "N"
var headlights_on := false
var is_braking := false
var power_multiplier := 1.0
var gear_index := 1


func _ready()->void:
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM 
	center_of_mass = custom_centre_of_mass  
	var spec: Dictionary = GameConfig.BUS_CATALOG[GameConfig.selected_bus_index]
	max_engine_force = spec["power"]
	max_steer_angle = spec["steer_max"]
	steer_speed = GameConfig.steer_sensitivity
	set_bus_design(GameConfig.selected_bus_index)

func _unhandled_input(event: InputEvent) -> void: 
	if not can_drive:
		return

	if event.is_action_pressed("gear_up"):
		gear_index = clampi(gear_index + 1, 0, GEAR_NAME.size() - 1)
		current_gear = GEAR_NAME[gear_index]
	elif event.is_action_pressed("gear_down"):
		gear_index = clampi(gear_index -1, 0, GEAR_NAME.size() -1)
		current_gear = GEAR_NAME[gear_index]

func _physics_process(delta: float)->void:
	if not can_drive:
		engine_force = 0.0
		brake = max_brake_force
		is_braking = true
		return

	current_speed_kmh = linear_velocity.length()*3.6

	var steer_input := Input.get_axis("steer_right","steer_left")
	steering = move_toward(steering,steer_input*max_steer_angle,steer_speed*delta)
	
	var gas:= Input.get_action_strength("accelerate")
	var foot_brake := Input.get_action_strength("brake_reverse")
	is_braking = false

	if gas > 0.0 and gear_index != 1:
		var gear_cap: float = GEAR_MAX_SPEED[gear_index]
		var torque_mult: float = GEAR_TORQUE[gear_index]
		var direction := -1.0 if gear_index == 0 else 1.0
		engine_force = (direction * gas * max_engine_force * torque_mult * power_multiplier) if current_speed_kmh < gear_cap else 0.0

	#added a new node BusVitals (the essential physics of the bus) throttle the engine when overheating or cut power to 0.0 when out of diesel without indian-bus.gd so it doesnt overload it.
	
	else:
		engine_force = 0.0
	
	if foot_brake > 0.0:
		brake = foot_brake * max_brake_force
		is_braking = true  
	elif Input.is_action_pressed("handbrake"):
		engine_force = 0.0
		brake = max_brake_force * 1.8
		is_braking = true
	else:
		brake = 4.0
		is_braking = false


func set_bus_design(design_index: int) -> void:
	var designs := get_node_or_null("BusDesigns")
	if not designs:
		return
	for i in designs.get_child_count():
		designs.get_child(i).visible = (i == design_index)
