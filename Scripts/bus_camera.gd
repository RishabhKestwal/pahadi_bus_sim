extends Node3D

@export var target: Node3D
@export var chase_offset:= Vector3(0.0, 4.5, -10.5)
@export var follow_smoothness:=6.0

var cabin_marker:Node3D
var in_cabin_view:=false

func _ready()->void:
	if target:
		cabin_marker=target.get_node_or_null("CabinCamMarker")

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("camera_angle"):
		in_cabin_view = not in_cabin_view

func _physics_process(delta:float)->void:
	if not target:
		return

	if in_cabin_view and cabin_marker:
		global_transform = cabin_marker.global_transform
	else:
		var desired_pos := target.global_transform*chase_offset
		global_position=global_position.lerp(desired_pos, follow_smoothness*delta)
		look_at(target.global_position + Vector3(0.0, 2.0, 0.0), Vector3.UP)