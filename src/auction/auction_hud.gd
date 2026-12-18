class_name AuctionHud
extends PanelContainer
## Presents late, native-resolution bid and travel information in the upper left.

const STATES: Dictionary[AuctionModel.State, StringName] = {
	AuctionModel.State.OPEN: &"AUCTION_OPEN",
	AuctionModel.State.GOING_ONCE: &"AUCTION_ONCE",
	AuctionModel.State.GOING_TWICE: &"AUCTION_TWICE",
	AuctionModel.State.SOLD: &"AUCTION_SOLD",
	AuctionModel.State.PASSED: &"AUCTION_UNSOLD",
}

var _device: int = -1

@onready var _state: Label = %State
@onready var _price: Label = %Price
@onready var _bidder: Label = %Bidder
@onready var _cash: Label = %Cash
@onready var _offer: Label = %Offer
@onready var _actions: HBoxContainer = %Actions
@onready var _bid_icon: TextureRect = %BidIcon
@onready var _bid_prompt: Label = %BidPrompt
@onready var _pass_icon: TextureRect = %PassIcon
@onready var _pass_prompt: Label = %PassPrompt
@onready var _progress: ProgressBar = %PassProgress


func _ready() -> void:
	Settings.changed.connect(_refresh_bindings)
	_refresh_bindings("", "")
	hide()


func travel_to(bay_number: int) -> void:
	_state.text = tr("AUCTION_WALK") % bay_number
	for control: Control in [_price, _bidder, _cash, _offer, _actions, _progress]:
		control.hide()
	show()


func update_lot(model: AuctionModel, bidder_key: StringName) -> void:
	var finished: bool = model.is_finished()
	_state.text = tr("AUCTION_WON") if model.state == AuctionModel.State.SOLD and model.high_bidder == AuctionModel.PLAYER_ID else tr(STATES[model.state])
	_price.text = tr("AUCTION_MONEY") % model.price if model.price > 0 else tr("AUCTION_NO_PRICE")
	_bidder.text = tr("AUCTION_HIGH_BIDDER") % tr(bidder_key)
	var cash: int = model.remaining_funds(AuctionModel.PLAYER_ID)
	_cash.text = tr("AUCTION_CASH") % cash
	_offer.text = tr("AUCTION_NEXT_BID") % model.next_price()
	var reason: String = ""
	if model.player_passed:
		reason = tr("AUCTION_PLAYER_PASSED")
	elif model.high_bidder == AuctionModel.PLAYER_ID:
		reason = tr("AUCTION_YOU_LEAD")
	elif model.next_price() > cash:
		reason = tr("AUCTION_INSUFFICIENT_CASH")
	if not reason.is_empty():
		_offer.text += " · " + reason
	_price.show()
	_bidder.visible = model.high_bidder != &"" or not finished
	_cash.show()
	_offer.visible = not finished
	_actions.visible = not finished and not model.player_passed
	_bid_icon.modulate.a = 1.0 if reason.is_empty() else 0.48
	_bid_prompt.modulate.a = _bid_icon.modulate.a
	show()


func set_pass_progress(fraction: float) -> void:
	_progress.value = fraction
	_progress.visible = fraction > 0.0


func set_input_device(device: int) -> void:
	_device = device
	_refresh_bindings("", "")


func _refresh_bindings(section: String, _key: String) -> void:
	if section.is_empty() or section == "controls":
		_set_prompt("bid", "AUCTION_BID", _bid_icon, _bid_prompt)
		_set_prompt("pass_unit", "AUCTION_HOLD_PASS", _pass_icon, _pass_prompt)


func _set_prompt(action: String, key: String, icon: TextureRect, prompt: Label) -> void:
	var slot: int = int(_device >= 0)
	var binding: String = Settings.bindings.current[action][slot]
	var controller: String = Input.get_joy_name(_device) if slot == 1 else ""
	var path: String = InputGlyphs.texture_path(binding, controller)
	icon.texture = load(path) as Texture2D if not path.is_empty() else null
	icon.visible = icon.texture != null
	prompt.text = tr(key) if icon.visible else "[%s] %s" % [InputGlyphs.text_label(binding), tr(key)]
