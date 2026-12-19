extends Enemy

@export var groundCast:RayCast2D
@export var airCast:RayCast2D
@export var HC:HealthComponent

var tick :float= 0

var iTick : int = 0

var light:bool = true

var targetX :float= 0
var targetY :float= -1

func _process(delta):
	iTick+=1
	if iTick == (30) && light == true:
		setLight(0.0)
		$AnimatedSprite2D.play("unlit")
		$GlowParticle.hide()
		#SoundManager.playSound("enemy/firefly/lightOff",global_position,0.1,0.05)
		light = false
	if iTick == (60) && light == false:
		setLight(1.0)
		$AnimatedSprite2D.play("lit")
		$GlowParticle.show()
		#SoundManager.playSound("enemy/firefly/lightOn",global_position,0.1,0.05)
		light = true
		iTick = 0
	
	var vel = getVelocity()
	
	if tick > 0.016:
		targetX = (randi() % 3) - 1
		targetY = (randi() % 3) - 1
		tick -= 0.016
	
	if getPlayerDistance()<25:
		
		targetX = (position.x-GlobalRef.player.position.x)*0.5
		targetY = (position.y-GlobalRef.player.position.y)*0.5
		if randi()%15==0:
			SoundManager.playVariatedSound("enemy/firefly/idle",global_position,2,1.0,0.2)
	
	if !groundCast.is_colliding():
		targetY = 1
	if airCast.is_colliding():
		targetY = -1
	
	if getSurface() < 8.0:
		if !GlobalRef.isNight():
			targetY = -1.2
			
	
	var l = 1 - pow(2, ( -delta/3.803 ) )
	vel = Vector2( lerp(vel.x,targetX * 100,l), lerp(vel.y,targetY * 100,l*2.0)  )
	
	setVelocity(vel)
	move_and_slide()
	
	tick += delta
	
	groundCast.target_position = Vector2(0,64).rotated( (PI/2) * getQuad(self) )
	airCast.target_position = Vector2(0,20).rotated( (PI/2) * getQuad(self) )
	
	if getWater() > 0.5:
		HC.damage(1)
	
