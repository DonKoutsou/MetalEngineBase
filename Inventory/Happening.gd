@tool
extends Resource
class_name Happening

@export var HappeningName : String
@export var Stages : Array[HappeningStage]
@export var StrayBranches : Array[HappeningStage]
@export var StrayOptions : Array[Happening_Option]
@export var HappeningAppearance : GameStage
@export var Special : bool = false
@export var CrewRecruit : bool = false

##If this is filled the event will only be added to the spot names like that
@export var MandatoryLocaiton : String = ""
var PickedBy : Array

@export var AllowedAppearances : int = 1

static var WorldSize : float = 0
#
#static var Specials : Array[Happening]
#
#func _init() -> void:
	#call_deferred("CheckIfSpecial")
	#
#func CheckIfSpecial() -> void:
	#if (Special):
		#Specials.append(self)

func SkipStory(Instigator : Node) -> void:
	var droneOptions : Array[Drone_Happening_Option] = []
	for g in Stages:
		SkipStage(g, Instigator, droneOptions)
	for g in droneOptions:
		g.OptionOutCome(Instigator)

func SkipStage(stage : HappeningStage, Instigator : Node, droneOptions : Array[Drone_Happening_Option]) -> void:
	for Opt in stage.Options:
		if (Opt is Drone_Happening_Option):
			if (!Opt in droneOptions):
				droneOptions.append(Opt)
		if (Opt.Branch != null):
			SkipStage(Opt.Branch, Instigator, droneOptions)

#We are going upward so size is a negative number
static func OnWorldGenerated(Size : float) -> void:
	WorldSize = Size

static func GetStageForYPos(YPos : float) -> Happening.GameStage:
	var GameSt : Happening.GameStage
	
	if (YPos < 0.8 * WorldSize):
		GameSt = Happening.GameStage.LATE
	elif (YPos < 0.6 * WorldSize):
		GameSt = Happening.GameStage.SEMI_LATE
	elif (YPos < 0.4 * WorldSize):
		GameSt = Happening.GameStage.MID
	elif (YPos < 0.2 * WorldSize):
		GameSt = Happening.GameStage.SEMI_EARLY
	else:
		GameSt = Happening.GameStage.EARLY
	
	#print("Position {0} stage = {1}".format([YPos, Happening.GameStage.keys()[GameSt]]))
	return GameSt

enum GameStage
{
	EARLY,
	SEMI_EARLY,
	MID,
	SEMI_LATE,
	LATE,
	ANY
}
