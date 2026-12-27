class_name BarrelBaseState extends State

@export var actor       : Barrel
@export var anim_sprite : AnimatedSprite2D

@onready var floor_checker = $"../../FloorChecker"
@onready var ladder_top_checker = $"../../LadderTopChecker"
@onready var ladder_bot_checker = $"../../LadderBotChecker"
@onready var floor_r_checker = $"../../RayCastFloorR"
@onready var floor_l_checker = $"../../RayCastFloorL"

