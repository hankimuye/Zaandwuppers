@abstract
extends Node3D
## A guard starts one attack. Only the session advances it and applies a hit.
@abstract func launch(origin: Vector3, target: Vector3, sender: RID) -> void
@abstract func advance(delta: float, player: CharacterBody3D) -> int
