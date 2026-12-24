extends Node

signal changed
signal equipped_changed

var counts := {}
var found := {}
var equipped := ""

func count(id: String) -> int:
	return counts.get(id, 0)

func is_found(id: String) -> bool:
	return found.get(id, false)

func add(id: String, amount: int) -> void:
	counts[id] = count(id) + amount
	found[id] = true
	changed.emit()

func use_one(id: String) -> bool:
	if count(id) <= 0:
		return false
	counts[id] = count(id) - 1
	changed.emit()
	return true

#----Deduct money, only if it's enough to purchase--------
func spend(id: String, cost: int) -> bool:
	if count(id) < cost:
		return false
	counts[id] = count(id) - cost
	changed.emit()
	return true
#---------------------------------------------------------
func equip(id: String) -> void:
	if not is_found(id):
		return
	equipped = id
	equipped_changed.emit()
	
