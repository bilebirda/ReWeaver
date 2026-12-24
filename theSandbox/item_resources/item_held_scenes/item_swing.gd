extends itemHeldClass

@onready var rotOrigin = $holder

var rotSpeed = 1.0

var swingOut = false

func onEquip():
	Stats.updatedStats.connect( getData )
	getData()
	visible = false

func onFirstUse():
	if swingOut:
		return
	rotOrigin.rotation_degrees = -80.0
	visible = true
	swingOut = true
	mm()
	$holder/Hurtbox/CollisionShape2D.call_deferred("set_disabled",false)
	
func onUsing(delta):
	visible = true
	
	if $holder/Hurtbox/CollisionShape2D.disabled:
		$holder/Hurtbox/CollisionShape2D.call_deferred("set_disabled",false)
	
	rotOrigin.rotation_degrees += rotSpeed * delta * 60.0
	if rotOrigin.rotation_degrees > 80:
		if !clickUsage:
			rotOrigin.rotation_degrees = -80.0
			mm()
		else:
			swingOut = false
			turnOff()

func onNotUsing(delta):
	if swingOut:
		rotOrigin.rotation_degrees += rotSpeed * delta * 60.0
		if rotOrigin.rotation_degrees > 80:
			swingOut = false
			turnOff()
	else:
		turnOff()

func turnOff():
	visible = false
	$holder/Hurtbox/CollisionShape2D.disabled = true


func mm():
	$holder/Hurtbox.shuffleId()

func getData():
	$holder/Hurtbox.damage =  Stats.getMeleeDamage(itemData.damage)
	$holder/Hurtbox.knockback = itemData.knockbackMult + Stats.getBonusKnockback()
	rotSpeed = itemData.animSpeed * Stats.getAttackSpeedMult()
	var empty :Array[StatusInflictor] = []
	$holder/Hurtbox.statusInflictors = empty
	$holder/Hurtbox.statusInflictors += itemData.statusInflictors
	$holder/sprite.texture = itemData.texture
	
	if Stats.specialProperties.has("firecharm"):
		var status = StatusInflictor.new()
		status.effectName = "burning"
		status.seconds = 5
		status.chance = 25
		$holder/Hurtbox.statusInflictors.append(status)
	if Stats.specialProperties.has("poisoncharm"):
		var status = StatusInflictor.new()
		status.effectName = "poison"
		status.seconds = 5
		status.chance = 25
		$holder/Hurtbox.statusInflictors.append(status)
