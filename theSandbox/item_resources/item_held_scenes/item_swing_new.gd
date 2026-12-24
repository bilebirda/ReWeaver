extends itemHeldClass

var rotSpeed = 1.0

func onEquip():
	Stats.updatedStats.connect( getData )
	getData()
	visible = false

func onFirstUse():
	visible = true
	mm()
	$Hurtbox/CollisionShape2D.call_deferred("set_disabled",false)

func onUsing(delta):
	
	visible = true
	rotation = global_position.direction_to(get_global_mouse_position()).angle() - get_parent().get_parent().rotation

func onNotUsing(delta):
	turnOff()

func turnOff():
	visible = false
	$Hurtbox/CollisionShape2D.disabled = true

func mm():
	$Hurtbox.shuffleId()

func getData():
	$sprite.texture = itemData.texture
	$Hurtbox.damage =  Stats.getMeleeDamage(itemData.damage)
	$Hurtbox.knockback = itemData.knockbackMult + Stats.getBonusKnockback()
	rotSpeed = itemData.animSpeed * Stats.getAttackSpeedMult()
	var empty :Array[StatusInflictor] = []
	$Hurtbox.statusInflictors = empty
	$Hurtbox.statusInflictors += itemData.statusInflictors
	
	if Stats.specialProperties.has("firecharm"):
		var status = StatusInflictor.new()
		status.effectName = "burning"
		status.seconds = 5
		status.chance = 25
		$Hurtbox.statusInflictors.append(status)
	if Stats.specialProperties.has("poisoncharm"):
		var status = StatusInflictor.new()
		status.effectName = "poison"
		status.seconds = 5
		status.chance = 25
		$Hurtbox.statusInflictors.append(status)
