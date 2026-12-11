# Lernnotizen – Dodge the Creeps

Sammlung der Konzepte und Stolperfallen aus dem Tutorial, als Material für die Reflexion (siehe `docs/TODO.md`) und als
Nachschlagewerk für Tower of Exile. Stand: Tutorial-Kapitel 1–7 abgeschlossen (Dezember 2026).

Die eigene Reflexion steht ganz unten und ist bewusst noch leer.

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
| `user://` + ConfigFile (geplant) | Spielstände, Einstellungen |

## Meine Reflexion

<!-- TODO-Punkt „Was davon nehme ich mit?“: hier selbst schreiben, danach Review durch Claude. -->
