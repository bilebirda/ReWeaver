extends Node
class_name HealthComponent

## COOL EXPORTS ##

#@export_category("Main")
#self explanitory 
@export var maxHealth :int= 100##haha minor spelling mistake dumbass

#var maxHunger :int= 100

#var hunger :int= 0
var health :int= 0
@export var knockbackResist :float = 1.0## simple knockback multiplier
@export var defense :int = 0


@export var loottable :Loot## list of items enemy will drop
@export var moneyToDrop :int = 0

@export var statusImmunities :Array[String] = []

@onready var parent = get_parent()
@export var isPlayer :bool = false
@export var deleteOnDeath :bool = true

signal healthChanged
signal smacked
signal statusUpdated
signal died

# status stuff
var statusEffects :Array[StatusEffect] = []

@export var damageTypeImmunities :Array = []## Used for being immune to certain types of damage hitbox

var god :bool= false## prevents damage and knockback if true

var alreadyDead :bool = false

@export_category("Sounds")
var idleTick:int=0
@export var idleSound:String= "null" ##Sound location relative to "enemy" folder. Example location: "praffin/idle" 
@export var idleSoundCount:int= 4 ##Number of idle sounds (0 - x)
@export var idleVolume:float= 1.0 ##Linear volume
@export var idlePitch:float= 0.2 ##Random pitch
@export var idleChance:float= 0.2 ##Chance to play idle sound. 0.0 = 0%, 1.0 = 100%
@export var idleRate:int= 100 ##Time between idle sound rolls in ticks. Bigger number = longet time

@export var hurtSound:String= "null" 
@export var hurtSoundCount:int= 4
@export var hurtVolume:float= 1.0
@export var hurtPitch:float= 0.2
@export var baseHurtVolume :float = 0.5 ##Volume of the base hurt sound

@export var deathSound:String= "null"
@export var deathSoundCount:int= 1
@export var deathVolume:float= 1.0
@export var deathPitch:float= 0.2
@export var baseDeathVolume :float = 0.5 ##Volume of the base death sound

@export_category("Blood")
@export var showBlood :bool= false ##Whether or not to show blood
@export var bloodColor :Color=Color(1.0, 1.0, 1.0) ##Color of blood
#@export var bloodAmount :int= 10 ##Amount of blood particles
@export var glowingBlood :bool= false ##Should the blood glow
@onready var blood = preload("res://object_scenes/entity/components/blood.tscn")

func bleed(damage:int,splash:bool):
	if not (Options.options["blood"] and showBlood):
		return
	var ins = blood.instantiate()
	
	ins.amount = min(damage, 15)
	if glowingBlood:
		ins.z_index=3
	if damage >= 5 or splash:#splash is only shown if damage > 5 or is lethal
		ins.splash = true
	ins.position = get_parent().position
	ins.rotation = GlobalRef.camera.rotation
	ins.modulate = bloodColor
	get_parent().get_parent().add_child(ins)

func _ready():
	health = maxHealth
	#if parent == Player:
		#hunger = maxHunger
	statusEffects = []

func heal(amount, hungerAmount):
	if isPlayer:
		amount = Stats.getBonusHealing(amount)
		#hunger += hungerAmount
		#hunger = min(hunger,maxHunger)
	
	health += amount
	health = min(health,maxHealth)
	
	if isPlayer:
		Indicators.damnPopup(amount,parent.global_position,"healPlayer")
		#Indicators.damnPopup(hungerAmount,parent.global_position,"hunger")
	else:
		Indicators.damnPopup(amount,parent.global_position,"heal")
	
	emit_signal("healthChanged")

func damage(amount,area:Hurtbox=null,hitCrit:bool=false,source:String="idk",type:int=0):
	
	if hurtSound!="null":
		SoundManager.playVariatedSound("enemy/"+hurtSound,parent.global_position,hurtSoundCount,hurtVolume,hurtPitch)
	if isPlayer:
		if parent.dead:
			return
		# scan for confusion
		if Stats.specialProperties.has("inflictConfusion") and is_instance_valid(area):
			if randi() % 5 == 0: # 20% chance
				var node :Enemy= null
				if area.get_parent() is Enemy:
					node = area.get_parent()
				else:
					node = area.get_parent().get_parent()
				if is_instance_valid(node) and node is Enemy:
					if is_instance_valid(node.healthComp):
						node.healthComp.inflictStatus("confused",20.0)
	
	if god:
		return
	
	SoundManager.playSound("enemy/attackEnemy",parent.global_position,baseHurtVolume,0.2)
	
	var trueAmount = amount
	var def = defense

	if checkIfHasEffect("fragile"):
		def /= 2
	if checkIfHasEffect("tough"):
		def += 5
	
	if area != null:
		if area.ignoreDefense:
			def = 0
	
	trueAmount -= def
	trueAmount = max(trueAmount,1)
	
	var peebus :String = ""
	
	if hitCrit:
		trueAmount *= 2
		peebus = "critEnemy"
	
	if damageTypeImmunities.has(type):
		SoundManager.playSound("mining/mineFail",parent.global_position,0.7,0.05)
		trueAmount = 0 # CANCEL all damage if immune
	
	health -= trueAmount
	health = max(health,0)
	
	if isPlayer:
		Indicators.damnPopup(trueAmount,parent.global_position,"player")
	else:
		Indicators.damnPopup(trueAmount,parent.global_position,peebus)
	
	emit_signal("healthChanged")
	emit_signal("smacked")
	
	
	if health <= 0:
		bleed(trueAmount,true)
		die(source)
	else:
		bleed(trueAmount,false)


func damagePassive(amount,source:String="idk"): # does damage while ignoring defense
	
	if isPlayer:
		if parent.dead:
			return
	
	var trueAmount = amount
	trueAmount = max(trueAmount,1)
	
	health -= trueAmount
	health = max(health,0)
	
	if isPlayer:
		Indicators.damnPopup(trueAmount,parent.global_position,"player")
	else:
		Indicators.damnPopup(trueAmount,parent.global_position)
	
	emit_signal("healthChanged")
	
	if health <= 0:
		die(source)

func dealKnockback(amount:float,dir:Vector2,mult:float):
	
	if god:
		return
	
	if isPlayer and Stats.specialProperties.has("knockbackImmune"):
		return
	
	var q = getWorldPosition()
	dir = dir.rotated(-q*(PI/2)).normalized()
	var b = (int(dir.x > 0.0) * 2) - 1
	var newDir = Vector2(amount * b * mult,amount * -2 * sqrt(mult))
	newDir = newDir.rotated(q*(PI/2))
	
	if knockbackResist > 0.0:
		parent.velocity = newDir * knockbackResist
	if isPlayer:
		parent.beingKnockedback = true
		if Network.isMultiplayerGame:
			Network.send_p2p_packet(0,{"packetType":"knockbackPlayer",
			"position":parent.position,"velocity":parent.velocity})
	
func die(source:String="idk"):
	
	if deleteOnDeath:
		SoundManager.playSound("enemy/killSquish",parent.global_position,baseDeathVolume, 0.1 )
		if deathSound!="null":
			SoundManager.playVariatedSound("enemy/"+deathSound,parent.global_position,deathSoundCount,deathVolume,deathPitch)
	emit_signal("died")
	
	if isPlayer:
		clearAllStatus()
		parent.dieAndRespawn()
		
		var chatName = "Player"
		var chatmsg = ""
		if Network.isMultiplayerGame:
			chatName = Steamworks.steam_username
		
		if source != "idk":
			chatmsg = chatName + " died from: " + source
		else:
			chatmsg = chatName + " died"
			
		GlobalRef.sendError(chatmsg)
		if Network.isMultiplayerGame:
			Network.send_p2p_packet(0,{"packetType":"chatMessage","text":chatmsg,"type":"red"})
			Network.send_p2p_packet(0,{"packetType":"playerDie"})
		
		var moneyLost = int(PlayerData.money * 0.3)
		PlayerData.loseMoney(moneyLost)
		if moneyLost > 0:
			GlobalRef.sendError("You lost " + str(moneyLost) + " monies")
		return
	
	if deleteOnDeath:
		if !alreadyDead:
			rollDrops()
			rewardMoney()
	
	alreadyDead = true
	
	if deleteOnDeath:
		CreatureData.creatureDeleted(parent)

func forceDrops():
	rollDrops()
	rewardMoney()

func getWorldPosition():
	var angle1 = Vector2(1,1)
	var angle2 = Vector2(-1,1)
		
	var dot1 = int(parent.position.dot(angle1) >= 0)
	var dot2 = int(parent.position.dot(angle2) > 0) * 2
	
	
	return [0,1,3,2][dot1 + dot2]

func rollDrops():
	if loottable == null:
		return
	
	var drops :Array[LootItem] = loottable.getLoot()
	for loot in drops:
		dropItem(loot.id,loot.amount)

func dropItem(itemID,amount):
	if itemID == -1:
		return
	var ins = BlockData.groundItemScene.instantiate()
	ins.itemID = itemID
	ins.amount = amount
	ins.position = parent.position
	ins.droppedByEnemy = true
	parent.get_parent().call_deferred("add_child",ins)

func inflictStatus(effect:String,seconds:float):
	if statusImmunities.has(effect): # return if immune to status
		return
	
	for i in statusEffects: # check if already has effect, set time if does
		if is_instance_valid(i):
			if i.name == effect:
				i.time = seconds
				return
	
	# add new effect
	var f := "res://object_scenes/specialResource/statusEffects/resources/"
	var s = load(f + effect + ".tres").duplicate()
	s.time = seconds
	s.name = effect
	s.healthComponent = self
	
	if s.particle != null: # particle effect stuff
		s.p = s.particle.instantiate()
		s.p.hc = self
		add_child(s.p)
	
	statusEffects.append( s )
	s.onInfliction()
	emit_signal("statusUpdated")
	Stats.emit()
	if isPlayer:
		GlobalRef.hotbar.updateStatus()

func clearAllStatus():
	for effect in statusEffects:
		effect.time = -10.0

func _process(delta):
	if idleSound!="null":
		idleTick+=1
		if idleTick%idleRate==0 and randf()<idleChance:
			SoundManager.playVariatedSound("enemy/"+idleSound,parent.global_position,idleSoundCount,idleVolume,idlePitch)
			idleTick=0
	var names = []
	for effect in statusEffects:
		if effect.time <= 0.0 and is_instance_valid(effect):
			effect.onGone()
			statusEffects.erase(effect)
			emit_signal("statusUpdated")
		if is_instance_valid(effect):
			names.append(effect.name)
			effect.proc(delta)
			for i in effect.incompatibleEffects:
				if checkIfHasEffect(i):
					effect.time = -10.0
					continue

func checkIfHasEffect(effect:String):
	for i in statusEffects:
		if is_instance_valid(i):
			if i.name == effect:
				return true
	return false

func getWorld():
	if isPlayer:
		return parent.getBodyOn()
	return parent.get_parent().get_parent()

func getHealthPercent():
	return float(health)/float(maxHealth)

func rewardMoney():
	if moneyToDrop <= 0:
		return
	var moneyRand = moneyToDrop + randi_range(-2,2)
	PlayerData.addMoney(max(moneyRand,1))
	Indicators.moneyPopup(max(moneyRand,1),parent.global_position)
