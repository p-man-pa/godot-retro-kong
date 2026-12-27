class_name Barrel extends CharacterBase

@onready var anim_sprite = $AnimatedSprite2D

enum BarrelTypes { NormalRoll, NormalDrop, BlueRoll, BlueDrop }
enum DeployTypes { Drop, Roll }
enum WildTypes
{
	WildL1First = 1,
	WildL2First,
	WildL3First,
	WildType1,
	WildType2,
	WildType3,
	WildBomb,
	WildBombTransitional
}

var type_roll   : BarrelTypes
var type_drop   : BarrelTypes
var deploy_type : DeployTypes
var wild_type   : WildTypes

var number       : int  = 0
var points       : int:
	get:
		return 100
		
func _init():
	randomize()
	
	# limit the number of barrels on the screen
	if Global.barrels_deployed < Global.barrels_max:

		# add a barrel to the board
		Global.barrels_deployed += 1
		Global.barrels_thrown += 1
		number = Global.barrels_thrown
		
		# check if we drop or roll the barrel
		if WildBarrelCheck() == true:
			deploy_type = DeployTypes.Drop
		else:
			deploy_type = DeployTypes.Roll
		
		# every 8th barrel is blue
		if Global.barrels_thrown == 1 or (Global.barrels_thrown % 8) == 0:
			type_drop = BarrelTypes.BlueDrop
			type_roll = BarrelTypes.BlueRoll
		else:
			type_drop = BarrelTypes.NormalDrop
			type_roll = BarrelTypes.NormalRoll
			
func _ready():
	super()
	Global.player_die.connect(kill)
	Global.stage_finished.connect(kill)

# determines if kong should throw a crazy or normal barrel
func WildBarrelCheck() -> bool:
	var randMax = 15    # default is 15, 0 is always crazy
 
	# barrel 1 is always dropped
	if (number == 1):
	
		# determine the type of crazy barrel we are throwing
		if (Global.level == 1):
			wild_type = WildTypes.WildL1First
		elif (Global.level == 2):
			wild_type = WildTypes.WildL2First
		else:
			wild_type = WildTypes.WildL3First
		
		return true

	# barrel 2 and 3 are never crazy, all other barrels have a 1 in 16 chance of being crazy
	if (number > 3):
		var rnd = randi() % randMax  # random integer between 0 and randMax
		
		# if rnd is zero, deploy crazy barrel
		if rnd == 0:

			# if the last wild barrel left the screen or was smashed before reaching 
			# the lowest girder then kong will throw a Bomb Transitional Barrel which 
			# drops one girder lower than the last girder hit by a wild barrel, then 
			# it will transition to a regular wild barrel
			# TODO: NOT SURE HOW TO DO THIS YET, SO DO THIS LATER
			#if (Last Girder Hit != Bottom Girder):
			#	drop bomb barrel to girder after last hit
			#else:
			
			if (Global.LevelNumber >= 0 and Global.LevelNumber <= 33):
				match Global.InternalDifficulty:
					1, 2: wild_type = WildTypes.WildType1 
					3, 4: wild_type = WildTypes.WildType2
					_:    wild_type = WildTypes.WildType3
			elif (Global.LevelNumber >= 34 and Global.LevelNumber <= 66):
				match Global.InternalDifficulty:
					1:    wild_type = WildTypes.WildType1 
					2, 3: wild_type = WildTypes.WildType2
					_:    wild_type = WildTypes.WildType3
			elif (Global.LevelNumber >= 67 and Global.LevelNumber <= 99):
				match Global.InternalDifficulty:
					1, 2: wild_type = WildTypes.WildType2 
					_   : wild_type = WildTypes.WildType3
			else: # Global.LevelNumber >= 100
				match Global.InternalDifficulty:
					1 : wild_type = WildTypes.WildType2 
					_ : wild_type = WildTypes.WildType3
			
			return true

	return false;

func _on_area_2d_area_entered(area):
	if area.is_in_group("oil"):
		if type_drop == BarrelTypes.BlueDrop:
			Global.deploy_fireball.emit()
		kill()

func kill():
	Global.barrels_deployed -= 1
	queue_free()

func _on_visible_on_screen_notifier_2d_screen_exited():
	kill()

func freeze(should_freeze: bool):
	super(should_freeze)
	if frozen:
		anim_sprite.pause()
	else:
		anim_sprite.play()
