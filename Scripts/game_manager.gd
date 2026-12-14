extends Node

enum RouteState {PLANNING, DRIVING, COMPLETED}
#Signals let GameManager broadcast updates to HUD without needing a direct HUG reference signal 
signal status_updated(rupees: int, passengers: int, message: String)
signal route_started(from_station_name: String, to_station_name: String, total_km: float)
signal route_completed (destination: String, Reward: int)

signal checkpoint_saved(location_name: String)

@export var bus: VehicleBody3D
@export var start_place := "Ringalpani"
@export var destination_place := "Dharchaula"
@export var route_distance_km := 2.0
@export var completion_reward := 500
@export var fall_respawn_y := -25.0       #Below this height the bus counts as fallen into a khai (trench)
@export var fall_penalty_rupees := 50     #The fees to be payed if the bus falls as Towing fee

var state := RouteState.PLANNING
var rupees := 0
var passengers := 0
var total_distance_km := 0.0
var last_checkpoint: Transform3D

func _ready() -> void:
	if bus:
		last_checkpoint = bus.global_transform
		bus.can_drive = false
	_emit_status("Enter your route cities and press Start.")

func _process(delta: float) -> void:
	if state != RouteState.DRIVING or not bus:
		return

	total_distance_km += (bus.linear_velocity.length()*delta/1000.0)

#if total distance km is removed because i changed the ending fundament of the game from distance travel target to position parking

	if bus.global_position.y < fall_respawn_y:
		_respawn_bus("Fell in trench (Khai)! ₹%d towing fee" % fall_penalty_rupees, true)

func _unhandled_input(event: InputEvent) -> void:
	if state == RouteState.DRIVING and event.is_action_pressed("respawn"):
		_respawn_bus("Reset to last checkpoint.",false)

func start_route(from_name: String, to_name: String, distance_km: float) -> void:
	var clean_from := from_name.strip_edges()
	var clean_to := to_name.strip_edges()
	start_place = clean_from if not clean_from.is_empty() else "Ringalpani"
	destination_place = clean_to if not clean_to.is_empty() else "Dharchaula"
	route_distance_km = maxf(0.2, distance_km)

	total_distance_km = 0.0
	state = RouteState.DRIVING
	if bus:
		bus.can_drive = true
		last_checkpoint = bus.global_transform

	route_started.emit(start_place, destination_place, route_distance_km)
	_emit_status("%s -> %s (%.1fkm)" % [start_place, destination_place, route_distance_km])

func finish_route() -> void:
	state = RouteState.COMPLETED
	rupees += completion_reward
	if bus:
		bus.can_drive = false
	route_completed.emit(destination_place, completion_reward)
	_emit_status("Reached %s! +₹%d bonus" % [destination_place, completion_reward])

func get_remaining_km() -> float:
	return maxf(0.0, route_distance_km - total_distance_km)

func add_trip_earning(earned_rupees: int, boarded: int, stop_name: String) -> void:
	rupees += earned_rupees
	passengers += boarded
	if bus:
		last_checkpoint = bus.global_transform
		checkpoint_saved.emit(stop_name)
	_emit_status("Boarded %d at %s (+₹%d)" % [boarded, stop_name, earned_rupees])

func _respawn_bus(_reason: String, apply_penalty: bool) -> void:
	if not bus:
		return
	if apply_penalty:
		rupees = maxi(0, rupees - fall_penalty_rupees)

	var target_transform := last_checkpoint.translated(Vector3(0.0, 0.6, 0.0))

	var body_rid := bus.get_rid()

	PhysicsServer3D.body_set_state(body_rid, PhysicsServer3D.BODY_STATE_TRANSFORM, target_transform)
	PhysicsServer3D.body_set_state(body_rid, PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(body_rid, PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(body_rid, PhysicsServer3D.BODY_STATE_SLEEPING, false)


func _emit_status(message: String) -> void:
	status_updated.emit(rupees, passengers, message)





