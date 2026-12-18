extends Node
## Plays numbered asset variants on the appropriate mixer bus.

const ROOT: String = "res://assets/audio"

var _variants: Dictionary[String, PackedStringArray] = {}
var _previous: Dictionary[String, int] = {}
var _missing: Dictionary[String, bool] = {}


func _ready() -> void:
	_scan(ROOT)


func has_sound(sound_id: StringName) -> bool:
	return _variants.has(String(sound_id))


func play_one_shot(sound_id: StringName, variant_number: int = 0) -> void:
	var player: AudioStreamPlayer = _player(sound_id, variant_number)
	if player == null:
		return
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func play_with_subtitle(stream: AudioStream, text_key: StringName, speaker: StringName, source: Node3D = null, max_seconds: float = 0.0) -> void:
	if stream == null:
		return
	if source == null:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.stream = stream
		player.bus = &"Voice" if not speaker.is_empty() else &"SFX"
		add_child(player)
		player.finished.connect(player.queue_free)
		player.play()
		_limit_one_shot(player, stream, max_seconds)
	else:
		var player: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		player.stream = stream
		player.bus = &"Voice" if not speaker.is_empty() else &"SFX"
		source.add_child(player)
		player.finished.connect(player.queue_free)
		player.play()
		_limit_one_shot(player, stream, max_seconds)
	var duration: float = maxf(stream.get_length(), 1.2)
	if max_seconds > 0.0:
		duration = minf(duration, max_seconds)
	Events.subtitle_started.emit(text_key, speaker, duration, source)


func play_cued(sound_id: StringName, text_key: StringName, source: Node3D = null, max_seconds: float = 0.0) -> void:
	var variant: AudioStreamPlayer = _player(sound_id)
	if variant == null:
		return
	var stream: AudioStream = variant.stream
	variant.free()
	play_with_subtitle(stream, text_key, &"", source, max_seconds)


func _limit_one_shot(player: Node, stream: AudioStream, max_seconds: float) -> void:
	if max_seconds > 0.0 and stream.get_length() > max_seconds:
		var fade: float = minf(0.08, max_seconds)
		var tween: Tween = player.create_tween()
		tween.tween_property(player, "volume_db", -60.0, fade).set_delay(max_seconds - fade)
		tween.tween_callback(player.queue_free)


func play_loop(sound_id: StringName, owner_node: Node) -> void:
	var player: AudioStreamPlayer = _player(sound_id)
	if player == null:
		return
	player.stream = player.stream.duplicate() as AudioStream
	if player.stream is AudioStreamOggVorbis:
		player.stream.loop = true
	elif player.stream is AudioStreamWAV:
		player.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		player.stream.loop_end = roundi(player.stream.get_length() * player.stream.mix_rate)
	owner_node.add_child(player)
	player.play()


func play_music(sound_id: StringName) -> void:
	play_loop(sound_id, get_tree().current_scene)


func _player(sound_id: StringName, variant_number: int = 0) -> AudioStreamPlayer:
	var id: String = String(sound_id)
	var variants: PackedStringArray = _variants.get(id, PackedStringArray())
	var path: String
	if variant_number > 0:
		var stem: String = "%s_%02d" % [id.get_file(), variant_number]
		for candidate: String in variants:
			if candidate.get_file().get_basename() == stem:
				path = candidate
				break
	elif not variants.is_empty():
		var previous: int = _previous.get(id, -1)
		var index: int = 0
		if variants.size() > 1:
			var random: RandomNumberGenerator = Rng.stream("audio/" + id)
			index = random.randi_range(0, variants.size() - (2 if previous >= 0 else 1))
			if previous >= 0 and index >= previous:
				index += 1
		_previous[id] = index
		path = variants[index]
	if path.is_empty():
		var missing_id: String = "%s_%02d" % [id, variant_number] if variant_number > 0 else id
		if not _missing.has(missing_id):
			_missing[missing_id] = true
			push_warning("No audio variants for %s" % missing_id)
		return null
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.stream = load(path) as AudioStream
	match id.get_slice("/", 0):
		"ui":
			player.bus = &"UI"
			player.process_mode = PROCESS_MODE_ALWAYS
		"ambience":
			player.bus = &"Ambience"
		"music":
			player.bus = &"Music"
		_:
			player.bus = &"SFX"
	return player


func _scan(directory: String) -> void:
	var entries: PackedStringArray = ResourceLoader.list_directory(directory)
	entries.sort()
	for entry: String in entries:
		var path: String = directory.path_join(entry)
		if entry.ends_with("/"):
			_scan(path.trim_suffix("/"))
			continue
		if entry.get_extension() not in ["ogg", "wav"]:
			continue
		var stem: String = entry.get_basename()
		var suffix: String = stem.get_slice("_", stem.get_slice_count("_") - 1)
		if not suffix.is_valid_int():
			continue
		var id: String = directory.trim_prefix(ROOT + "/").path_join(stem.trim_suffix("_" + suffix))
		var variants: PackedStringArray = _variants.get(id, PackedStringArray())
		variants.append(path)
		_variants[id] = variants
