extends VehicleBody3D

@export_group("Bus Power & Speed")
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

func _ready()->void:
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM 
	center_of_mass = custom_centre_of_mass  



func _physics_process(delta: float)->void:
	if not can_drive:
		engine_force = 0.0
		brake = max_brake_force
		return

	current_speed_kmh = linear_velocity.length()*3.6
	var forward_speed := linear_velocity.dot(transform.basis.z)
	var steer_input := Input.get_axis("steer_right","steer_left")
	steering = move_toward(steering,steer_input*max_steer_angle,steer_speed*delta)
	var throttle:= Input.get_axis("brake_reverse","accelerate")
	if throttle > 0.0:
		if current_speed_kmh < max_speed_kmh:
			engine_force=throttle*max_engine_force
		else:
			engine_force = 0.0
		brake = 0.0
	elif throttle < 0.0:
		if forward_speed > 1.0:
			engine_force = 0.0
			brake = abs(throttle)*(max_brake_force)
		else:
			engine_force = throttle*(max_engine_force*reverse_power_ratio)
			brake=0.0 
	else:
		engine_force = 0.0		
		brake = 5.0

	if Input.is_action_pressed("handbrake"):
		engine_force = 0.0
		brake = max_brake_force * 1.8
	_update_gear(throttle, forward_speed)

func _update_gear(throttle: float, forward_speed: float) ->void:
	if throttle < 0.0 and forward_speed <= 1.0:
		current_gear = "R"
	elif current_speed_kmh < 2.0 and abs(throttle) < 0.1:
		current_gear = "N"

	elif current_speed_kmh < 18.0:
		current_gear = "1"
	elif current_speed_kmh < 35.0:
		current_gear = "2"
	elif current_speed_kmh < 50.0:
		current_gear = "3"
	else:
		current_gear = "4"




