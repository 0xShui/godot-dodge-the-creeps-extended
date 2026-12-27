# Lernnotizen – Dodge the Creeps

Sammlung der Konzepte und Stolperfallen aus dem Tutorial und den optionalen Features (siehe `docs/TODO.md`),
als Nachschlagewerk für Tower of Exile. Stand: Tutorial-Kapitel 1–7 und Features 1–5 und 1b abgeschlossen (Dezember 2026).

## Was ich gelernt habe (Kurzfassung)

Eine Zeile pro Erkenntnis. Details stehen weiter unten bzw. in `docs/feature_instructions.md`.

**Tutorial**
- Setup: Stretch-Modus `canvas_items`, strenge Typ-Checks sind Projekteinstellungen.
- Player: Bewegung = Richtung → `normalized()` → `* speed` → `* delta`. y zeigt nach unten.
- Mob: `RigidBody2D` bekommt einen Anstoß, Nodes räumt man selbst mit `queue_free()` weg.
- Main: Szenen per `@export PackedScene` + `instantiate()` erzeugen; `as` liefert bei falschem Typ still `null`.
- HUD: Call down, signal up. Signale = Observer-Pattern, Gruppen = Tags.

**Feature 1 – Highscore**
- Typisierte Arrays (`Array[int]`) wie `List<Integer>`: `append`, `sort`, `reverse`, `slice`.
- Daten gehören zu Main (Model), das HUD zeigt nur an (View).

**Feature 1b – Highscores speichern**
- `res://` ist im Export nur lesbar, `user://` ist der beschreibbare App-Datenordner.
- `ConfigFile` ist wie `Properties` mit Sektionen und Typen; das Default bei `get_value()` ist der Wert, der bei fehlendem Eintrag zurückkommt.
- Keine Exceptions: Fehler kommen als `Error` zurück. `OK` ist 0, also nie `if load(...)`, sondern `== OK`.
- Fehler melden mit `push_error()` + `error_string()`. `assert()` gilt nur im Debug-Build.

**Feature 2 – Spielfeld vergrößern**
- Was über Anker oder `get_viewport_rect()` läuft, passt sich selbst an; feste Zahlen nicht. Lieber relativ positionieren.

**Feature 3 – Schwierigkeit**
- `wait_time` eines laufenden Timers greift ab dem nächsten Durchlauf.
- Tuning-Werte als `@export`, damit Balancing im Inspector geht.

**Aufräumen – Typisierte Node-Referenzen**
- `$Node` ist nur als `Node` typisiert → `@onready var x: Typ = $Node`. Eigene Skripte brauchen dafür `class_name`.
- `@onready` = Zuweisung kurz vor `_ready()`, wenn die Kinder im Baum sind.
- Strings (`set_deferred("disabled", …)`, Action- und Animationsnamen) prüft der Analyzer nicht.
- Warnungen ernst nehmen: Eine `UNSAFE_*`-Warnung hat einen echten Bug gefunden.
- Ein Godot-Upgrade schreibt `project.godot` und `*.import` um → als eigenen Commit festhalten.

**Feature 4 – Pause**
- `get_tree().paused` hält alle pausierbaren Nodes an, ohne dass Main davon wissen muss.
- `process_mode` (Inherit, Pausable, When Paused, Always, Disabled) wirkt auf den ganzen Teilbaum.
- Wer die Pause aufhebt, muss `Always` sein (bei uns das HUD).
- Einmalige Tastendrücke über `_unhandled_input(event)` statt Polling in `_process`.
- Ein Signal braucht man nur, wenn ein *anderer* Node reagieren muss. Globales (SceneTree) ruft man direkt.
- Zustand explizit speichern (`is_playing`), nicht aus Anzeigetexten oder sichtbaren Nodes ableiten.

**Feature 5 – Leben**
- Player meldet und verwaltet seinen eigenen Zustand (unverwundbar, blinkt), Main zählt und entscheidet, HUD zeigt nur an.
- `@export var x: Texture2D` = Ressource per Inspector injizieren statt `res://`-Pfad im Code. `TextureRect.texture` tauschen wie `setIcon()`.
- `HBoxContainer` ordnet Kinder selbst an (Layout-Manager). Offsets sieht man erst mit Anchors Preset „Custom“.
- Tween: `create_tween()` + `tween_property(objekt, "property:sub", ziel, dauer)`. Schritte laufen nacheinander, blockiert nicht, pausiert mit seinem Node.
- Zwei Zuweisungen im selben Frame sieht man nie, gerendert wird nur der Endstand.
- Abbrechbares Warten → `Timer`-Node. `create_timer()` läuft auch in der Pause weiter und lässt sich nicht stoppen.
- Signale sind synchron: erst den eigenen Zustand fertig setzen, dann `emit()`.

## Konzepte nach Kapitel

### Setup (Kapitel 1)
- Stretch-Modus `canvas_items`: Die Viewport-Größe ist die logische Auflösung, das Fenster wird skaliert.
- Strenge Typ-Checks sind Projekteinstellungen, keine Editoreinstellungen. Sie stehen in `project.godot` unter `[debug]`:
  `untyped_declaration=2` (Fehler), `unsafe_*=1` (Warnung). Werte: 0 = ignorieren, 1 = Warnung, 2 = Fehler.
- **Editoreinstellungen** (`~/Library/Application Support/Godot/editor_settings-4.7.tres`) gelten für alle Projekte,
  **Projekteinstellungen** (`project.godot`) nur für eins.

### Player (Kapitel 2–3)
- `Vector2` ist ein **Werttyp** (wird kopiert) mit `float`-Komponenten; `Vector2i` für Ganzzahlen.
- **y zeigt nach unten.** Winkel in Radiant, 0 = rechts, positive Winkel drehen im Uhrzeigersinn.
- Bewegung: Richtung aus Tasten (±1) → `normalized()` (sonst diagonal √2-mal schneller) → `* speed` (px/s) →
  `* delta` (framerate-unabhängig).
- `length()` ist die geometrische Länge des Vektors, nicht die Anzahl von Elementen.
- `flip_v` heißt „vertikal spiegeln“ (oben ↔ unten), das `v` steht nicht für die Achse.
- `hide()` versteckt nur, `_process` und Kollision laufen weiter. Kollision abschalten mit `set_deferred("disabled", true)`
  (nicht mitten im Physik-Callback ändern).
- `$Node` = `get_node("Node")`, statisch nur als `Node` typisiert → `unsafe_*`-Warnungen. Lösung: `@onready var x: Typ = $Node`.
- Syntax: `func name(param: Typ) -> Rückgabe:`. Der Doppelpunkt am Ende öffnet den Block.
- Erst prüft der **Parser** (Syntax), dann der **Analyzer** (Typen). Typfehler erscheinen erst, wenn die Syntax stimmt.

### Mob (Kapitel 4)
- `RigidBody2D` wird von der Physik-Engine bewegt. Man gibt einen Anstoß (`linear_velocity`) und setzt die Position nicht selbst.
- Collision **Layer** = „auf welchen Ebenen bin ich“, **Mask** = „mit welchen Ebenen kollidiere ich“.
- **Kein Garbage Collector für Nodes:** Was den Bildschirm verlässt, muss mit `queue_free()` weg.
- Physik-Bodies nicht skalieren: Die Scale gehört an die Grafik (`AnimatedSprite2D`), die Shape passt man über ihre Größe an.

### Main (Kapitel 5)
- `@export var x: PackedScene` wird im **Inspector** befüllt (wie Dependency Injection). Leer gelassen → `null`.
- `instantiate()` liefert nur `Node` → Cast mit `as`. **`as` liefert bei falschem Typ still `null`**, keine Exception
  (wie Kotlins `as?`). Der Fehler zeigt sich erst beim nächsten Zugriff.
- `class_name Mob` gibt einem Skript einen globalen Typnamen, wie `public class Mob extends RigidBody2D`.
- Spawn-Richtung: `PathFollow2D.rotation + PI / 2` zeigt bei einem **im Uhrzeigersinn** gezeichneten Pfad nach innen.
- Geschwindigkeit: `Vector2(speed, 0.0).rotated(direction)`, also erst in Nullrichtung bauen und dann drehen.

### HUD und Feinschliff (Kapitel 6–7)
- **Call down, signal up:** Button → `pressed` → HUD → `start_game` → Main → `new_game()`. Jeder kennt nur seinen
  direkten Elternteil. Das Signal heißt nach dem Ereignis aus Sicht des Senders, nicht nach der Reaktion des Empfängers.
- Signale sind das Observer-Pattern: `signal x` = Event-Typ, `x.emit()` = feuern, Verbindung = `addListener`.
- `CanvasLayer` liegt über der Spielwelt und bewegt sich nicht mit einer Kamera.
- **Gruppen** sind Tags. `call_group("mobs", "queue_free")` erreicht alle Mitglieder. Globale vs. Szenengruppen sind nur
  Editor-Komfort; entscheidend ist, dass der Node **Mitglied** ist (Häkchen im Gruppen-Tab).
- **Import-Einstellungen ≠ Inspector:** Loop einer `.ogg` gehört in den Import-Tab. Im Inspector geändert wurde die
  Datei als 1,9-MB-Kopie in `main.tscn` eingebettet.
- Timer-Ketten addieren sich: erster Mob = `StartTimer` + `MobTimer`.

## Stolperfallen, die mich Zeit gekostet haben

| Symptom | Ursache | Merksatz |
|---|---|---|
| Spiel „startet nicht“ | ⌘R (aktuelle Szene) statt **⌘B** (Projekt) | Erscheint der Player? Wenn nein, läuft die falsche Szene. |
| Code im falschen Skript | Szenen-Tabs oben ≠ Skriptliste links | Setting *Open Dominant Script on Scene Change* ist an |
| „Nichts passiert“ nach Klick | Laufzeitfehler, der Debugger hält das Spiel an | Immer zuerst den Tab *Debugger* ansehen |
| Absturz beim Spawnen | `Array[String] = Array(...)` | Typisierte Arrays mit `assign()` befüllen |
| `Nil` bei `mob.position` | `class_name Mob` im falschen Skript, `as` → `null` | Nach `as` + `Nil` zuerst den Cast prüfen |
| `instantiate()` auf null | `@export`-Feld nicht im Inspector gesetzt | Export = im Editor befüllen |
| Mobs eingefroren außerhalb | `VisibleOnScreenEnabler2D` statt `Notifier2D` | Enabler schaltet den Elternteil ab |
| Alte Mobs bleiben | Node nicht Mitglied der Gruppe | Gruppe anlegen ≠ Node hinzufügen |
| Riesige `.tscn` | Import-Ressource im Inspector geändert | Import-Tab für Import-Einstellungen |
| Player nach 1. Tod unverwundbar | Beim Umstellen auf `@onready` `disabled` am Sprite statt an der CollisionShape gesetzt | Verbleibende `UNSAFE_*`-Warnung = genau hinsehen |
| Laufzeitfehler bei Esc | Signal mit sich selbst verbunden, Zielmethode existiert nicht | Kein Signal an sich selbst, direkt aufrufen |
| Pausemeldung verschwindet nicht | `if`/`else` auf „Runde läuft“ statt auf `get_tree().paused` | Erst Guard Clause, dann nach dem neuen Zustand verzweigen |
| Pausemeldung verschwindet von selbst | `MessageTimer` läuft im HUD (`Always`) weiter | Beim Pausieren laufende HUD-Timer stoppen |
| Highscore nach Neustart weg | `if highscore_file.load(...)`: `OK` = 0 = false | `Error` immer mit `== OK` vergleichen |
| `= null` für Exports in der `.tscn` | Szene gespeichert, während das Skript einen Parse-Fehler hatte | Erst das Skript reparieren, dann die Szene speichern |
| Mehrere Leben pro Treffer möglich | `body_entered` feuert pro Mob im selben Frame, `set_deferred` greift erst danach | Guard-Flag (`is_invulnerable`) statt nur Kollision abschalten |
| Versteckter Player nach Game Over treffbar | `hit.emit()` vor Timer-Start: `die()` lief, danach wurde der Timer neu gestartet | `emit()` ans Ende, wenn der Handler Zustand ändern kann |
| `tween_property` will nicht | Klasse statt `self`, `modulate.a` statt `"modulate:a"` | Objekt-Instanz + Property-*Name* als String |

## Bezug zu Tower of Exile

| Aus Dodge the Creeps | In Tower of Exile |
|---|---|
| Strenge Typ-Checks in `project.godot` | Identische Einstellungen, schon vorhanden |
| Szene pro Objekt + `instantiate()` + `@export PackedScene` | Gegner, Projektile, Items, Spawner |
| `class_name` + typisierte Casts | `Enemy`, `Player`, `Projectile` als Typen |
| Signale nach oben, Methoden nach unten | HUD, Inventar, Spiellogik entkoppeln |
| Path2D/PathFollow2D | Spawnpunkte, Patrouillenwege |
| Winkel + `Vector2.rotated()` / `from_angle()` | Flugrichtung von Projektilen |
| Collision Layer/Mask | Spieler, Gegner, Projektile, Wände trennen |
| Gruppen + `call_group` | „alle Gegner“, „alle Pickups“ |
| `queue_free()` | besiegte Gegner, eingesammelte Items |
| `CanvasLayer`-HUD | Leben, Gold, Etage |
| `CharacterBody2D` (statt `Area2D`/`RigidBody2D`) | Wahrscheinlich für Spieler/Gegner: eingebautes `velocity` + `move_and_slide()` |
| `Input.get_vector()` | Falls Controller-Support gewünscht |
| `user://` + ConfigFile | Spielstände, Einstellungen |
| `get_tree().paused` + `process_mode` | Pausemenü, Inventar, Level-up-Auswahl, Dialoge |
| `_unhandled_input` | Tastendrücke wie „Inventar öffnen“ |
| Explizite Zustandsvariablen (später `enum`) | Menü / Spiel / Pause / Inventar |
