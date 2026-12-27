class_name FireFoxBaseState extends State

@export var actor : CharacterBody2D

@onready var floor_ray          = $"../../Direction/RayCastFloor"
@onready var floor_checker      = $"../../FloorChecker"
@onready var ladder_top_checker = $"../../LadderTopChecker"
@onready var ladder_bot_checker = $"../../LadderBotChecker"
