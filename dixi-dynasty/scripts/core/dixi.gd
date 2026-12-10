class_name Dixi
extends RefCounted
## Ein Dixi-Klo. dirt: 0 = sauber … 3 = Biohazard.

var index: int = 0
## Gebiet (Index in World.sites) und Platz-Nummer darin
var site: int = 0
var slot: int = 0
var pos: Vector2 = Vector2.ZERO
var dirt: float = 0.0
var progress: float = 0.0
## Wer gerade drin sitzt (Guest oder Actor) – dann kann niemand putzen.
var occupant: Object = null


func stage() -> int:
	return clampi(ceili(dirt - 0.001), 0, 3)


func door_pos() -> Vector2:
	return pos + Vector2(0, 26)


## Klickfläche in Weltkoordinaten (Dixi steht mit den "Füßen" auf pos).
func click_rect() -> Rect2:
	return Rect2(pos + Vector2(-70, -210), Vector2(140, 240))
