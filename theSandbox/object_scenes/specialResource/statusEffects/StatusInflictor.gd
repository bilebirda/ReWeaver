extends Resource
class_name StatusInflictor



#enum effectEnum {BURNING=0,CONFUSED=1,FOCUSED=2,FRAGILE=3,FROZEN=4,GLOWING=5,GOOD_REGEN=6,
#NORMAL_REGEN=7,POISON=8,REGEN=9,SUFFOCATION=10,TP_SICKNESS=11,TOUGH=12,WET=13}
#
#@export var effect :effectEnum=-1 ##effect

@export var effectName :String= "" ##manual effect override
@export var seconds :float= 2.0

## out of 100 ##
@export var chance :int = 100

#func _ready():
	#if not effectName=="" or effect == -1:
		#return
	#match effect:
		#0:
			#effectName = "burning"
		#1:
			#effectName = "confused"
		#2:
			#effectName = "focused"
		#3:
			#effectName = "fragile"
		#4:
			#effectName = "frozen"
		#5:
			#effectName = "glowing"
		#6:
			#effectName = "goodRegen"
		#7:
			#effectName = "normalRegen"
		#8:
			#effectName = "poison"
		#9:
			#effectName = "regen"
		#10:
			#effectName = "suffocating"
		#11:
			#effectName = "teleportsickness"
		#12:
			#effectName = "tough"
		#13:
			#effectName = "wet"
