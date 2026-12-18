extends Node

@onready var parent = get_parent()
@onready var planet = get_parent().get_parent().get_parent()

var checkTick :int = 0
var checkRand :int = 0

func _ready():
	checkRand = randi() % 10

func _process(delta):
	if checkTick % 20 == checkRand:
		var tile = planet.posToTile(parent.position)
		if tile == null: # delete if enemy goes outside planet boundaries
			CreatureData.creatureDeleted(parent)
			set_process(false)
			#process_mode=Node.PROCESS_MODE_DISABLED
			return 
		
		var chunk = Vector2(int(tile.x)/8,int(tile.y)/8)
		if !planet.chunkDictionary.has(chunk):
			set_process(false)
			CreatureData.creatureDeleted(parent)
			#process_mode=Node.PROCESS_MODE_DISABLED
		#else:
			#set_process(true)
			#process_mode=Node.PROCESS_MODE_ALWAYS
	checkTick += 1
