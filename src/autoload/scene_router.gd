extends Node
## Reserves the phase transition API for the game loop.


func go_to_phase(_phase: RunState.Phase) -> Error:
	## Scene transitions are added as the phases become playable.
	return ERR_UNAVAILABLE
