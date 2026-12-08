extends Node
## Globaler Signal-Bus. UI, Sound und später Steam (Achievements/Cloud)
## hängen sich hier an, ohne die Spiellogik zu kennen.

@warning_ignore_start("unused_signal")
signal achievement_unlocked(id: String)
signal goal_completed(index: int, reward: float)
signal purchase_made(item_id: String)
signal language_changed
signal settings_changed
signal game_saved
signal toast(text: String, kind: String)
@warning_ignore_restore("unused_signal")
