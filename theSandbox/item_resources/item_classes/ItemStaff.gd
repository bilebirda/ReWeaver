extends Item
class_name ItemStaff

@export var summoningObject :PackedScene
@export var delay :float = 0.0##Delay between shot
@export var ejectPower :int = 0##Speed of projectiles

@export var emissiveTex :Texture2D 

@export var manaCost :int = 10

@export var useStaffOffset :bool = true##If 'on' - slightly offsets the summoned projectile position

@export var addPlayerSpeed :bool = false

@export_category("Sounds")
@export var summonSound :String="items/staffUse"
@export var summonVolume :float=1.0
@export var summonPitch :float=0.1

@export var manaSound :String="items/staffOutofMana"
@export var manaVolume :float=1.0
@export var manaPitch :float=0.0
