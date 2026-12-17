extends Node
## Reserves the phase checkpoint API for builds that support run saving.


func load_run() -> Error:
	## Run saves are outside the v0.1 scope.
	return ERR_UNAVAILABLE


func save_run() -> Error:
	## Run saves are outside the v0.1 scope.
	return ERR_UNAVAILABLE
