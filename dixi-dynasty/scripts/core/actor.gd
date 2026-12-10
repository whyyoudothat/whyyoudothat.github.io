class_name Actor
extends RefCounted
## Spieler oder Mitarbeiter: Bewegung, Gestank, Status.

enum State { IDLE, WALKING, WORKING, IN_DIXI, PUKING, SLIPPING, SMOKING }
enum Task { NONE, CLEAN, PEE, POOP, WANDER }

var is_worker: bool = false
var worker_index: int = -1
var display_name: String = ""
var pos: Vector2 = Vector2.ZERO
var target_pos: Vector2 = Vector2.ZERO
var state: int = State.IDLE
var task: int = Task.NONE
var task_dixi: Dixi = null
## Das Dixi, in dem die Figur gerade sitzt (unabhängig von neuen Befehlen).
var inside_dixi: Dixi = null
var inside_kind: int = Task.NONE
var stench: float = 0.0
## Restzeit für PUKING / SLIPPING / SMOKING / IN_DIXI.
var stun: float = 0.0
var cig_active: float = 0.0
var cig_cooldown: float = 0.0
var facing: float = 1.0
var move_dir: Vector2 = Vector2.ZERO
var slide_dir: Vector2 = Vector2.ZERO
var last_puddle: Puddle = null
## Spieler: wie lange noch "gehalten" wird (Klick = kurzes Halten).
var clean_hold: float = 0.0
var level: int = 1
var xp: float = 0.0
var think: float = 0.0
## Mitarbeiter: Heimat-Gebiet (Index in World.sites)
var site: int = 0
## Spieler sitzt im Transporter
var driving: bool = false


func is_stunned() -> bool:
	return state == State.PUKING or state == State.SLIPPING or state == State.IN_DIXI \
		or (is_worker and state == State.SMOKING)


func is_cleaning() -> bool:
	return state == State.WORKING
