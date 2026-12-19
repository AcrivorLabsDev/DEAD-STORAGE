class_name BackroomDaySummary
extends MenuScreen
## Shows the day's settlement before the player returns to the auction.

var _next: Button


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	make_layout("DAY_SUMMARY_TITLE", 420.0, Color("#171310"))
	make_label("BACKROOM_WEEK_DAY", body).text %= [RunState.week, RunState.day]
	make_label("DAY_SUMMARY_EARNED", body).text %= RunState.liquidation_earnings()
	make_label("DAY_SUMMARY_CASH", body).text %= RunState.cash
	make_label("DAY_SUMMARY_BOXES", body).text %= RunState.backroom_inventory.get("boxes", []).size()
	_next = make_button("DAY_SUMMARY_NEXT", body, _continue)
	_first_focus = _next
	restore_focus.call_deferred()


func _continue() -> void:
	if SceneRouter.open_next_auction() == OK:
		_next.disabled = true
