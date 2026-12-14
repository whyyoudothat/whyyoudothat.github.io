# Interaktive Spielphysik für Dixi Dynasty (Godot 4.5.1, GDScript, Forward+, GTA-artiges Gefühl)

> Research notes by a sub-researcher. Scope: physics-driven doors, knock-over props, GTA-like van, pressure-washer/vacuum VFX, secondary motion, Jolt in 4.4/4.5, dev community tips.
> **Method note:** In this session, docs.godotengine.org, forum.godotengine.org, reddit.com, youtube.com, 80.lv, gamedeveloper.com, itch.io and github.io pages could NOT be fetched directly (network policy). Official Godot docs and class references were therefore read from their **GitHub sources** (`godotengine/godot-docs` branch `4.5`, `godotengine/godot` tag `4.5.1-stable`), so they are primary sources and match 4.5.1 exactly. Forum/Reddit/YouTube content comes only from web-search summaries and is weaker; it is marked as such. Repo licences were checked by reading the actual `LICENSE` file on raw.githubusercontent.com, or via the GitHub search API `license.spdx_id` where noted.
> All code sketches in the "Inferences" sections are original, written for these notes, and may be used freely. No unlicensed code was copied.

---

## 1. Physics-driven doors (Amnesia/Penumbra/HL2 style) and real portable-toilet door behaviour

### Takeaway
Use a **scripted 1-DOF angular simulation** (θ, ω integrated by hand, driving an `AnimatableBody3D`) for the Dixi doors. It gives exact control over the self-closing spring, the damper, the bouncing door stop, the latch and the sounds. Keep `RigidBody3D` + `HingeJoint3D` for loose "junk" doors only. With Jolt in 4.5, HingeJoint3D's soft-limit parameters (`bias`, `softness`, `relaxation`) are **not supported**, so the stop bounce cannot be tuned on the joint. Real portable-toilet doors are pulled shut by a spring plus a coated wire-rope lanyard. They have a manually operated latch/rotary latch, and the outside handle shows red/green occupancy.

### Cited Findings
**Godot API facts (4.5.1)**
- HingeJoint3D "restricts the rotation of a 3D physics body around an axis relative to another physics body. For example, Body A can be a StaticBody3D representing a door hinge that a RigidBody3D rotates around." It exposes `angular_limit/enable|lower|upper|bias|softness|relaxation`, `motor/enable`, `motor/target_velocity`, `motor/max_impulse` and `params/bias`. — [HingeJoint3D class ref, 4.5.1-stable](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/HingeJoint3D.xml)
- With Jolt, these joint properties are unsupported: "HingeJoint3D: `bias`, `softness`, `relaxation`" (and PinJoint3D `bias/damping/impulse_clamp`, SliderJoint3D `angular_*`, `*_limit/softness|restitution|damping`, ConeTwist `bias/relaxation/softness`, Generic6DOF `*_limit_*/softness|restitution|damping|erp`). "Currently a warning is emitted if you set these properties to anything but their default values." — [Godot 4.5 docs: Using Jolt Physics](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html) (read from [godot-docs 4.5 source](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/physics/using_jolt_physics.rst))
- Single-body joints: Godot Physics behaves as if the lone body were `node_a`, while "Jolt will behave as if you assigned the body to `node_b` instead, with `node_a` representing 'the world'". The project setting `physics/jolt_physics_3d/joints/world_node` (default `0`) toggles this. — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html); [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Jolt `simulation/bounce_velocity_threshold` default = **1.0 m/s**: "The minimum velocity needed before a collision can be bouncy". — [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- `RigidBody3D._integrate_forces` is the recommended place to affect a body directly ("prefer _integrate_forces as it allows you to directly access the physics state"). `custom_integrator` disables standard force integration for that body. — [RigidBody3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/RigidBody3D.xml)
- `AnimatableBody3D.sync_to_physics` (default `true`) synchronises scripted/animated movement to the physics frame. It is meant for moving platforms and must not be combined with `move_and_collide`. — [AnimatableBody3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/AnimatableBody3D.xml)

**How Frictional/Valve/others do it**
- Frictional Games (Amnesia) spent about a week tuning door-opening physics. In Penumbra, the player had to hit the door at the right spot and doors sometimes bounced back. In Amnesia, doors were changed so they stay open or closed, and drawers got the same fix. Valve/wheel interactions got the most negative feedback in Penumbra. — [Frictional Games blog "Let's not forget about Physics"](https://frictionalgames.com/?p=813) (via search summary)
- Thomas Grip (Frictional) said they chose physics for all interaction because animations for opening drawers would be too expensive. — [Game Developer interview](https://www.gamedeveloper.com/game-platforms/interview-how-frictional-games-does-frightening-without-fighting) (via search summary)
- In Penumbra, a player could bang objects through the floor with enough force, which made many physics puzzles too risky. — [Frictional blog, puzzles in horror games pt. 3](https://frictionalgames.blogspot.de/2009/08/puzzles-in-horror-games-part-3.html) (via search summary)
- A 2025 bachelor thesis (Frederik Aun, Turku UAS, "Replicating immersion with Godot 4") prototyped Frictional-style grabbing, doors, wheels and levers in **Godot 4 with Jolt**. It confirmed high mechanical accuracy for all mechanics **except doors**, where force application and input mapping deviated. It concluded Godot 4 is viable for such systems. — [Theseus thesis page](https://www.theseus.fi/handle/10024/892649) (abstract via search summary)
- Community descriptions of the Amnesia feel: "the speed of the drag defines how far the door will open, combined with when the mouse button is released". — [Leadwerks forum "Amnesia style doors"](https://leadwerks.com/community/topic/11922-amnesia-style-doors) (forum, via search summary)
- Direction handling used by an Unreal dev: compute the player's position relative to the door's facing, then multiply the mouse-drag input by +1 or −1. — [Unreal forum "Physics/Drag-Based Doors"](https://forums.unrealengine.com/t/physics-drag-based-doors/2740070) (forum, via search summary)
- A Godot forum post on HL2/Amnesia-style manipulation argues that all hold/drag logic must run inside `_integrate_forces` of the held RigidBody. The author says it is an adaptation, not a copy of Valve's code. — [Godot forum: HL2/Amnesia-Style Physics Object Manipulation](https://forum.godotengine.org/t/hl2-amnesia-style-physics-object-manipulation/133886) (forum, via search summary; code licence not stated → do not copy)
- Valve's `prop_door_rotating` opens away from the player. Speed is set in degrees/second and rotation distance separately (a one-way example uses distance 89 with speed 80). The model origin must be on the hinge side. "Damage inflicted when blocked" is applied per frame to a blocking entity. — [Valve Developer Wiki: prop_door_rotating](https://developer.valvesoftware.com/wiki/Prop_door_rotating) (via search summary)

**Real portable-toilet doors**
- Portable-restroom privacy is provided by "self-closing doors" held shut by "a closure device consisting of a spring and a polymer coated wire rope", which serves as a lanyard with a loop on the jamb end. The same patent notes that some latch/lock designs are prone to breakage. — [US10329783B2 (Google Patents)](https://patents.google.com/patent/US10329783)
- Manufacturers ship replaceable door springs (PolyJohn publishes a spring replacement video). One manufacturer's door hinges work from an internal stainless-steel spring. — [PolyJohn spring replacement video (WebstaurantStore)](https://www.webstaurantstore.com/video-6208/polyjohn-portable-restroom-spring-replacement.html); hinge-spring statement from search summary of [Waterson](https://watersonusa.com/solutions/toilet-partition-door-hinges)
- The Satellite/PolyPortables Axxis unit uses a "heavy-duty rotary latch". — [Pumper: PolyPortables Axxis](https://pumper.com/g/product-focus-portable-sanitation/2015/10/portable_restrooms_polyportables_axxis)
- Satellite's outside door handle has a red/green indicator. It shows whether the restroom is open for use or occupied, and is used to open and shut the door from outside. — [Satellite Industries 40057 handle with red/green indicator](https://www.webstaurantstore.com/satellite-industries-40057-gray-door-handle-with-red-green-indicator-for-portable-restrooms-and-showers/62140057.html)
- German WC hardware: listings describe an inside turn knob with an optical "besetzt" indicator outside, a red marking for "occupied", and terms like "Blinker" and "leer eingerastet". — search summary of German retailer/eBay listings, e.g. [Hornbach WC-Verriegelung](https://www.hornbach.at/p/wc-und-bad-verriegelung-alu-f1/8382563/), [eBay WC-Schloss mit Blinker](https://www.ebay.de/itm/333483171492). Which claim came from which listing is not individually verified, and these are building-WC parts, not Dixi parts.

### Inferences
**Recommended architecture for the Dixi doors (scripted hinge, original design)**
- Door = `AnimatableBody3D` (with `sync_to_physics = true`) whose rotation about the hinge axis is driven by a script that integrates `I·α = τ_spring + τ_damper + τ_player + τ_impulses`. Pros: deterministic, cheap for 20–100 cabins, no Jolt joint limitations, and it still shoves rigid props and NPC capsules as a kinematic body. Before advancing θ, use `PhysicsBody3D.test_move()` or a ShapeCast3D sweep so a crate or NPC in the way stops the door, and play a "thud".
- Use `RigidBody3D + HingeJoint3D` only for loose, non-critical doors (e.g. a broken door hanging off a cabin). With Jolt, omit `node_a` and assign the door to `node_b` (Jolt treats the missing `node_a` as world), or set `joints/world_node`. Build the door stop as a real StaticBody collider with a `PhysicsMaterial` (bounce 0.2–0.3), not as the joint limit, because joint softness/restitution are not tunable on Jolt. Use `motor/enable = true`, `target_velocity = 0` and a small `max_impulse` as a cheap hinge friction ("stiff hinge").

**Assumed door data (not sourced; estimate):** HDPE cabin door about 0.70 m wide × 1.90 m tall, about 8 kg. Moment of inertia about the hinge is I = m·w²/3 ≈ 8·0.49/3 ≈ **1.3 kg·m²**.

**Suggested parameters (derived; tune by ear and feel):**
| Parameter | Value | Why |
|---|---|---|
| Spring preload τ₀ (at closed) | 3–5 N·m | Door must close even when only slightly ajar (lanyard spring is pre-tensioned) |
| Spring rate k | 5–7 N·m/rad | With preload, closes from 90° in about 0.6–0.8 s. That is the "bang-shut" Dixi feel. |
| Viscous hinge damping c | 0.2–0.4 N·m·s/rad | ζ = c/(2√(kI)) ≈ 0.04–0.07, strongly underdamped so it slams. Raise c to 1.5–2 for a "damped premium cabin" upgrade. |
| Coulomb hinge friction | 0.3 N·m | Lets a slowly pushed door stop where released when the spring is weak (Amnesia "stays where you leave it" feel for non-spring doors) |
| Max open angle (lanyard stop) | 100–110° | The wire-rope lanyard also limits the opening angle (inference from the patent's lanyard description) |
| Restitution at frame (closed) | e = 0.20–0.30 | 1–2 visible rebounds when slammed; settles if \|ω\| < 0.2 rad/s |
| Restitution at lanyard stop | e = 0.05–0.1 + "rope twang" sound | |
| Energy check | From 90° with k = 6, τ₀ = 4: E ≈ ½·6·1.57² + 4·1.57 ≈ 13.7 J → ω ≈ 4.6 rad/s at impact, edge speed ≈ 3.2 m/s | That is a loud slam, which is correct for real Dixis |

**Player input modes**
- *Drag (Amnesia-like):* on grab, record the grab point; the sign = sign(dot(door_normal, player_pos − hinge)). Mouse delta → target angular velocity `ω_t = sign · mouse_dx · sens` (sens ≈ 0.004–0.008 rad/s per pixel/frame). Apply `τ = clamp(K·(ω_t − ω), −τ_max, τ_max)` with K ≈ 8 N·m·s/rad and τ_max ≈ 25–40 N·m. The clamp makes the spring "fight back" and makes it impossible to rip the door instantly. On release, keep ω, so a fast flick throws the door open, which is the Leadwerks-described feel.
- *Hold key (E):* apply a constant opening torque of 15–20 N·m (> preload) while held, so it opens slowly; release → spring slams it.
- *Slam / kick (e.g. F or sprint into door):* angular impulse ΔL ≈ 6–10 N·m·s → Δω = ΔL/I ≈ 5–8 rad/s.
- *Latch ("frei/besetzt"):* if `latched` (only togglable from inside, or by NPC occupant), clamp θ to 0. Trying to open it gives a short rattle: θ allowed to 0.5–1° with high spring, plus a "klack-klack" sound. Outside indicator material swaps green ↔ red. NPCs occupying a cabin set `latched = true`. Optional "broken latch" gameplay: latch fails with probability p per use (patent notes latch breakage).

**Sound mapping (original)**
- Creak loop: volume_db = linear_to_db(smoothstep(0.05, 0.8, |ω|)), pitch_scale = 0.85 + 0.35·clamp(|ω|/2.0, 0, 1). Start only after |ω| > 0.05 rad/s, stop at rest. Add slight per-door random pitch offset (±5%) so cabins differ.
- Slam one-shot on stop contact: impact speed v = |ω|·w (edge speed). Play if v > 0.3 m/s; volume ∝ clamp(v/3.5, 0, 1); choose "soft tap" < 1 m/s, "bang" > 1 m/s, "bang + rattle of whole cabin" > 2.5 m/s (also shake cabin mesh ±0.5°). Cooldown 80 ms against machine-gun repeats on rebounds.
- Latch: separate "klick" when bolt engages; "Riegel-Rattern" when someone pulls a latched door.

**Minimal original GDScript sketch (scripted hinge)**
```gdscript
# dixi_door.gd — original code for Dixi Dynasty (free to use)
extends AnimatableBody3D
@export var inertia := 1.3            # kg·m²
@export var spring_k := 6.0           # N·m/rad
@export var spring_preload := 4.0     # N·m
@export var damping := 0.3            # N·m·s/rad
@export var coulomb := 0.3            # N·m
@export var max_angle := deg_to_rad(105.0)
@export var e_frame := 0.25
var theta := 0.0
var omega := 0.0
var player_torque := 0.0              # set by interaction script each physics frame
var latched := false
signal slammed(edge_speed: float)
@onready var closed_basis := transform.basis

func apply_angular_impulse(j: float) -> void:
	if not latched: omega += j / inertia

func _physics_process(dt: float) -> void:
	var tau := player_torque - spring_preload * signf(theta) - spring_k * theta - damping * omega
	if absf(omega) > 0.01: tau -= coulomb * signf(omega)
	omega += tau / inertia * dt
	var new_theta := theta + omega * dt
	if latched: new_theta = clampf(new_theta, 0.0, deg_to_rad(0.8))
	if new_theta <= 0.0 and omega < 0.0:          # hits frame
		slammed.emit(-omega * 0.7)
		new_theta = 0.0
		omega = -omega * e_frame
		if absf(omega) < 0.2: omega = 0.0
	elif new_theta >= max_angle and omega > 0.0:  # lanyard stop
		new_theta = max_angle
		omega = -omega * 0.08
	theta = new_theta
	transform.basis = closed_basis * Basis(Vector3.UP, theta)
	player_torque = 0.0
```
(Hinge pivot = node origin on the hinge edge, the same requirement Valve documents for `prop_door_rotating`.)

### Gaps
- No Frictional Games primary source describing the actual Amnesia door formula (spring constants, input mapping) was found. Only the blog statement about a week of tuning and community re-creations.
- The full text of the Turku thesis (exact door deviations, parameter values) could not be read (only the abstract via search).
- No source gives the real spring torque, door mass or closing time of Dixi/Toi Toi/PolyJohn doors. All door numbers above are estimates. No source confirmed how the inside latch mechanically drives the outside red/green indicator (likely a shared spindle, unverified).
- No HL2 default door speed/mass was found.

---

## 2. Pushable / knock-over props (RigidBody3D + Jolt), pushing from CharacterBody3D, impact sounds, performance

### Takeaway
Use RigidBody3D with **realistic masses**, default sleeping, `continuous_cd` only for small/fast items, and `contact_monitor` with `max_contacts_reported` 1–4 for impact sounds. CharacterBody3D does **not** push rigid bodies by itself. After `move_and_slide()`, iterate `get_slide_collision()` and apply impulses scaled by mass ratio. Jolt's defaults (10,240 bodies max, sleep at 0.03 m/s for 0.5 s) are generous. The real budget is *awake* bodies, so freeze/sleep/pool aggressively.

### Cited Findings
- Default behaviour: a character using `move_and_slide()` does not push the rigid body it hits. The rigid body "doesn't react at all and behaves like a StaticBody". The fix applies an impulse to the collider: check if the collider is a RigidBody and call `apply_central_impulse(-collision_normal * push_force)`. KidsCanCode says the recipe applies to both 2D and 3D. — [KidsCanCode Godot 4 recipe: Character to Rigid Body Interaction](https://kidscancode.org/godot_recipes/4.x/physics/character_vs_rigid/) (via search summary; code licence not verified → re-implement, don't copy)
- Reported problems with the impulse approach: it can feel inconsistent and the RigidBody "can easily be pushed through walls". One user moves the body to a different collision layer while it rests on the character. — [Godot forum: Simple CharacterBody and RigidBody Interaction (4.2.1)](https://forum.godotengine.org/t/simple-characterbody-and-rigidbody-interaction/103874) (forum, via search summary)
- A 2D gist scales the push by direction × strength × delta and offers `move_and_collide` as a gentler alternative. The 3.x KidsCanCode recipe suggests scaling by the character's speed. — [Gist (Shilo)](https://gist.github.com/Shilo/ae51a977ad6b1c3cc4775f1d3053118f); [KidsCanCode 3.x recipe](https://kidscancode.org/godot_recipes/3.x/physics/kinematic_to_rigidbody/) (via search summary)
- RigidBody3D key properties (4.5.1): `contact_monitor` must be true and `max_contacts_reported` > 0 (default 0 = nothing recorded) for `body_entered` and `get_colliding_bodies()`. `continuous_cd` "misses fewer impacts by small, fast-moving objects" but costs more. `can_sleep`/`sleeping`: a sleeping body is woken by collisions or `apply_impulse`/`apply_force`. `center_of_mass_mode`/`center_of_mass` set a custom CoM. `inertia` = ZERO means auto-computed. `freeze` + `freeze_mode` freeze a body (for always-frozen bodies use StaticBody3D/AnimatableBody3D). — [RigidBody3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/RigidBody3D.xml)
- `PhysicsDirectBodyState3D` (in `_integrate_forces`) offers `get_contact_count`, `get_contact_local_normal`, `get_contact_local_position`, `get_contact_local_velocity_at_position`, `get_contact_collider_velocity_at_position`, `get_contact_impulse`, `get_contact_collider_object`. — [PhysicsDirectBodyState3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/PhysicsDirectBodyState3D.xml)
- With Jolt, `get_contact_impulse()` values "are estimated ahead of time based on things like the contact manifold and velocities ... the reported impulses will only be accurate in cases where the two bodies in question are not colliding with any other bodies." — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html)
- With Jolt, a RigidBody3D frozen with `FREEZE_MODE_KINEMATIC` does not report contacts with other static/kinematic bodies by default (opt-in `simulation/generate_all_kinematic_contacts`, which has a "heavy CPU and memory cost"). — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html); [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Jolt limits/defaults (4.5.1): `limits/max_bodies` = 10240 ("awake or sleeping ... anything past that point is undefined behavior"); `limits/max_body_pairs` = 65536; `limits/max_contact_constraints` = 20480 (beyond limit, "collisions will randomly be ignored"); `limits/max_linear_velocity` = 500 m/s; `limits/max_angular_velocity` = 47.12 rad/s; `simulation/allow_sleep` = true; `simulation/sleep_velocity_threshold` = 0.03 m/s (measured at points on the bounding box, so it captures rotation too); `simulation/sleep_time_threshold` = 0.5 s; `simulation/continuous_cd_movement_threshold` = 0.75 (fraction of inner radius per step before CCD kicks in); `simulation/continuous_cd_max_penetration` = 0.25; `simulation/speculative_contact_distance` = 0.02 m; `simulation/penetration_slop` = 0.02 m; `simulation/velocity_steps` = 10 (needs ≥ 2 for friction); `simulation/position_steps` = 2; `simulation/baumgarte_stabilization_factor` = 0.2. — [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Godot defaults: `physics/3d/default_linear_damp` = 0.1, `default_angular_damp` = 0.1, `physics/common/physics_ticks_per_second` = 60, `max_physics_steps_per_frame` = 8. — [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Troubleshooting doc: fast objects tunnel, and enabling Continuous CD helps. Stacked rigid bodies are inherently unstable/wobbly. Scaled physics bodies/collision shapes don't collide correctly, so scale the visual mesh, not the shape node. Precision degrades far from the origin (see large world coordinates). — [Godot 4.5 docs: Troubleshooting physics issues](https://docs.godotengine.org/en/4.5/tutorials/physics/troubleshooting_physics_issues.html) (read from [godot-docs 4.5 source](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/physics/troubleshooting_physics_issues.rst))
- Jolt collision margin: `collisions/collision_margin_fraction` = 0.08 × smallest AABB axis (with `Shape3D.margin` as upper bound). It rounds edges without growing the shape, and can give odd normals in shape queries. — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html); [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Impact-sound tips from devs: scale volume with impact force, add slight random pitch variation, keep 2–4 variants so the same clip doesn't repeat. — [godotforums: realistic collision sounds of 3D objects](https://godotforums.org/d/25893-realistic-collision-sounds-of-3d-objects) (forum, via search summary)
- An "Impact Sounds for RigidBody3D" add-on exists in the Asset Library, described as MIT and attached to a RigidBody3D to play sounds on collision. — [Asset Library #4270](https://godotengine.org/asset-library/asset/4270) (via search summary; licence file not verified)
- A dev found the collision signal fired but the sound sometimes didn't play, because of the velocity check at impact. — [Godot forum: drop impact sfx](https://forum.godotengine.org/t/trouble-with-handling-drop-impact-sfx/145498) (forum, via search summary)
- Switching to Jolt fixed a "floaty", slow-to-settle feel for dice. — [Godot forum: How to fix a floaty dice](https://forum.godotengine.org/t/how-to-fix-a-floaty-dice/100793) (forum, via search summary)

### Inferences
**Prop table (masses are real-world estimates, not sourced; tune):**
| Prop | Mass | Shape | CCD | Contacts | Notes |
|---|---|---|---|---|---|
| 240 L wheelie bin (empty) | 12 kg | Box + low CoM (−0.2 m) | no | 2 | Custom CoM so it tips but rights itself rarely; lid as separate small body + HingeJoint3D optional |
| Wheelie bin (full) | 40–60 kg | same | no | 2 | Swap mass when "filled" |
| Beer crate (empty / full) | 1.5 / 17 kg | Box | no | 2 | Stack max 3–4 high (stack instability) |
| Traffic cone | 1–3 kg | Convex (cone hull), CoM low | no | 1 | Low CoM → wobbles back like real cones (rubber base) |
| Glass bottle | 0.4–0.9 kg | Capsule/cylinder | **yes** | 1 | Break into pooled shards if impact > 6 m/s |
| Toilet-paper roll | 0.1 kg | Cylinder | **yes** | 1 | angular_damp 0.5 so it rolls and stops, linear_damp 0.2 |
| Plastic cup / trash | 0.01–0.03 kg | Box/cylinder | no | 0 | High linear_damp (1.5–3) to fake air drag; wind force |

**Pushing from the player CharacterBody3D (original sketch):**
```gdscript
# after move_and_slide() in player _physics_process
const PLAYER_MASS := 80.0
const PUSH := 2.5   # N·s per (m/s) of player speed, tune
for i in get_slide_collision_count():
	var c := get_slide_collision(i)
	var rb := c.get_collider() as RigidBody3D
	if rb == null: continue
	var n := -c.get_normal()
	n.y = 0.0                                   # don't drive bodies into the floor / don't push what we stand on
	if n.length_squared() < 0.01: continue
	n = n.normalized()
	var ratio := clampf(PLAYER_MASS / rb.mass, 0.0, 1.0)   # heavy bins barely move, cones fly
	var rel := velocity.dot(n) - rb.linear_velocity.dot(n) # only push if we're faster than the body
	if rel <= 0.0: continue
	rb.apply_impulse(n * rel * PUSH * ratio, c.get_position() - rb.global_position)
```
Applying at the contact point (not central) makes tall props (bins, cones) tip over naturally instead of sliding. The `rel` check prevents the "pushed through walls" problem from piling energy on bodies that are already blocked.

**Impact sound from contacts (original idea):** In the prop's `_integrate_forces(state)`, for each contact i compute `v_rel = (state.get_contact_collider_velocity_at_position(i) - state.get_contact_local_velocity_at_position(i)).dot(state.get_contact_local_normal(i))`. Trigger when |v_rel| > 0.5 m/s, volume ∝ clamp(|v_rel|/6, 0, 1), with a per-body cooldown of 60–100 ms. Prefer relative velocity over `get_contact_impulse()` because Jolt only estimates impulses. Use a small pooled set of AudioStreamPlayer3D (e.g. 16) shared by all props instead of one player per prop.

**Performance/pooling (inference, no benchmark found):**
- Keep the number of *awake* bodies in the low hundreds. Jolt's 10,240 max is total (incl. sleeping).
- Props more than about 40–60 m from the player: `freeze = true` with `FREEZE_MODE_STATIC`, or keep them as plain StaticBody/MeshInstance and swap to a RigidBody only when the player or van gets close ("lazy physicalisation").
- Pool transient items (bottle shards, TP rolls, cups). Return to pool after sleeping for over 5 s off-screen.
- Don't scale CollisionShape nodes (scale the mesh). Use primitive shapes (box/capsule/cylinder) over convex hulls where possible.
- The van (see Q3) must be a RigidBody3D, or props will treat it as an unstoppable kinematic wall. If it stays kinematic (AnimatableBody/CharacterBody), props get infinite-mass shoves.

### Gaps
- No published benchmark numbers for awake RigidBody3D counts with built-in Jolt in Godot 4.4/4.5 were found. Measure in-project with the Monitors (physics_3d/active_objects).
- Reddit threads couldn't be fetched. The tips above come from Godot forums and godotforums.org summaries.
- The KidsCanCode code licence was not verified, so the sketch above is an independent implementation.

---

## 3. GTA-like vehicle physics (VehicleBody3D vs custom raycast), MIT projects, handling design

### Takeaway
Godot's own docs say VehicleBody3D "has known issues and isn't designed to provide realistic 3D vehicle physics" and recommend a custom integration on RigidBody3D for advanced handling. For a GTA-feel van, build a **RigidBody3D + 4 raycast/shapecast wheels**: per-wheel spring-damper, a lateral grip curve with a friction circle, weight transfer via real load, anti-roll, low CoM, speed-dependent steering, optional downforce, and a handbrake that cuts rear grip. Use MIT references: Dechode/Godot-AdvancedVehicle (MIT, Godot 4.1), jreo03/g4-svd (MIT, Godot 4.5) and Kenney Starter-Kit-Racing (MIT code + CC0 assets, HEAD targets 4.6).

### Cited Findings
**Godot built-ins**
- VehicleBody3D "is based on the raycast vehicle system commonly found in physics engines". The origin point determines the centre of gravity and is "usually kept low". The class "has known issues and isn't designed to provide realistic 3D vehicle physics. If you want advanced vehicle physics, you may have to write your own physics integration using CharacterBody3D or RigidBody3D." Brake hint: mass 1000 → 25–30 for hard braking. Engine force hint: 25–50 for mass 1000. — [VehicleBody3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/VehicleBody3D.xml); [VehicleWheel3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/VehicleWheel3D.xml)
- VehicleWheel3D defaults/guidance: `suspension_stiffness` 5.88 ("< 50 off-road, 50–100 race car, ~200 F1"); `suspension_travel` 0.2 (try 0.1–0.3); `wheel_rest_length` 0.15; `damping_compression` 0.83; `damping_relaxation` 0.88 (should be slightly higher than compression); `suspension_max_force` 6000; `wheel_friction_slip` 10.5 ("0 = no grip, 1.0 normal grip"; for drift, rear slightly lower than front); `wheel_roll_influence` 0.1 (1.0 resists body roll, 0.0 prone to rolling over); `wheel_radius` 0.5. — [VehicleWheel3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/VehicleWheel3D.xml)
- In the 4.5.1 source, the suspension force is `stiffness · length_diff · clippedInvContactDotSuspension`, minus damping (compression or relaxation coefficient), then **multiplied by `chassisMass`**. The max friction impulse per wheel is `suspensionForce · step · frictionSlip`. Forward impulse is weighted 0.5 and side impulse 1.0 in the combined sliding check. Roll influence scales the application point of side impulses. — [vehicle_body_3d.cpp, 4.5.1-stable (lines ~545–577, 727–865)](https://github.com/godotengine/godot/blob/4.5.1-stable/scene/3d/physics/vehicle_body_3d.cpp)

**Raycast suspension technique (forums and talks)**
- Toyful Games (Very Very Valet) use a raycast car: a single rigid body, with forces computed per tire for suspension, traction/steering (lateral) and acceleration. The video stresses writing core mechanics yourself to keep control. — [Summary of Toyful's "Making Custom Car Physics in Unity for Very Very Valet"](https://opentools.ai/youtube-summary/making-custom-car-physics-in-unity-for-very-very-valet) (secondary summary; the original is a YouTube video that could not be fetched)
- Spring-damper per wheel: f = kx − cẋ (ẋ = rate of compression from the raycast each frame). In a Unity example, `contactDepth = hit.distance − suspensionLength; springForce = −stiffness·contactDepth`. Undamped raycast springs oscillate or blow up at low frame rates. One suggestion is to cap the deflection force relative to vehicle mass / wheel count / timestep². Critical damping is c = 2√(m·k). — Roblox/Unity/Unreal forum threads: [Roblox "Car Suspension (Scripted)"](https://devforum.roblox.com/t/car-suspension-scripted/92283/58), [Roblox critically damped spring](https://devforum.roblox.com/t/implementing-critically-damped-spring-equation-into-roblx/278305), [Unity Hooke's law thread](https://discussions.unity.com/t/problem-to-to-implement-hooke-s-law/645430), [Unreal "won't stop bouncing"](https://forums.unrealengine.com/t/raycast-force-based-suspension-wont-stop-bouncing/341212/4) (forum-level; the search summary merged them, so exact attribution per thread is not verified)
- Tobalation/GDCustomRaycastVehicle uses **sphere casts** instead of raycasts ("doesn't seem to have a large performance impact") for wheeled, tracked and hover vehicles. **Godot 3.x**, MIT. — [README](https://raw.githubusercontent.com/Tobalation/GDCustomRaycastVehicle/HEAD/README.md); licence via GitHub API (MIT)

**GTA V handling (community/modder sources; no Rockstar primary source found)**
- A modder guide says GTA V "features a surprisingly comprehensive and detailed handling physics system ... implemented in an appropriate but simplified manner". It calls downforce "one of the most arcade systems in V" and says V simulates grip changes from suspension pressure (the other side's tires lose traction). — [eddlm Handling-Tools guide](https://eddlm.github.io/Handling-Tools/guide) (via search summary)
- `fTractionCurveMax` ≈ 1.0 for normal cars, raised to 1.2–1.4 for race cars and lowered for heavy vehicles/off-roaders (one tutorial). Another guide reads it differently (a cornering-angle limit), so the sources conflict. `fSuspensionForce` = general suspension stiffness. `fSuspensionCompDamp`/`fSuspensionReboundDamp` are absolute values. — [5mods tutorial wiki: Understanding GTAV's Handling](https://github-wiki-see.page/m/5mods/tutorials/wiki/Handling-%E2%80%90-Understanding-and-editing-GTAV's-Handling); conflicting reading in [gtacars.net glossary](https://gtacars.net/gta5/glossary) (via search summary)
- Players described GTA V driving as a blend of GTA IV and Midnight Club LA: "casualized", with "WAY more control over the car than the soapy controls from IV". — [Steam discussion (2015)](https://steamcommunity.com/app/271590/discussions/0/611698195171556140) (anecdotal)
- The Drive argues GTA VI's handling lacks "the blatant lack of rear grip" of GTA V's cars in regular traffic. — [The Drive](https://www.thedrive.com/news/gta-vi-handles-better-because-actual-racing-drivers-made-it) (via search summary)

**MIT-licensed Godot vehicle projects (LICENSE file read unless noted)**
| Repo | Licence | Godot version | What to learn | Flag |
|---|---|---|---|---|
| [Dechode/Godot-AdvancedVehicle](https://github.com/Dechode/Godot-AdvancedVehicle) | MIT (© 2021 Dechode, LICENSE read) | `config/features "4.1"` | RigidBody + raycast suspension; Pacejka **and** brush tire models; RWD/FWD/AWD; open/locked/LSD diff; manual clutch; manual + automatic gearbox; tire wear; BSFC fuel. Credits "Wolfe's" car-sim tutorial and Bastiaan Olij's vehicle demo. | Made for 4.1, needs a port check on 4.5.1 + Jolt |
| [jreo03/g4-svd](https://github.com/jreo03/g4-svd) (Simulacra Vehicle Dynamics, Godot 4 port) | MIT (© 2025, LICENSE read) | `config/features "4.5"` | Sim-grade raycast vehicle, newer tyre model; "vitavehicle alternative that's simpler" | **Assets listed in `borrowed_assets.txt` must be replaced before publishing**; pre-alpha |
| [jreo03/g-rcp2](https://github.com/jreo03/g-rcp2) (VitaVehicle) | MIT (© 2022, LICENSE read) | main = Godot 3; Godot 4 branch `godot-4.0.3-conversion` per search | Realistic car physics | Godot 3-era |
| [KenneyNL/Starter-Kit-Racing](https://github.com/KenneyNL/Starter-Kit-Racing) | MIT code (© 2023 Kenney), models/sounds CC0 | HEAD `config/features "4.6", "Forward Plus"` | **Arcade "sphere car"**: a rolling RigidBody3D sphere provides physics; the visual model follows, is aligned to the ground normal via a raycast, leans, and has smoke trails, screech/engine/impact sounds | **HEAD needs 4.6** (older commits may target earlier 4.x, unverified) |
| [Seerban/godot-vehicle](https://github.com/Seerban/godot-vehicle) | MIT (GitHub API) | `"4.6"` | Custom raycast vehicle; Wheel class applies suspension + grip; separate drag/downforce; "LD" simplified physics for non-player vehicles; grip-usage UI | **Needs 4.6** |
| [kakoiihito/Shift](https://github.com/kakoiihito/Shift) | MIT (© 2026, LICENSE read) | `"4.7", "GL Compatibility"` | 100+ tuning parameters (per listing) | **Needs 4.7** |
| [Tobalation/GDCustomRaycastVehicle](https://github.com/Tobalation/GDCustomRaycastVehicle) | MIT (API) | Godot 3.x (README) | Sphere-cast drive elements, tracks/hover | Godot 3 |
| [Dechode/Godot-Simple-Vehicle](https://github.com/Dechode/Godot-Simple-Vehicle) | MIT (API) | unknown (`physics_engine="GodotPhysics"`) | simpler variant | version unverified |
| [jonri/godot-raycast-vehicle](https://github.com/jonri/godot-raycast-vehicle) | MIT (API) | last push 2019 → Godot 3 | | Godot 3 |
- Not recommended / unverified licence: `rishabhsinghio/Godot-Simple-Motorcycle-Physics` (listed as MIT for 4.5 on the asset library per search, but no LICENSE file found at repo HEAD), `tomaga/VehicleSuspensionProject` (notabug, licence not found), `kv-vehicle` (itch, licence not shown), `DAShoe/godot-easy-vehicle-physics` (asset listing says MIT/4.3, repo LICENSE not found). — search summaries + raw.githubusercontent checks
- Kenney's arcade controller (MIT, read for technique only): steering yaw rate = input × grip(speed clamped 0.2–1.0) × 4 × direction, smoothed with `lerp(…, delta*4)`. Throttle speed is lerped (accelerate `delta*6`, brake `delta*8`, reverse to half speed). The visual model aligns to the ground normal with `interpolate_with(…, 0.2)` and gets a small bounce on landing. — [Starter-Kit-Racing scripts/vehicle.gd](https://raw.githubusercontent.com/KenneyNL/Starter-Kit-Racing/HEAD/scripts/vehicle.gd)

### Inferences
**Decision:** Replace the current kinematic van driver with a RigidBody3D raycast vehicle. Reasons: props and NPC ragdolls react physically, weight transfer and body roll emerge naturally, and Jolt handles van-vs-crate collisions. Keep wheels as raycasts/shapecasts. **Never use physical RigidBody wheels on Jolt defaults**: a 0.35 m wheel at 100 km/h spins at about 79 rad/s, above Jolt's `max_angular_velocity` default of 47.12 rad/s. Use a ShapeCast3D (sphere, r = wheel radius) per wheel if raycasts snag on curbs or kerbs (Tobalation's finding).

**Van baseline (assumed 2,800 kg loaded Sprinter/Crafter-class; mass not sourced):**
| Quantity | Value | Derivation |
|---|---|---|
| Corner mass | 700 kg | 2800/4 (ignore 55/45 front bias at first) |
| Ride frequency | 1.3–1.5 Hz | soft van; k = m(2πf)² |
| Spring k | ≈ 50,000–60,000 N/m per wheel | 700·(2π·1.4)² ≈ 54,000 |
| Static sag | ≈ 0.12–0.13 m | m·g/k |
| Suspension travel | 0.25 m; rest length so sag ≈ 45% of travel | |
| Critical damping | ≈ 12,300 N·s/m | 2√(k·m) |
| Bump damping | ζ 0.25 → ≈ 3,000 N·s/m | |
| Rebound damping | ζ 0.4 → ≈ 5,000 N·s/m | rebound > bump (matches the Godot doc guidance) |
| Anti-roll per axle | 15,000–30,000 N/m | F = (x_L − x_R)·k_ar applied + to the compressed side, − to the other |
| CoM | lower by 0.25–0.4 m below the geometric centre (`center_of_mass_mode = CUSTOM`) | GTA "rarely flips" arcade trick, in line with Godot's "keep origin low" note |
| Lateral grip | µ_peak ≈ 1.0 (front) / 0.95 (rear), falling to ≈ 0.75·µ_peak beyond the peak slip | GTA-like slightly loose rear; tune |
| Friction circle | √(F_long² + F_lat²) ≤ µ·F_normal | load-dependent, so weight transfer changes grip automatically |
| Handbrake | rear µ × 0.35–0.45 + rear wheel lock | gives controllable drift |
| Steering | 35° at standstill, linearly to ≈ 8–10° at 90 km/h; steer rate 2.5–3.5 rad/s; auto-countersteer 10–20% | arcade stability (GTA-like) |
| Downforce (arcade) | F = C·v², with C chosen so F ≈ 15–25% of weight at 100 km/h | GTA V uses arcade downforce per eddlm guide |
| Physics tick | 60 Hz is usually fine; go 90–120 Hz if springs jitter at high k | stiff springs + low tick rate = instability (forum finding) |

**Per-wheel force loop (original pseudocode in `_physics_process` or `_integrate_forces`):**
```
for each wheel w:
  hit = shapecast/raycast down from mount, length = rest + travel + radius
  if not hit: w.load = 0; continue
  x = clamp(rest + radius - hit_distance, 0, travel)          # compression
  v_point = body.linear_velocity + body.angular_velocity.cross(mount - body.global_position)
  v_susp = (x - w.prev_x) / dt                                 # or -v_point·up
  c = (v_susp > 0) ? c_bump : c_rebound
  Fn = max(0, k*x + c*v_susp)                                  # never pull the car down
  w.load = Fn
  fwd = wheel forward projected on hit normal;  side = wheel right projected on hit normal
  v_lat = v_point·side;  v_long = v_point·fwd
  slip = atan2(v_lat, max(|v_long|, 1.0))
  F_lat = -sign(v_lat) * mu(slip) * Fn                          # grip curve: linear to ~6-8°, peak, then 75%
  F_long = drive_force(w) - brake_force(w)*sign(v_long)
  scale friction-circle: if hypot(F_lat, F_long) > mu_peak*Fn → scale both down, mark "skidding" (smoke, screech)
  apply_force(hit_normal*Fn + side*F_lat + fwd*F_long, at contact point - body.global_position)
then anti-roll per axle, then downforce, then aerodynamic drag F = -0.5*rho*CdA*v|v| (van CdA ≈ 1.0–1.2 m², assumption)
```

**If VehicleBody3D is kept as a stop-gap (numbers derived from the 4.5.1 source formula, force ∝ chassis mass):**
- Static sag per wheel ≈ g/(4·k_stiffness) and ride frequency ≈ √k/π Hz. So `suspension_stiffness` 25 → sag ≈ 0.10 m and f ≈ 1.6 Hz (van-like). The 5.88 default would sag ≈ 0.42 m, more than the 0.2 m default travel, which explains why default cars sit on bump stops.
- Damping ratio ≈ d/√k. With k = 25: `damping_compression` ≈ 1.5 (ζ 0.3), `damping_relaxation` ≈ 2.0 (ζ 0.4).
- `wheel_friction_slip` acts like µ (max impulse ∝ load × frictionSlip): try front 1.2, rear 1.1, handbrake rear 0.4. Set `RigidBody3D.mass` to the real 2800 (default 40). Then scale `engine_force` and `brake` up proportionally from the doc hints (≈ 70–140 engine, 70–85 brake at 2800 kg). `wheel_roll_influence` 0.3–0.5 for visible but safe roll.
- These are approximations (ignores weight distribution and the contact-angle factor).

**Visible body roll/pitch (GTA "life"):** On top of the real suspension motion, add a *visual-only* chassis mesh offset driven by a damped spring on measured acceleration: roll_target = −a_lat·0.5–0.8°/(m/s²), pitch_target = a_long·0.3–0.5°/(m/s²), spring ω ≈ 8 rad/s, ζ ≈ 0.45 (one overshoot). This decouples "feel" from handling stability, the same idea as Kenney's visual model leaning over a physics sphere.

**Engine RPM + gears for sound:** rpm = |v_long_driven_wheels| / r_wheel · gear_ratio · final_drive · 60/(2π), clamped to idle 800 – redline 4,500 for a diesel van. Automatic gearbox: upshift at ≈ 3,600 rpm, downshift at ≈ 1,500 rpm, 0.35 s torque cut on shift (audible dip). Feed rpm and throttle load to the engine-sound crossfade (idle/low/mid/high loops, pitch = rpm/loop_rpm). Dechode's MIT project has a working manual/auto gearbox and clutch to study.

**Collision response with props and NPCs:**
- Props: automatic once the van is a RigidBody3D. Give props realistic mass so a 2.8 t van shoves a 12 kg bin. Clamp the per-frame impulse the van receives from tiny props (or put bottles and cups on a layer the van's main shape ignores, letting only a "bumper" Area3D kick them) so the van doesn't "hit a wall" on a cone.
- NPCs "jump aside": add an Area3D/ShapeCast "danger cone" in front of the van whose length = speed × 0.8–1.2 s. NPCs inside it pick a dodge direction = sign(dot(van_right, npc_pos − van_pos)) and play a dive/step-aside animation with root motion of 1.5–2.5 m. Reaction delay randomised 0.15–0.4 s (some "freeze" for comedy). If contact still happens: < 3 m/s → stumble (partial ragdoll, see Q5); ≥ 3 m/s → full ragdoll + impulse = van_velocity × npc_mass × 0.6 + 2 m/s upward. Apply penalties (reputation) for gameplay.

### Gaps
- No primary Rockstar/GDC source on GTA V handling was found. Only modder documentation, with partially conflicting field meanings.
- The Toyful Games video itself (formulas, parameter values) could not be accessed. Only a secondary summary was available.
- VehicleBody3D behaviour specifically under Jolt in 4.5 was not documented anywhere I found. It is implemented in scene code with raycasts, so it is presumably engine-agnostic, but that is unverified.
- Van mass, CdA, and tire curve values are assumptions from general vehicle knowledge, not sourced.
- No GDC talk on arcade-sim handling ("Space Dust Racing", "Marco Monster car physics") could be fetched in this session.

---

## 4. Pressure-washer water jet and vacuum hose

### Takeaway
No primary FuturLab source explains PowerWash Simulator's jet rendering. The industry-standard recipe (from VFX breakdowns and forums) is a **stream mesh/spline with 2 offset scrolling textures**, plus **droplet particles**, **fine mist**, and **impact splashes (mesh particles or flipbooks)**. Cleaning/wetness is done with **mask painting**, not fluid simulation. In Godot 4.5, droplets can collide via `GPUParticlesCollisionHeightField3D` (follow camera, outdoor) or a baked `GPUParticlesCollisionSDF3D` (cabin interior). Splashes can be spawned with **sub-emitters at collision**. Vacuum suction maps to `GPUParticlesAttractor3D` plus scripted forces on small rigid bodies.

### Cited Findings
- PowerWash Simulator was made in Unity. The 80.lv article by FuturLab lead designer Dan Chequer calls the **multilayer dirt system** "a breakthrough moment", with tougher dirt hidden beneath easier dirt, which motivates equipment upgrades. Dirt placement is identified early in level production. — [80.lv: Level design of PowerWash Simulator](https://80.lv/articles/level-design-of-powerwash-simulator); [Wikipedia](https://en.wikipedia.org/wiki/PowerWash_Simulator) (via search summary)
- A Steam user felt the washer behaved "less like a pressure washer, and more like a... Laser gun, just evaporating the dirt". That is evidence the cleaning is a simplified model (anecdotal). — [Steam discussion](https://steamcommunity.com/app/1290000/discussions/0/3198115500351491837)
- A fan on the Roblox DevForum guesses that PowerWash's spray "block" aligns to surface normals (unconfirmed). — [Roblox DevForum](https://devforum.roblox.com/t/how-would-i-go-about-making-a-power-washing-system/1412032)
- A third-party Unreal pressure-washer VFX pack (Mythforge, not FuturLab) offers pinpoint jet, fan jets and surface-cleaner spray. Dirt removal works by clearing a grime material along the jet's path, and jets/hoses are looping effects while splashes are one-shots. — [Unreal forum: Mythforge Pressure Washer & Cleaning VFX](https://forums.unrealengine.com/t/mythforge-games-pressure-washer-cleaning-vfx/2872850)
- Water-stream VFX techniques: scroll two versions of the same texture offset in speed and alignment (Death Stranding waterfalls). Layer surfaces with differently scrolling textures so the mismatch hides repetition. A GTA V fountain reportedly uses a spline with camera-facing quads. A stream can be "one texture sample and some scrolling with a multiply for falloff", mapped to a tunnel via a triangle fan. — [simonschreibt.de](https://simonschreibt.de/?p=9774); [gamedev.net waterfall thread](https://gamedev.net/forums/topic/513958-any-advice-on-drawing-waterfalls/); [Polycount](https://polycount.com/discussion/comment/1579503/) (via search summary)
- Jedi: Fallen Order splashes: mostly **mesh particles with a refraction shader**; smaller splashes use flipbook sprite particles. — [simonschreibt.de: Jedi Fallen Order splishy splashy](https://simonschreibt.de/gat/jedi-fallen-order-splishy-splashy/)
- A commercial running-water VFX is structured as main flow + "small water drops that spray out from the source" + "an additional fine water mist". — [Unity Asset Store: Running Water VFX](https://assetstore.unity.com/packages/vfx/particles/running-water-vfx-270382)
- Godot GPU particle collision: particles only collide with `GPUParticlesCollision*` nodes, not PhysicsBody3D. There are four types: Box, Sphere, SDF, HeightField. **HeightField** is built at runtime from meshes in its extents matching the cull mask, is "very useful for large outdoor areas", has a `Resolution` (low = faster, misses small meshes), an `Update Mode` (`When Moved` is cheap; `Always` for dynamic objects) and `Follow Camera Enabled`. **SDF** must be **baked in the editor** (static), can represent holes/overhangs, costs more, and is best for small-to-medium areas, with a `Thickness` to stop fast particles penetrating. — [Godot 4.5 docs: 3D Particle collisions](https://docs.godotengine.org/en/4.5/tutorials/3d/particles/collision.html) (read from [source](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/particles/collision.rst)); [ParticleProcessMaterial class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ParticleProcessMaterial.xml)
- `ParticleProcessMaterial`: `collision_mode` (Rigid/Hide on contact), `collision_bounce`, `collision_friction`, `collision_use_scale`. `sub_emitter_amount_at_collision` combined with `COLLISION_HIDE_ON_CONTACT` "can be used to achieve effects such as raindrops" (spawn splash on hit). Also `sub_emitter_keep_velocity`. — [ParticleProcessMaterial class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ParticleProcessMaterial.xml)
- Particle attractors (Box, Sphere, VectorField) need `Attractor Interaction` enabled on the ParticleProcessMaterial. `Strength` > 0 pulls and < 0 pushes. `Attenuation` sets falloff. `Directionality` 0 = pull to centre, 1 = along local −Z. There is a known cull-mask issue (#61014) noted for 4.0. — [Godot 4.5 docs: 3D Particle attractors](https://docs.godotengine.org/en/4.5/tutorials/3d/particles/attractors.html) (read from [source](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/3d/particles/attractors.rst))
- Wet surfaces: rough porous materials darken when wet (total internal reflection at the liquid-air interface lowers albedo). — [Lekner & Dorf, "Why some things are darker when wet"](https://www.wgtn.ac.nz/scps/staff/pdf/darkerwhenwet.pdf). A 2026 wet-ground rendering paper uses water albedo ≈ 0.02, water roughness ≈ 0.1, and lerps roughness from dry to water by a wetness intensity. — [arXiv 2603.26546 (AutoWeather4D)](https://arxiv.org/pdf/2603.26546). Artists report albedo also gains saturation when wet (anecdotal). — [Polycount](https://polycount.com/discussion/comment/2313787/)

### Inferences
**Jet build (Godot 4.5.1, original recipe):**
1. **Core stream:** a MeshInstance3D "ribbon tube" (8–12 sided, 2–4 cm diameter at the nozzle, widening to ≈ 8–15 cm at 2 m for a fan nozzle). Bend it along a slight ballistic arc (exit speed for visuals 25–40 m/s; real 150 bar water would leave at up to √(2ΔP/ρ) ≈ 170 m/s theoretically, but visually it reads as a straight rod, so a tiny sag is enough). Its length = RayCast3D hit distance (max ≈ 4–6 m effective range, a gameplay choice). Shader: unshaded/transparent, two noise textures scrolled at different speeds (e.g. 6 and 9.5 UV/s) multiplied, fresnel-bright rim, `SCREEN_TEXTURE` refraction (Forward+ supports it), alpha falloff with length, slight width jitter by noise in VERTEX.
2. **Droplets:** GPUParticles3D, 300–800 particles, lifetime 0.4–0.8 s, initial velocity ≈ 15–25 m/s in a 2–8° cone (fan nozzle: flattened cone), gravity 9.8, `collision_mode = Hide on contact` + `sub_emitter_amount_at_collision` 2–4 → splash sub-emitter.
3. **Mist:** 20–60 large (0.3–0.8 m) soft billboard particles, alpha 0.05–0.15, slow (1–3 m/s), lifetime 1–2 s, emitted along the stream and at impact. Gives the "it really sprays" haze, especially when backlit by the sun.
4. **Impact splash:** sub-emitter (flipbook sprites) plus a short-lived mesh "sheet" particle aligned to the hit normal (Jedi technique). Scale the splash with the incidence angle: grazing hits produce a long streak, perpendicular hits a radial crown.
5. **Collision for droplets:** outdoors, one `GPUParticlesCollisionHeightField3D` with `follow_camera_enabled = true`, extents ≈ 20 × 10 × 20 m, resolution 512–1024, update mode *When Moved*. Inside the cabin, a small baked `GPUParticlesCollisionSDF3D` per cabin prefab (static, bake once). A `GPUParticlesCollisionBox3D` on the van for the hood.
6. **Wet/clean masks:** each cleanable surface gets a low-res mask texture (e.g. 256–512²) in a SubViewport or `ImageTexture` updated by painting a soft brush at the raycast hit UV. Note: Jolt returns `face_index = -1` unless `queries/enable_ray_cast_face_index` is enabled (+25% ConcavePolygonShape memory). Getting UV from a hit requires face index + mesh data, or use triplanar/world-space masks. Two masks: `dirt` (removed by jet, multi-layer like PowerWash) and `wetness` (added by jet, dries over 20–60 s).
7. **Wetness shader:** `albedo *= mix(1.0, 0.55–0.7, wet)` (darken porous plastic and asphalt more, metals less), saturation +10–20%, `roughness = mix(roughness, 0.08–0.15, wet)`, optional puddle mask where roughness → 0.05 and the normal flattens. Use the arXiv lerp approach (water albedo 0.02, roughness 0.1).
8. **Feedback:** camera micro-shake (0.2–0.4° noise) and controller rumble while spraying; nozzle recoil; pump-motor audio rising when triggered. The pressure-washer engine sound is a strong part of the fantasy (cross-check with the audio research).

**Vacuum hose:**
- Visual: `GPUParticlesAttractorSphere3D` at the nozzle, radius 0.6–1.0 m, strength 8–20, attenuation curve steep near the centre, directionality 0.5–0.8 so particles stream *into* the hose axis. Dust/liquid particles have `attractor_interaction_enabled`. Emit "slurp" droplets from the tank surface. Note that attractors only affect GPU particles.
- Physics: small RigidBodies (paper, cups, TP) within a 1.2 m cone get `apply_central_force(dir_to_nozzle * strength * (1 - d/r)^2)`, with strength chosen so a 0.02 kg cup accelerates at ≈ 15–30 m/s². At d < 0.15 m → "schlürf" sound, return to pool, increment tank fill. Heavier items (bottle > 0.3 kg) only wobble, and the hose "clogs": audio pitch rises and flow particles stop.
- Hose itself: a chain of 8–15 capsule RigidBodies with PinJoint3D, or (cheaper) a Path3D/Curve3D with a verlet rope script rendered with a tube mesh. Jolt doesn't support PinJoint3D `bias/damping/impulse_clamp`, so a scripted verlet rope gives more control.

### Gaps
- No FuturLab/PowerWash Simulator primary technical source (GDC talk, tech blog) on jet rendering, dirt-mask resolution or the water shader was found.
- No Godot-specific open-source (MIT/CC0) pressure-washer project was found. GitHub search for "godot water hose particles" returned nothing.
- Lagarde's "Water drop – physically based wet surfaces" blog (frequently cited numbers) could not be retrieved, so the wetness multipliers above are partly my estimates, anchored by the arXiv values.
- Real pressure-washer specs (bar, L/min, effective range) were not sourced.

---

## 5. Secondary motion / "juice" (bunting, lamps, wind trash, NPC stumbles, slipping)

### Takeaway
Do most secondary motion **on the GPU or with lightweight springs, not real physics**. Flags and bunting use vertex shaders with pinned edges and world-space phase. Light strings and lamps use `SpringBoneSimulator3D` (skeleton-based, has `external_force` for wind) or scripted pendulums. Trash uses a few lightweight RigidBodies with wind force. NPC stumbles use **partial ragdoll** via `PhysicalBoneSimulator3D` (start simulation on selected bones) blended through `SkeletonModifier3D.influence`. With Jolt in 4.5, SoftBody3D ignores Area3D wind, which is another reason to use shaders for cloth.

### Cited Findings
- Flag shader pattern: offset vertices by `sin(UV.x·frequency − TIME·speed)·amplitude·UV.x` so the pinned edge (UV.x = 0) stays still. GDQuest's version uses a noise texture and dampens displacement near the attached side (tagged Godot 3.x). A Godot 4.3 "simple wind sway" shader offsets vertices with sines of position + `TIME·wind_speed` with strength/direction uniforms. The official docs use vertex colour (red) as a per-vertex sway mask. — [godotshaders: 3D simple animated flag](https://godotshaders.com/?p=2821); [GDQuest 3D flag shader](https://www.gdquest.com/library/shader_3d_flag); [godotshaders: Simple wind sway](https://godotshaders.com/shader/simple-wind-sway/); [Godot docs: Making trees (4.3)](https://docs.godotengine.org/en/4.3/tutorials/shaders/making_trees.html) (via search summary; godotshaders licences are per-shader and were not verified)
- Jolt (4.5): "Jolt does not currently support any interactions between SoftBody3D and Area3D, such as the wind and gravity properties found on Area3D." — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html)
- `SpringBoneSimulator3D` (in 4.5.1) is a SkeletonModifier3D "used to wiggle hair, cloth, and tails" that "attempts to return the original pose after modification". It works on root→end bone chains (no Y-branches), with per-joint stiffness/drag/gravity/radius, collisions, and `external_force` ("useful for effects such as wind"). — [SpringBoneSimulator3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/SpringBoneSimulator3D.xml)
- `PhysicalBoneSimulator3D` parents PhysicalBone3D nodes and applies simulation to the Skeleton3D. It has `physical_bones_start_simulation`, `physical_bones_stop_simulation`, `is_simulating_physics` and collision exception methods. The ragdoll tutorial shows partial simulation by passing bone names, and recommends removing tiny/utility bones (one bone for the hand, not per finger) for performance. — [PhysicalBoneSimulator3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/PhysicalBoneSimulator3D.xml); [Godot 4.5 docs: Ragdoll system](https://docs.godotengine.org/en/4.5/tutorials/physics/ragdoll_system.html) (read from [source](https://raw.githubusercontent.com/godotengine/godot-docs/4.5/tutorials/physics/ragdoll_system.rst))
- `SkeletonModifier3D.influence` (default 1.0) "is used by Skeleton3D to blend". — [SkeletonModifier3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/SkeletonModifier3D.xml)
- MIT active-ragdoll references on GitHub (licence via GitHub API, versions not individually verified): CBerry22/Active-Ragdoll---Physics-Animations-in-Godot-4.0 (★160, MIT, 2023); PiCode9560/Godot-4-Active-ragdoll (★43, MIT, 2024); ImmersiveRPG/ExampleRagdoll (★28, MIT, 2024); DanilKhmyrov/godot-active-ragdoll (★17, MIT, pushed 2026-12). — [GitHub search API results](https://github.com/search?q=godot+active+ragdoll&type=repositories)
- CharacterBody3D `platform_*` properties: floor bodies propagate their velocity to the character by default (`platform_floor_layers` all), and on leaving, the platform velocity is applied (`platform_on_leave` 0). — [CharacterBody3D class ref 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/CharacterBody3D.xml)

### Inferences
- **Bunting/Wimpelketten (village fair!):** One MultiMesh per string (hundreds of pennants = 1 draw call). Vertex shader: pinned at the top edge (UV.y = 0). Displacement = `sin(dot(world_pos.xz, wind_dir)·0.8 − TIME·wind_speed·2.5 + instance_phase)·amp·UV.y²` plus a second, smaller, faster harmonic (×2.3 frequency, ×0.3 amplitude) and slow gust modulation `0.6 + 0.4·sin(TIME·0.3)`. Amp 0.05–0.15 m. Global uniforms (`wind_dir`, `wind_strength`) shared with trees, flags, trash and the light strings so everything moves coherently. Also sag the string with a catenary-like parabola in the vertex shader.
- **Light strings / hanging lamps:** For decorative fairground strings, use a vertex sway on the bulbs (cheap). For a lamp the player or van can hit, use a scripted damped pendulum (θ'' = −(g/L)·sin θ − c·θ' + external, c ≈ 0.3–0.6 1/s) that reacts to impulses from the van's Area3D or a sprayed water jet (yes: spraying lamps makes them swing, which is satisfying). `SpringBoneSimulator3D` with `external_force = wind` suits skinned items (banners, sausage-stand awnings, NPC hair).
- **Trash in wind:** ≤ 20–30 active "wind trash" RigidBodies near the player (cups 0.02 kg, paper 0.005 kg, linear_damp 2–3, angular_damp 1). Each physics tick apply `wind · drag_coeff · (0.5 + noise(t + id))` with random upward lift spurts. Despawn and respawn upwind outside the view. Pool them.
- **Ragdoll-lite stumble (Rocketbox avatars):** Create a physical skeleton once (spine, upper arms, forearms, head, thighs, shins; skip fingers per docs). On a light hit (< 3 m/s, shoulder bump, water jet to the face): start simulation on upper-body bones only, apply an impulse of 30–80 N·s to the hit bone, tween `PhysicalBoneSimulator3D.influence` 0 → 0.5 → 0 over 0.6–0.9 s while the AnimationTree plays a "stagger" clip. On a hard hit (≥ 3 m/s or van): full simulation + `influence = 1`, then after rest (or 2–3 s) blend to a get-up animation. Spraying NPCs with the pressure washer should trigger "flinch / cover face / stumble back", a cheap comic payoff.
- **Player slipping on puddles:** Puddle = Area3D (or the wetness mask sampled under the player). When wet: player acceleration drops from ≈ 30 to ≈ 4–6 m/s², deceleration from ≈ 40 to ≈ 3 m/s² (sliding). If speed > 4 m/s and the turn rate is high, or on sudden stop: a 15–25% chance of a "slip" event with camera roll 8–15°, a pitch dip, a short lateral impulse, a 0.5 s control lock and a "quietsch + platsch" sound. Never trigger more than once per 5 s (frustration guard).
- **Van-to-world juice:** bunting and light strings near a passing van get a local wind impulse (pass van position and speed as shader uniforms → vertex offset falloff) so the van "blows" the decorations, a cheap GTA-like world reaction.

### Gaps
- Licences of individual godotshaders.com shaders were not verified. Write the shaders yourself (patterns above are generic math).
- No sources were found on "wind-blown trash" implementations or puddle-slip mechanics in shipped games. The numbers above are design estimates.
- The ragdoll repos' Godot versions and compatibility with Rocketbox skeletons were not checked.

---

## 6. Jolt in Godot 4.4/4.5: enabling, settings, known issues

### Takeaway
In 4.5.1, Jolt is built in but **opt-in** and officially "not finished, experimental, lacks feature parity". Set `physics/3d/physics_engine = "Jolt Physics"`, then Save & Restart. **Godot 4.6** removed the experimental label and made Jolt the default for *new* projects (flag: 4.6+). The main caveats for this game are unsupported soft-joint parameters, estimated contact impulses, `face_index` off by default, no SoftBody–Area interaction, kinematic contacts opt-in, and the experimental separate thread.

### Cited Findings
- Enable: "set Project Settings > Physics > 3D > Physics Engine to `Jolt Physics`. Once you've done that, click the Save & Restart button." Jolt was added as an alternative in 4.4. The built-in module is "considered **not finished**, **experimental**, and **lacks feature parity** with both Godot Physics and the Godot Jolt extension". The Godot Jolt extension is now in maintenance mode. — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html)
- In 4.5.1, `physics/3d/physics_engine` default = "DEFAULT", which "is currently equivalent to GodotPhysics3D". — [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Godot 4.6 release: the team is "confident enough to remove the experimental label and make Jolt the default physics engine for all new 3D projects". Existing projects keep their setting. A proposal planned the engine-wide default for 4.7 (plan, not confirmed). — [Godot 4.6 release page](https://godotengine.org/releases/4.6/); [godot-proposals #12289](https://github.com/godotengine/godot-proposals/issues/12289) (via search summary)
- Known differences/issues (4.5): unsupported joint soft-limit properties (see Q1); single-body joint world-node semantics; collision margins shrink-then-round (`collision_margin_fraction` 0.08); Baumgarte stabilisation is position-only (no overshoot but slower depenetration; factor 0.2); ghost-collision mitigation (active edge threshold 0.8727 rad ≈ 50°, enhanced internal edge removal on for simulation and motion queries, off for shape queries) that does **not** apply between two different bodies; temporary memory buffer 32 MiB; ray `face_index` = −1 unless enabled (+~25% ConcavePolygonShape memory); kinematic contacts opt-in; contact impulses estimated; no SoftBody3D–Area3D interaction; WorldBoundaryShape3D limited to 2000 m size; thread-safety supports "Run On Separate Thread" but "has not been tested very thoroughly ... experimental". With Jolt and the separate thread, errors refer to nodes as `<unknown>`. — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html); [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Settings renamed from the extension (`physics/jolt_3d/*` → `physics/jolt_physics_3d/*`), e.g. `sleep/enabled` → `simulation/allow_sleep`, `solver/velocity_iterations` → `simulation/velocity_steps`, `continuous_cd/*` now fractions. The extension's special joint nodes (JoltHingeJoint3D etc.) are **not** included in the module. — [Using Jolt Physics 4.5](https://docs.godotengine.org/en/4.5/tutorials/physics/using_jolt_physics.html)
- A forum user on 4.4.1 reported "unusable" Jolt joint settings (the unsupported properties). — [Godot forum: Unusable Jolt Settings](https://forum.godotengine.org/t/unusable-jolt-settings/109075) (via search summary)
- `physics/common/physics_interpolation` (default false): the renderer interpolates transforms between the last two physics ticks so motion is smooth "even when physics ticks do not coincide with rendered frames". — [ProjectSettings 4.5.1](https://github.com/godotengine/godot/blob/4.5.1-stable/doc/classes/ProjectSettings.xml)
- Jolt and the core libraries are MIT: JoltPhysics (© 2021 Jorrit Rouwe) and godot-jolt (© Mikael Hermansson and contributors). — [JoltPhysics LICENSE](https://github.com/jrouwe/JoltPhysics/blob/master/LICENSE); [godot-jolt LICENSE.txt](https://github.com/godot-jolt/godot-jolt/blob/master/LICENSE.txt)

### Inferences
**Recommended project settings for Dixi Dynasty on 4.5.1:**
| Setting | Value | Reason |
|---|---|---|
| `physics/3d/physics_engine` | `Jolt Physics` | Better stacking/settling (dice report), faster broadphase, future default in 4.6 |
| `physics/common/physics_ticks_per_second` | 60 (try 90–120 only if the van suspension jitters) | |
| `physics/common/physics_interpolation` | **true** | Smooth first-person camera and van on 120–165 Hz monitors. Call `reset_physics_interpolation()` after teleports. |
| `jolt_physics_3d/simulation/velocity_steps` / `position_steps` | 10 / 2 (default). Raise to 12–15 / 3 only if bin stacks wobble | |
| `jolt_physics_3d/simulation/sleep_velocity_threshold` / `sleep_time_threshold` | 0.03 / 0.5 (default). Raise threshold to 0.05 for faster settling of TP rolls | |
| `jolt_physics_3d/limits/max_angular_velocity` | default (47 rad/s). Only relevant if any physical wheels exist (avoid) | |
| `jolt_physics_3d/queries/enable_ray_cast_face_index` | true **only** if pressure-washer mask painting needs triangle UVs from concave meshes | +25% concave memory |
| `jolt_physics_3d/simulation/generate_all_kinematic_contacts` | false | Keep cheap. Use Area3D or the van-as-RigidBody instead. |
| `physics/3d/run_on_separate_thread` | false (experimental with Jolt) | |
| Joints | Don't set HingeJoint3D/PinJoint3D soft params (ignored + warning). Script springs instead. | |
- Large open world: the 2000 m WorldBoundaryShape3D limit and float precision suggest keeping each fair map within a few km of origin, or using origin shifting.

### Gaps
- No quantitative 4.4/4.5 benchmark (Jolt vs GodotPhysics, bodies vs ms) was found in sources reachable in this session.
- The detailed 4.6 changelog for Jolt (which of the 4.5 limitations were fixed, e.g. SoftBody–Area) could not be read. The search summary only hints that newer docs describe overlap signals as supported. Verify before relying on it.

---

## 7. What devs say about making physics feel satisfying (Reddit/YouTube/forums)

### Takeaway
Direct Reddit, YouTube and TikTok content could not be fetched. From forums and search summaries, the recurring advice is: **sound scaled by impact strength with pitch/variant randomisation**, **realistic mass + higher damping + friction** to avoid "floaty", sometimes **slightly stronger gravity**, **juice layers** (camera shake, hit-stop, particles), and **writing your own controller** for core mechanics (Toyful). The Godot forum also has a "game feel checklist" (hit stop, trauma shake, coyote time).

### Cited Findings
- Sound: a collision sound feels mechanical if it plays identically every time. Scale volume with impact force, randomise pitch slightly, use 2–4 variants. — [godotforums: realistic collision sounds](https://godotforums.org/d/25893-realistic-collision-sounds-of-3d-objects) (via search summary)
- Floatiness: even very large mass + damping 1.0 can still look like objects "floating in water" when falling. Mass alone isn't enough. — [Unreal forum: Why are physics objects so floaty?](https://forums.unrealengine.com/t/why-are-physics-objects-so-floaty/385461) (via search summary)
- Gravity: some devs raise gravity from the default −980 cm/s² to −1500…−2000 cm/s² (≈ 15–20 m/s²) so falls feel weighty, at the cost of changing global physics. — Unreal forum threads via search summary ([example](https://forums.unrealengine.com/t/why-my-physics-objects-fall-to-the-ground-so-slow/81364))
- Heavy feel for carried objects: "Fast interp speed = light object ... Slow interp speed = heavy object → slow movement with swing". Use physical materials with friction/density for heavy props. — [Polycount: improving the concept of weight with physics objects](https://polycount.com/discussion/218359/improving-the-concept-of-weight-with-physics-objects-in-unreal) (via search summary)
- Damping semantics: linear damping resists translation, angular damping resists rotation, and "even a value of 1.0 has a substantial effect". — [Unreal docs: Physics damping](https://dev.epicgames.com/documentation/unreal-engine/physics-damping-in-unreal-engine)
- Jolt fixed a floaty, slow-settling feel for dice in Godot. — [Godot forum: floaty dice](https://forum.godotengine.org/t/how-to-fix-a-floaty-dice/100793) (via search summary)
- Godot "Game feel checklist for Godot 4 (hit stop, trauma shake, coyote time and more)" exists on the official forum. GDQuest's juicy-attack guide recommends layering VFX, sound and animation and warns that too much anticipation makes controls feel unresponsive. — [Godot forum game-feel checklist](https://forum.godotengine.org/t/game-feel-checklist-for-godot-4-hit-stop-trauma-shake-coyote-time-and-more/145340); [GDQuest: Juicing up your game attacks](https://www.gdquest.com/library/juicy_attack) (via search summary)
- Toyful Games' reasoning: write core mechanics (car physics) yourself so you keep control as the game evolves. — [Toyful video summary](https://opentools.ai/youtube-summary/making-custom-car-physics-in-unity-for-very-very-valet)
- Frictional: physics for all interactions was chosen partly for cost. Their main lesson was that doors needed a week of tuning and must "stay" where the player leaves them. — [Frictional blog](https://frictionalgames.com/?p=813); [Game Developer interview](https://www.gamedeveloper.com/game-platforms/interview-how-frictional-games-does-frightening-without-fighting)

### Inferences (concrete checklist for "krasse, smooth Game Physics")
1. **Real units, real masses** (Q2 table). Jolt + default damping 0.1 is fine for most props. Raise angular_damp to 0.5–1 only for things that spin unrealistically (TP rolls, cups).
2. **Every contact makes a sound scaled by relative normal velocity** (threshold ≈ 0.5 m/s, 2–4 variants, pitch ±8%, volume ∝ v/6 m/s, cooldown 60–100 ms, material pairs: plastic-on-asphalt, glass-on-stone, metal bin).
3. **Small hit-stop** only for big impacts (van into bin at > 8 m/s: 40–60 ms time-scale 0.1, plus 0.15 s trauma camera shake). Never for routine prop bumps.
4. **Physics interpolation ON** + 60 Hz physics, which is the single biggest "smoothness" win at high refresh rates.
5. **Player-object interaction via forces with clamps** (door torque clamp, push impulse with mass ratio and the `rel` check). Clamped forces make heavy things feel heavy, and unclamped ones make everything feel like styrofoam.
6. **Visual-only secondary layers** (van body roll spring, bunting shader, NPC flinch) give "GTA life" without destabilising the simulation.
7. **Tuning UI:** expose all spring/damper/grip values as `@export` and in an in-game debug panel. Toyful and Frictional both stress long tuning passes.

### Gaps
- No Reddit (r/godot, r/gamedev), YouTube, TikTok or X content could be accessed directly (network policy blocked reddit.com and youtube.com). Searches returned no Reddit threads. Claims attributed to "devs" above come from Godot/Unreal/Polycount forums and are anecdotal.
- No quantitative player-research data on what makes physics "satisfying" was found.
