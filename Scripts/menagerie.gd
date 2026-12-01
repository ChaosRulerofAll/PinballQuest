extends Node3D


var GameMaster : Node3D

# All states
enum BossState {None, Arriving, Active, Defeated, Victorious}
# Current State
var state : BossState = BossState.None

var CurrentBoss : Node3D = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameMaster = get_tree().root.find_child("GameMaster", true, false)
	for child in self.get_children():
		child.process_mode = Node.PROCESS_MODE_DISABLED


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Start of the Boss State
	#if (state == BossState.None):
		#pass
	#
	#elif (state == BossState.Arriving):
		#pass
	#
	#elif (state == BossState.Active):
		#pass
	#
	#elif (state == BossState.Defeated):
		#pass
	#
	#elif (state == BossState.Victorious):
		#pass
	pass # Pass is here <-------------------------------------

## State transitions and callbacks
func TriggerBoss() -> void:
	if (state == BossState.None):
		state = BossState.Arriving
		var ChosenBoss = randi_range(0, self.get_child_count() - 1)
		CurrentBoss = get_child(ChosenBoss)
		CurrentBoss.process_mode = Node.PROCESS_MODE_INHERIT
		CurrentBoss.StartArrivingAnimation()

func ArrivingAnimationFinished() -> void:
	GameMaster.BossHasArrived()
	state = BossState.Active

func BallSunk() -> void:
	if (state == BossState.Active):
		state = BossState.Victorious
		CurrentBoss.StartVictoriousAnimation()

func VictoriousAnimationFinished() -> void:
	state = BossState.None
	CurrentBoss.process_mode = Node.PROCESS_MODE_DISABLED
	CurrentBoss = null
	GameMaster.BossEndingComplete()

func BossDefeated() -> void:
	if (state == BossState.Active):
		state = BossState.Defeated
		CurrentBoss.StartDefeatedAnimation()

func DefeatedAnimationFinished() -> void:
	state = BossState.None
	CurrentBoss.process_mode = Node.PROCESS_MODE_DISABLED
	CurrentBoss = null
	GameMaster.BossEndingComplete()

func AddPoints(points: int) -> void:
	GameMaster.AddScore(points)
