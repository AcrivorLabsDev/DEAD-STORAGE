extends Control
## Shows the auction handoff until the backroom scene arrives in M05.


func _ready() -> void:
	var lot_count: int = RunState.won_units.size()
	%Result.text = tr("AUCTION_EVENING_SUMMARY") % [lot_count, RunState.cash]
	%ReturnToTitle.pressed.connect(SceneRouter.return_to_title)
	%ReturnToTitle.grab_focus()
