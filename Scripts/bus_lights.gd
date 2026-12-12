extends Node3D

@export  var bus: VehicleBody3D

@onready var headlights: Node3D = get_node_or_null("HeadLights")
@onready var brake_left: Node3D = get_node_or_null("BrakeLeft")
@onready var brake_right: Node3D = get_node_or_null("BrakeRight")
@onready var reverse_light: Node3D = get_node_or_null("ReverseLight")


func _process(delta: float) -> void:
	if not bus:
		return
	
	if headlights:
		headlights.visible = bus.headlights_on

	if brake_left:
		brake_left.visible = bus.is_braking

	if brake_right:
		brake_right.visible = bus.is_braking

	if reverse_light:
		reverse_light.visible = (bus.gear_index == 0)


