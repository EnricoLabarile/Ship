class_name InkTank
extends Node

# The bottle on the boat. It sucks in the fog around the boat, which becomes ink.
# How much ink there is = how many "Ink" there are in the Inventory: one per fog cell.

signal refused # the player tried to suck in fog, but the tank is full

@export var capacity := 500 # the most ink it holds: a full circle of fog is about 177
@export var suck_time := 0.6 # seconds to suck in one full circle

@export var hit_share := 0.25 # share of the ink lost at each hit (0.25 = a quarter)
@export var hit_least := 20 # a hit always spills at least this much, if there is any

var cells_to_suck: Array[Vector2i] = [] # fog on its way into the tank, the nearest first
var cells_per_second := 0.0
var cells_due := 0.0

@onready var fog = get_tree().get_first_node_in_group("fog")
@onready var boat: Node3D = get_parent()


func ink() -> int:
	return Inventory.count("Ink")


func room_left() -> int:
	return maxi(capacity - ink(), 0)


# Starts sucking in the fog around the boat. False = nothing happened (full, busy, or no fog here).
func suck() -> bool:
	if not cells_to_suck.is_empty():
		return false
	if room_left() == 0:
		refused.emit()
		return false
	
	cells_to_suck = fog.foggy_cells_near(boat.global_position, fog.charted_radius)
	if cells_to_suck.size() > room_left(): # not enough room for all: only the nearest ones
		cells_to_suck.resize(room_left())
	
	cells_per_second = cells_to_suck.size() / suck_time
	cells_due = 0.0
	return not cells_to_suck.is_empty()


# A hit spills some ink. True = there was ink, so the hearts are safe.
func spill() -> bool:
	if ink() == 0:
		return false
	var lost := maxi(int(ink() * hit_share), hit_least)
	Inventory.spend("Ink", mini(lost, ink()))
	return true


# Sucks in a few cells each frame, the farthest first, so the fog seems to run toward the boat.
func _process(delta: float) -> void:
	if cells_to_suck.is_empty():
		return
	cells_due += cells_per_second * delta
	var now: Array[Vector2i] = []
	while cells_due >= 1.0 and not cells_to_suck.is_empty():
		now.append(cells_to_suck.pop_back())
		cells_due -= 1.0
	if now.is_empty():
		return
	fog.clear_cells(now)
	Inventory.add("Ink", now.size())


# Every voyage starts with an empty tank (after sinking too) and the ink tool in hand.
func _ready() -> void:
	Inventory.spend("Ink", ink())
	Inventory.add("Ink", 0) # adds nothing, but makes the tool "found", so it can be equipped
	if Inventory.equipped == "":
		Inventory.equip("Ink")
