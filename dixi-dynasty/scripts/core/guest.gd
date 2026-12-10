class_name Guest
extends RefCounted
## Ein Festbesucher, der ein Dixi benutzt (und es dreckiger macht).

enum State { TO_DIXI, WAITING, INSIDE, LEAVING }

var pos: Vector2 = Vector2.ZERO
var target: Vector2 = Vector2.ZERO
var dixi: Dixi = null
var state: int = State.TO_DIXI
var timer: float = 0.0
var waited: float = 0.0
var speed: float = 150.0
var look: int = 0
var disgusted: bool = false
var done: bool = false
## Gebiet, in dem der Gast unterwegs ist
var site: int = 0
