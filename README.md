# Dodge the Creeps – Extended

My first Godot project: the official tutorial [Your first 2D game](https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html), plus five features I added on top to learn more about the engine.

This is a learning project, not an original game. The base game, its idea and most of its assets come from the Godot tutorial.

![Gameplay](docs/media/gameplay.gif)

## What I added

| Feature | What it does | Godot concepts |
|---|---|---|
| Highscores | Top 3 in the HUD, saved between sessions | `ConfigFile`, `user://`, typed arrays |
| Larger playfield | 600×900 instead of 480×720 | stretch mode, anchors, `Path2D` |
| Rising difficulty | Mobs spawn faster and move faster as the score grows | runtime `Timer` changes, exponential decay, `@export` tuning values |
| Pause | Esc freezes and resumes a running game | `get_tree().paused`, `process_mode`, `_unhandled_input` |
| Lives | 3 hearts, with short invulnerability and blinking after a hit | `Tween`, `HBoxContainer`, signals |

I also used static typing throughout, with untyped declarations treated as errors in the project settings.

## What comes from the tutorial

Player movement, mobs and their spawning, score, the basic HUD, music and the game over sound.

## Controls

| Action | Keys |
|---|---|
| Move | WASD or arrow keys |
| Start | Space, Enter or the Start button |
| Pause / resume | Esc |

## Run it

1. Install [Godot 4.8](https://godotengine.org/download) (standard version, not .NET).
2. Clone this repository and import `project.godot` in the Godot project manager.
3. Run the project with F5 (Cmd+B on macOS).

## How I worked

I come from Java backend development and was new to game development and Godot. I used Claude Code as a tutor and reviewer: it explained concepts, wrote the step-by-step feature guides and reviewed my code. The working rule was that I write the game code myself (see [CLAUDE.md](CLAUDE.md)).

My notes are in German:

- [Learning notes](docs/learning_notes.md): concepts and the pitfalls that cost me time
- [Feature guides](docs/feature_instructions.md): the instructions I worked from
- [TODO](docs/TODO.md): progress and further ideas

## License

The code is available under the [MIT License](LICENSE). The assets have their own licenses, listed in [CREDITS.md](CREDITS.md).
