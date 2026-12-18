class_name RivalBrain
extends RefCounted
## Appraises one unit and provides the rival's bid limits, reactions and tells for it.

var id: StringName
var daily_budget: int
var valuation: float
var bid_cap: float
var waits_for_going_twice: bool
var quick_bid_count: int

var _rng: RandomNumberGenerator
var _size: StringName
var _skipped_sizes: Array
var _reaction: Array
var _quick_reaction: Array
var _tell_chances: Dictionary
var _peek_tell: StringName
var _warned_of_fold: bool


func _init(
	rival_id: StringName, table: Dictionary, unit: UnitData, auction_rng: RandomNumberGenerator
) -> void:
	## The caller supplies Rng.stream("auction") so this class can also run outside the tree.
	id = rival_id
	_rng = auction_rng
	_size = unit.size
	var profile: Dictionary = table["rivals"][id]
	var habits: Dictionary = profile["habits"]
	daily_budget = profile["daily_budget"]
	waits_for_going_twice = habits["wait_for_going_twice"]
	_skipped_sizes = habits["skipped_sizes"]
	quick_bid_count = habits.get("quick_bid_count", 0)
	_reaction = profile["reaction_seconds"]
	_quick_reaction = habits.get("quick_reaction_seconds", [])
	_tell_chances = profile["tell_probabilities"]
	var bias: float = _content_bias(unit, table["item_categories"], profile["category_biases"])
	var cursed_bias: float = profile["cursed_multiplier"] if unit.has_cursed else 1.0
	var noise: Array = table["valuation_noise"]
	valuation = unit.true_value * bias * cursed_bias * _rng.randf_range(noise[0], noise[1])
	bid_cap = valuation * float(profile["aggression"])
	if bias > 1.0 and _roll_tell(&"look_around"):
		_peek_tell = &"look_around"


static func validate_profiles(tables: Dictionary) -> String:
	var table: Dictionary = tables["rivals"]
	var noise: Array = table["valuation_noise"]
	if float(noise[0]) > float(noise[1]):
		return "rivals: inverted valuation noise range"
	var normal: Dictionary = tables["items_normal"]["items"]
	var cursed: Dictionary = tables["cursed_items"]["items"]
	var categories: Dictionary = table["item_categories"]
	for item_id: String in categories:
		if not normal.has(item_id) and not cursed.has(item_id):
			return "rivals: unknown categorized item %s" % item_id
	var known_categories: Array = categories.values()
	for rival_id: String in table["rivals"]:
		var profile: Dictionary = table["rivals"][rival_id]
		var reaction: Array = profile["reaction_seconds"]
		if float(reaction[0]) > float(reaction[1]):
			return "rivals: inverted reaction range for %s" % rival_id
		var habits: Dictionary = profile["habits"]
		var quick: Array = habits.get("quick_reaction_seconds", [])
		if habits.has("quick_bid_count") != habits.has("quick_reaction_seconds"):
			return "rivals: quick bid count and reaction range must be set together for %s" % rival_id
		if not quick.is_empty() and (float(quick[0]) > float(quick[1]) or float(quick[1]) > float(reaction[0])):
			return "rivals: quick reaction range must be ordered and no slower than normal for %s" % rival_id
		for category: String in profile["category_biases"]:
			if category not in known_categories:
				return "rivals: unknown bias category %s for %s" % [category, rival_id]
	return ""


func allows_size(size: StringName) -> bool:
	return String(size) not in _skipped_sizes


func can_afford(offer: int, budget: int) -> bool:
	return allows_size(_size) and offer <= budget and offer <= bid_cap


func reaction_delay(offer_after_quick_bids: int, budget: int) -> float:
	var span: Array = _reaction
	if quick_bid_count > 0 and not can_afford(offer_after_quick_bids, budget):
		span = _quick_reaction
	return _rng.randf_range(span[0], span[1])


func take_peek_tell() -> StringName:
	var tell: StringName = _peek_tell
	_peek_tell = &""
	return tell


func offer_tell(offer: int, following_offer: int, budget: int) -> StringName:
	if not _warned_of_fold and can_afford(offer, budget) and following_offer > bid_cap:
		# Roll once when the last affordable offer is called, even if the tell misfires.
		_warned_of_fold = true
		if _roll_tell(&"step_back"):
			return &"step_back"
	return &""


func budget_tell(budget: int, cheapest_opening: int) -> StringName:
	if cheapest_opening > budget and _roll_tell(&"sit"):
		return &"sit"
	return &""


func bid_tell() -> StringName:
	return &"point" if _roll_tell(&"point") else &""


func _content_bias(unit: UnitData, item_categories: Dictionary, biases: Dictionary) -> float:
	# A strong preference applies once even when a box contains multiple items of that type.
	var strongest: float = 1.0
	for box: BoxData in unit.boxes:
		for item_id: StringName in box.normal_item_ids:
			strongest = _stronger_bias(strongest, item_id, item_categories, biases)
		strongest = _stronger_bias(strongest, box.cursed_item_id, item_categories, biases)
	return strongest


func _stronger_bias(
	current: float, item_id: StringName, item_categories: Dictionary, biases: Dictionary
) -> float:
	var category: String = item_categories.get(item_id, "")
	var multiplier: float = biases.get(category, 1.0)
	return multiplier if absf(multiplier - 1.0) > absf(current - 1.0) else current


func _roll_tell(tell: StringName) -> bool:
	var chance: float = _tell_chances.get(tell, 0.0)
	return chance >= 1.0 or (chance > 0.0 and _rng.randf() < chance)
