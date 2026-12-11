# TODO – Dodge the Creeps (Sandbox, Phase 1)

Häkchen setze ich selbst (oder Claude Code nach meiner Bestätigung).

## Setup
- [x] Projekt in Godot angelegt, Assets importiert
- [x] Git-Repo initialisiert, erster Commit „Project setup“

## Tutorial „Your first 2D game“
- [x] 1. Setting up the project (Fenstergröße 480×720, Stretch-Modus)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/01.project_setup.html
- [x] 2. Creating the player scene (Area2D, AnimatedSprite2D, CollisionShape2D)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/02.player_scene.html
- [x] 3. Coding the player (Input, `_process`, eigenes Signal `hit`)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/03.coding_the_player.html
- [x] 4. Creating the enemy (RigidBody2D, VisibleOnScreenNotifier2D)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/04.creating_the_enemy.html
- [x] 5. The main game scene (Instanzen, Timer, Path2D + PathFollow2D zum Spawnen)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/05.the_main_game_scene.html
- [x] 6. Heads up display (CanvasLayer, Label, Button, Signale nach oben)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/06.heads_up_display.html
- [x] 7. Finishing up (Hintergrund, Musik, Tastatur-Shortcut)
  - https://docs.godotengine.org/en/stable/getting_started/first_2d_game/07.finishing-up.html

## Reflexion für Tower of Exile
- [ ] Kurz notieren: Was davon nehme ich mit? (Spawner, HUD, Signale, Pfade) – in `docs/learning_notes.md` unter „Meine Reflexion“

## Danach (optional)
Reihenfolge wie geplant (Anleitungen: `docs/feature_instructions.md`):
- [ ] 1. Highscore: Top 3 oben links im HUD, bei Game Over aktualisieren (Arrays, sort_custom/Lambdas, call down)
  - Entscheidungen: Score 0 kommt in die Liste, Gleichstände werden normal mit aufgenommen
  - [ ] Teil 2: Highscores speichern (`user://`, ConfigFile), funktioniert auch im exportierten Spiel
- [ ] 2. Spielfeld vergrößern (Fenstergröße, MobPath, StartPosition, HUD-Layout prüfen)
- [ ] 3. Schwierigkeit steigt mit der Zeit (MobTimer schneller, Mobs schneller)
- [ ] 4. Pause mit Esc (`get_tree().paused`, `process_mode`, HUD läuft weiter)
- [ ] 5. Leben: 3 Herzen oben rechts im HUD, bei Treffer verschwindet eins (HBoxContainer, kurze Unverwundbarkeit, ggf. Blinken per Tween)
  - Offen: Herz-Grafik (nicht im Asset-Pack)

Weitere Ideen (ohne Reihenfolge):
- Power-up, z. B. Schild (neue Area2D-Szene, Gruppen, Signale)
- Lautstärke-Regler (Audio-Busse, HSlider)
- Controller-Support (`Input.get_vector`)
