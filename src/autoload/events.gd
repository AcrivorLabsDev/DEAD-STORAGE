extends Node
## Carries typed gameplay events between active scenes.

@warning_ignore("unused_signal")
signal unit_won(unit_id: StringName, price: int)
@warning_ignore("unused_signal")
signal rule_broken(rule_id: StringName)
@warning_ignore("unused_signal")
signal night_ended()
@warning_ignore("unused_signal")
signal subtitle_started(text_key: StringName, speaker: StringName, seconds: float, source: Node3D)
