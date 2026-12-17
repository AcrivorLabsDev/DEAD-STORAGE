extends Node
## Holds the state shared by the phases of a run.

enum Phase { MAIN_MENU, DUSK, EVENING, NIGHT, DAY_SUMMARY, COLLECTOR, RENT, RUN_END }

var seed_code: String = ""
var week: int = 1
var day: int = 1
var phase: Phase = Phase.MAIN_MENU
var cash: int = 0
var marks: int = 0
var owned_tools: Array[StringName] = []
var items: Array[StringName] = []
var boxes: Array[StringName] = []
