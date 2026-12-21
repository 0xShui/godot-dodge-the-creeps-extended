# Feature-Anleitungen – Zusatzkapitel

Anleitungen für die optionalen Features aus `docs/TODO.md` („Danach (optional)“), in der geplanten Reihenfolge.
Jedes Kapitel folgt demselben Aufbau: **Konzept → Schritte im Editor → Hinweise zum Code → Testen**.

Die Code-Hinweise zeigen bewusst **keine fertige Lösung**. Es gibt Syntax-Beispiele an anderen Stellen oder Verweise auf
Code, den du schon geschrieben hast. Den eigentlichen Code schreibst du selbst.

## Allgemeiner Ablauf pro Feature

1. Konzept lesen, bei Unklarheiten fragen.
2. Editor-Schritte umsetzen, Szenen speichern (**⌘S**).
3. Code schreiben, dabei unsere Konventionen beachten: statische Typen, `-> void`, zwei Leerzeilen zwischen Funktionen.
4. Testen mit **⌘B** (Projekt starten, **nicht** ⌘R = nur aktuelle Szene). Stoppen mit **⌘.**
5. Claude prüfen lassen, dann Häkchen in `docs/TODO.md` und Commit.

## Häufige Shortcuts (macOS)

| Aktion | Shortcut |
|---|---|
| Projekt starten / aktuelle Szene starten / stoppen | **⌘B** / ⌘R / ⌘. |
| Szene speichern | ⌘S |
| Szene schnell öffnen (Suche) | ⇧⌘O |
| Kind-Node hinzufügen | ⌘A |
| Szene als Kind instanzieren | ⇧⌘A |
| Node duplizieren | ⌘D |
| Autovervollständigung im Skript | ⌃Space |
| Zeilen aus-/einkommentieren | ⌘K |

---

## 1. Highscore: Top 3 oben links

**Ziel:** Oben links im HUD stehen die drei besten Scores der aktuellen Sitzung. Nach jedem Game Over wird die Liste
aktualisiert.
**Entscheidungen:** Ein Score von 0 kommt in die Liste. Gleichstände werden normal aufgenommen, die Liste kann also z. B. `12, 12, 7` sein.

### Konzept

**Wem gehören die Daten?** Nach „call down, signal up“ gehört die Liste zu **Main**, denn Main kennt den Score und weiß,
wann Game Over ist. Das HUD zeigt nur an, rechnet aber nichts.

```
Main (Model + Controller)                HUD (View)
  highscores: Array[int]   ── call down ──▶  update_highscores(...)
  game_over(): einsortieren                   → Text ins Label schreiben
```

**Typisierte Arrays** entsprechen etwa `List<Integer>`. Wichtige Methoden:

| Methode | Wirkung |
|---|---|
| `append(x)` | hinten anhängen |
| `sort()` | aufsteigend sortieren |
| `sort_custom(lambda)` | eigene Sortierung, das Lambda ist der `Comparator` |
| `slice(von, bis)` | Teil-Array, `bis` exklusiv; bei zu wenigen Elementen einfach kürzer |
| `resize(n)` | Länge auf n setzen, **füllt mit 0 auf**, falls zu kurz |

**Lambdas in GDScript** sind wie in Java, aber mit einem Unterschied beim Rückgabewert: Der Comparator gibt ein **`bool`**
zurück („gehört a vor b?“), kein `int`. Ein Beispiel, das Namen nach Länge sortiert:

```gdscript
var names: Array[String] = ["Mob", "Player", "HUD"]
names.sort_custom(func(a: String, b: String) -> bool: return a.length() < b.length())
# → ["Mob", "HUD", "Player"]
```

### Schritte im Editor

1. `hud.tscn` öffnen (**⇧⌘O**, „hud“ tippen, Enter).
2. Den Root `HUD` im Szenenbaum auswählen und mit **⌘A** ein `Label` als Kind hinzufügen.
3. Umbenennen in `HighscoreLabel`: Doppelklick auf den Namen im Szenenbaum.
4. Positionieren: In der Toolbar über dem Viewport auf das **Anker-Symbol** klicken und das Preset **„Oben links“** wählen.
   Unter *Layout → Transform* einen kleinen Abstand zum Rand geben, z. B. Position (10, 10).
5. Schrift: Im Inspector unter *Theme Overrides → Fonts* die `Xolonium-Regular.ttf` aus `fonts/` auf *Font* ziehen.
   Unter *Theme Overrides → Font Sizes* z. B. 24 eintragen, damit es kleiner ist als der Score (64).
6. Zum Testen der Position einen Platzhalter-Text ins Feld *Text* schreiben, z. B. drei Zeilen mit Zahlen. Mehrzeilig
   geht über den Button mit dem Stift-Symbol neben dem Textfeld.
7. Speichern mit **⌘S**.

### Hinweise zum Code

**`hud.gd`:** Eine neue Methode `update_highscores(...)`. Als Vorlage dient deine bestehende Methode:

```gdscript
func update_score(score: int) -> void:
	$ScoreLabel.text = str(score)
```

Der Unterschied: Der Parameter ist eine Liste (welcher Typ?), und der Text besteht aus mehreren Zeilen. Zeilenumbruch ist `"\n"`.
Eine Schleife über ein typisiertes Array sieht in GDScript so aus (Beispiel aus einem anderen Kontext):

```gdscript
for child: Node in get_children():
	print(child.name)
```

Überleg dir, ob du die Platzierung mit ausgeben willst (`1. 12`). Dafür brauchst du den Index, also entweder
`for i: int in range(...)` oder einen eigenen Zähler.

**`main.gd`:**
- Eine neue Variable für die Liste, deklariert wie `score`, aber als typisiertes Array mit `= []`.
- In `game_over()`: Score einfügen → absteigend sortieren → auf 3 kürzen → HUD aufrufen. Schau dir in der Tabelle oben
  an, ob `slice` oder `resize` das Richtige ist. Eine von beiden würde bei nur einem Eintrag zwei falsche Nullen erzeugen.
- Wichtig: Die Liste wird in `new_game()` **nicht** zurückgesetzt, sonst wäre sie nach jeder Runde leer. Das ist der
  Unterschied zu `score`.

### Testen

- Drei bis vier Runden spielen (**⌘B**). Nach der 1. Runde steht ein Eintrag da, nach der 2. zwei, nach der 4. weiterhin drei.
- Absichtlich eine schlechte Runde spielen: Sie darf die Liste nicht verändern, wenn schon drei bessere Einträge da sind.
- Bewusst sofort sterben (Score 0): Die 0 muss erscheinen, solange noch Platz ist.

---

## 1b. Highscores speichern (Teil 2)

**Ziel:** Die Top 3 überleben einen Neustart des Spiels, auch im exportierten Spiel.

### Konzept

**`res://` vs. `user://`:**

| Pfad | Was ist das? | Schreiben? |
|---|---|---|
| `res://` | Projektordner. Im Export in die `.pck` gepackt. | **Nein**, im Export nur lesbar |
| `user://` | Beschreibbarer App-Daten-Ordner des Betriebssystems | **Ja**, im Editor und im Export |

Im Java-Bild: `res://` ist wie Ressourcen im JAR, `user://` wie ein Ordner unter `user.home`.
Wo `user://` auf deinem Mac liegt, zeigt *Projekt → Benutzerdatenordner öffnen*.

**`ConfigFile`** ist ähnlich wie `java.util.Properties`, aber mit Sektionen und typisierten Werten. Die Datei ist lesbarer Text:

```ini
[scores]
top=Array[int]([12, 12, 7])
```

Die wichtigsten Methoden (Beispiel mit einer Lautstärke-Einstellung, nicht mit den Highscores):

```gdscript
# Speichern
var config: ConfigFile = ConfigFile.new()
config.set_value("audio", "volume", 0.8)
config.save("user://settings.cfg")

# Laden (an anderer Stelle, z. B. in einer anderen Funktion)
var loaded: ConfigFile = ConfigFile.new()
var error: Error = loaded.load("user://settings.cfg")
if error == OK:
	var volume: float = loaded.get_value("audio", "volume", 1.0)   # 1.0 = Default, falls der Eintrag fehlt
```

Beim **allerersten Start** gibt es die Datei noch nicht. `load()` liefert dann einen Fehlercode ungleich `OK`
(`ERR_FILE_NOT_FOUND`), und du startest mit einer leeren Liste. Das ist kein echter Fehler, sondern der Normalfall.

**Wo liegt `user://` im fertigen Spiel?** Standardmäßig:

| System | Pfad |
|---|---|
| macOS | `~/Library/Application Support/Godot/app_userdata/<Projektname>/` |
| Windows | `%APPDATA%\Godot\app_userdata\<Projektname>\` |
| Linux | `~/.local/share/godot/app_userdata/<Projektname>/` |

Bei uns also `~/Library/Application Support/Godot/app_userdata/dodge the creeps/`, im Editor wie im Export. Ein
veröffentlichtes Spiel setzt meist in den Projekteinstellungen unter *Application → Config* **Use Custom User Dir** und
**Custom User Dir Name**, dann liegt der Ordner z. B. unter `~/Library/Application Support/Tower of Exile/`. Steam Cloud
synchronisiert einfach ausgewählte Dateien aus diesem Ordner.

**Schutz vor `gold=99999`:** Bei einem reinen Offline-Spiel nicht verhinderbar, nur erschwerbar. Code und Schlüssel liegen
auf dem Rechner des Spielers („never trust the client“).

| Stufe | Technik | Schützt vor |
|---|---|---|
| 0 | Klartext (`ConfigFile.save`) | nichts |
| 1 | Binärformat (`FileAccess.store_var`) | Laien mit Texteditor (nur Verschleierung) |
| 2 | Verschlüsselt (`ConfigFile.save_encrypted_pass`) | Gelegenheits-Cheatern. Das Passwort steckt im Spiel, Godot-Spiele lassen sich dekompilieren. |
| 3 | Prüfsumme/HMAC | Bemerkt Änderungen, gleiches Schlüsselproblem |
| 4 | Server ist die Wahrheit | Wirklich sicher: Gold, Käufe, Bestenlisten auf dem Server |

Faustregel der Branche: Singleplayer → Cheaten meist bewusst zulassen. Sobald andere betroffen sind (Online-Bestenliste,
Multiplayer, Echtgeld) → Stufe 4. Für dieses Projekt reicht Stufe 0.

**Sicherheitsregel:** Spielstände **nicht** als Godot-Ressource (`.tres`/`.res`) aus `user://` laden. Ressourcen können
Skripte enthalten, ein geteilter, manipulierter Spielstand könnte so Code ausführen. ConfigFile oder JSON mit einfachen
Werten ist sicher.

### Hinweise zum Code

- **Laden** gehört in Main in `_ready()`. Danach gleich `update_highscores(...)` aufrufen, damit die Liste schon vor
  dem ersten Spiel angezeigt wird.
- **Speichern** gehört direkt hinter das Aktualisieren in `game_over()`.
- Den Dateinamen und die Sektion nur einmal als Konstante definieren, z. B. `const HIGHSCORE_PATH: String = "user://..."`.
  Das ist wie `private static final` in Java.
- **Stolperfalle mit typisierten Arrays**, wie beim Mob in Kapitel 4: `get_value()` gibt einen `Variant` zurück. Wenn du
  als Default ein `[]` übergibst, ist das ein **untypisiertes** Array, und die direkte Zuweisung an `Array[int]` stürzt
  zur Laufzeit ab. Die sichere Lösung kennst du schon, es ist `assign(...)`.

### Testen

1. Zwei Runden spielen und das Spiel schließen.
2. Neu starten (**⌘B**): Die Liste muss sofort sichtbar sein.
3. Unter *Projekt → Benutzerdatenordner öffnen* die `.cfg`-Datei ansehen.
4. Die Datei löschen und neu starten: Das Spiel darf nicht abstürzen und beginnt mit leerer Liste.

---

## 2. Spielfeld vergrößern

**Ziel:** Ein größeres Spielfeld, damit die steigende Schwierigkeit (Kapitel 3) mehr Raum zum Ausweichen hat.

### Konzept

**Logische Größe vs. Fenstergröße:** Mit dem Stretch-Modus `canvas_items` ist die *Viewport-Größe* die
**logische Auflösung**, mit der dein Spiel rechnet. Das Fenster wird darauf skaliert. Größeres Spielfeld heißt also:
Viewport-Größe ändern.

**Was passt sich automatisch an, was nicht?** Das ist die eigentliche Lektion dieses Kapitels. Prüfe vor dem Ändern
selbst jede Stelle mit Positionen oder Größen:

| Stelle | Automatisch? | Warum? |
|---|---|---|
| `ColorRect` (Hintergrund) | ja | Schau dir das Layout an (Anker-Preset) |
| HUD-Labels und Button | ja | Ebenfalls Anker |
| `player.gd` (`screen_size`) | ja | Wo kommt der Wert her? |
| `MobPath` | nein| Woraus besteht die Kurve? |
| `StartPosition` | nein | |

Alles, was eine feste Zahl ist, musst du von Hand anpassen. Alles, was über Anker oder `get_viewport_rect()` läuft, passt
sich selbst an. Die Erkenntnis für Tower of Exile: **Lieber relativ als absolut positionieren.**

### Schritte im Editor

1. *Projekt → Projekteinstellungen → Display → Window*: unter *Size* die Werte *Viewport Width* und *Viewport Height*
   ändern. Vorschlag: Seitenverhältnis beibehalten, z. B. 600 × 900. Prüfe, ob das Fenster dann noch auf deinen Bildschirm passt.
2. `MobPath` anpassen: `main.tscn` öffnen (**⇧⌘O**) und `MobPath` auswählen. Zwei Wege:
   - Im Inspector unter *Curve → Points* die Positionen der Eckpunkte direkt eintippen (genauer).
   - Oder die Punkte im Viewport neu zeichnen. Wieder **im Uhrzeigersinn**, mit Einrasten am Raster, und mit „Kurve schließen“.
3. `StartPosition` an die neue Größe anpassen, damit der Player wieder unten in der Mitte startet.
4. Speichern mit **⌘S**.

### Hinweise zum Code

Im Code muss sich, wenn alles richtig ist, nichts ändern. Das ist der Test, ob du relativ gearbeitet hast.

**Optionale Herausforderung:** Statt `StartPosition` und `MobPath` per Hand zu pflegen, könnte Main beides in `_ready()`
aus `get_viewport().get_visible_rect().size` berechnen. Danach wäre die Fenstergröße nur noch eine einzige Einstellung.

### Testen

- Bleibt der Player am neuen Rand stehen und läuft nicht darüber hinaus?
- Kommen die Mobs von allen vier neuen Rändern und fliegen hinein?
- Liegen Score, Highscore, Nachricht und Button richtig?

---

## 3. Schwierigkeit steigt mit der Zeit

**Ziel:** Je länger eine Runde läuft, desto häufiger und schneller kommen die Mobs.

### Konzept

**Timer zur Laufzeit ändern:** `wait_time` kann man jederzeit setzen. Bei einem laufenden, sich wiederholenden Timer greift
der neue Wert **ab dem nächsten Durchlauf**, der aktuelle Countdown läuft noch mit dem alten Wert zu Ende.

**Tuning-Werte gehören in den Inspector:** Startwert, Minimum, Schrittweite usw. nicht hart in den Code schreiben, sondern
als `@export`-Variablen anlegen, wie `mob_scene` oder `speed` beim Player. Dann kannst du das Balancing im Inspector
ausprobieren, ohne Code anzufassen. Das entspricht Konfiguration statt Konstanten.

**Untergrenzen:** Ohne Minimum wird das Intervall irgendwann 0 oder negativ. Dafür gibt es `maxf(a, b)` (größerer von zwei
Floats) bzw. `clampf(wert, min, max)`.

### Schritte im Editor

Keine neuen Nodes. Nach dem Anlegen der `@export`-Variablen erscheinen sie im Inspector, wenn `Main` ausgewählt ist.

### Hinweise zum Code

- **Wann wird es schwerer?** Ein guter Haken ist `_on_score_timer_timeout()`, der läuft jede Sekunde. Zum Beispiel alle
  N Punkte das Spawn-Intervall verkleinern. „Alle N“ geht mit dem Modulo-Operator `%`, wie in Java.
- **Schnellere Mobs:** In `_on_mob_timer_timeout()` steht `randf_range(150.0, 250.0)`. Überleg, wie du den Bereich mit
  einem Faktor skalierst, der mit dem Score wächst.
- **Zurücksetzen nicht vergessen:** Wie `score = 0` müssen in `new_game()` auch Intervall und Faktor auf ihre Startwerte.
  Sonst startet Runde 2 so schwer, wie Runde 1 aufgehört hat.

Beispiel für einen exportierten Tuning-Wert, mit Kommentar wie beim Player:

```gdscript
@export var speed: float = 400.0 # How fast the player will move (pixels/sec).
```

### Testen

- Zum Testen die Werte im Inspector extrem stellen (schnelle Steigerung), damit du den Effekt nach wenigen Sekunden siehst.
- Mehrere Runden: Ist jede neue Runde wieder leicht?
- Lange überleben (bzw. extreme Werte): Bleibt das Intervall beim Minimum stehen?

---

## 4. Pause mit Esc

**Ziel:** Esc pausiert das laufende Spiel und zeigt „Paused“. Ein zweites Esc setzt es fort.

### Konzept

**`get_tree().paused = true`** hält alle Nodes an, die **pausierbar** sind: `_process`, `_physics_process`, Timer und Physik.

**`process_mode`** legt pro Node fest, wie er sich bei Pause verhält:

| Modus | Verhalten |
|---|---|
| `Inherit` (Standard) | übernimmt den Modus vom Elternteil |
| `Pausable` | stoppt bei Pause |
| `When Paused` | läuft **nur** während der Pause |
| `Always` | läuft immer |
| `Disabled` | läuft nie |

**Das Henne-Ei-Problem:** Wenn alles pausiert ist, wer hört dann auf das zweite Esc? Der Node, der die Pause aufhebt,
muss `Always` sein. Gleichzeitig darf **Main** nicht `Always` werden, denn dann erben alle Kinder (Mobs, Timer, Player)
`Always`, und nichts würde mehr pausieren. Die übliche Lösung: Ein UI-Node (bei uns das HUD) bekommt `Always` und
kümmert sich um die Pause.

**Eingaben, die nicht jeden Frame abgefragt werden:** Beim Player fragst du in `_process` per `Input.is_action_pressed()`
ab, ob eine Taste **gehalten** wird. Für einen einmaligen Tastendruck ist `_unhandled_input(event: InputEvent)` besser.
Godot ruft es nur auf, wenn ein Ereignis passiert. Darin prüfst du mit `event.is_action_pressed("...")`.
Im Java-Bild ist das ein `KeyListener` statt Polling.

### Schritte im Editor

1. *Projekt → Projekteinstellungen → Eingabe-Zuordnung*: eine neue Action `pause` anlegen und **Esc** zuweisen. Das geht
   genauso wie bei `start_game`.
2. `hud.tscn` öffnen (**⇧⌘O**), den Root `HUD` auswählen und im Inspector unter *Node → Process → Mode* auf **Always** stellen.
3. Speichern mit **⌘S**.

### Hinweise zum Code

- In `hud.gd` eine `_unhandled_input`-Methode. Typen: Parameter `InputEvent`, Rückgabe `void`.
- Umschalten: `get_tree().paused` auf das Gegenteil des aktuellen Werts setzen. `not` ist in GDScript das `!` aus Java.
- Anzeige: Für „Paused“ kannst du das vorhandene `Message`-Label nutzen. Achtung: `show_message()` startet den
  `MessageTimer`, und der läuft jetzt auch während der Pause (HUD = Always), die Meldung würde also verschwinden. Für die
  Pause also Text setzen und `show()`, ohne Timer. So wie in `show_game_over()` nach dem ersten `await`.
- **Nur während eines Spiels pausieren:** Auf dem Startbildschirm soll Esc nichts tun. Das HUD hat dafür schon einen
  Hinweis: Ist der Start-Button gerade sichtbar? (`visible`)

### Testen

- Während des Spiels Esc: Mobs, Player und Score frieren ein. Nochmal Esc: Alles läuft weiter.
- Auf dem Startbildschirm Esc: Nichts passiert.
- Während der Pause Pfeiltasten drücken: Der Player darf sich nicht bewegen.
- Beobachten, was die Musik macht. Sie sollte mitpausieren, weil `Music` ein Kind von Main ist. Wenn du willst, dass sie
  weiterläuft: Welchen `process_mode` bräuchte der `Music`-Node?

---

## 5. Leben: 3 Herzen oben rechts

**Ziel:** Der Spieler hat 3 Leben, angezeigt als Herzen oben rechts. Bei einem Treffer verschwindet ein Herz, und der
Spieler ist kurz unverwundbar und blinkt. Beim letzten Herz ist Game Over.

### Konzept

**Wer entscheidet was?** Bisher heißt Treffer = Game Over, und der Player versteckt sich in `_on_body_entered` selbst.
Jetzt muss die Verantwortung neu verteilt werden:

| Wer | Aufgabe |
|---|---|
| **Player** | meldet `hit` (signal up), wird kurz unverwundbar und blinkt. Das ist sein eigener Zustand. |
| **Main** | zählt die Leben, sagt dem HUD Bescheid, entscheidet bei 0 auf Game Over und sagt dann dem Player, dass er verschwinden soll (call down) |
| **HUD** | zeigt nur die Anzahl Herzen an |

Daraus folgt: `hide()` gehört nicht mehr automatisch in `_on_body_entered`. Der Player braucht eine eigene Methode für
„endgültig getroffen“, die Main aufruft.

**Unverwundbarkeit:** Du kennst das Muster schon. Kollision aus mit `set_deferred("disabled", true)`, nach einer Zeit
wieder an. „Nach einer Zeit“ geht mit einem eigenen `Timer`-Node im Player (one-shot) oder mit
`await get_tree().create_timer(...).timeout`, wie in `show_game_over()`.

**Tweens** sind Animationen per Code: eine Property über eine Zeit von A nach B verändern. Fürs Blinken eignet sich
`modulate:a`, die Transparenz. Ein Beispiel, das die Nachricht dreimal aus- und einblendet:

```gdscript
var tween: Tween = create_tween()
tween.set_loops(3)
tween.tween_property($Message, "modulate:a", 0.0, 0.2)
tween.tween_property($Message, "modulate:a", 1.0, 0.2)
```

Die zwei `tween_property`-Aufrufe laufen **nacheinander**, und `set_loops` wiederholt die ganze Folge.

**Container für die Herzen:** Ein `HBoxContainer` ordnet seine Kinder automatisch nebeneinander an. Du positionierst nur
den Container, die Herzen darin richten sich selbst aus. Das ist wie ein Layout-Manager in Swing.

### Schritte im Editor

1. **Herz-Grafik besorgen**, das ist noch offen. Optionen:
   - Eine eigene kleine PNG (z. B. 32 × 32 px) zeichnen.
   - Ein freies Asset mit CC0-Lizenz (z. B. von kenney.nl) verwenden.
   - Notlösung: ein `Label` mit dem Zeichen ♥. Je nach Schrift wird das evtl. nicht oder als Kästchen dargestellt.

   Neue Grafiken in einen eigenen Unterordner legen, z. B. `art/ui/`. Die vorhandenen Dateien in `art/` nicht umbenennen.
2. `hud.tscn` öffnen (**⇧⌘O**), den Root `HUD` auswählen, mit **⌘A** einen `HBoxContainer` hinzufügen und in `Lives` umbenennen.
3. Anker-Preset **„Oben rechts“** wählen (Anker-Symbol in der Toolbar) und etwas Abstand zum Rand geben.
4. `Lives` auswählen und mit **⌘A** einen `TextureRect` als Kind hinzufügen. Im Inspector die Herz-Grafik auf *Texture*
   ziehen. Bei *Expand Mode* und *Stretch Mode* ausprobieren, bis die Größe passt.
5. Das Herz zweimal duplizieren (**⌘D**), damit es drei sind. Der Container ordnet sie automatisch an.
6. Abstand zwischen den Herzen: `Lives` auswählen, *Theme Overrides → Constants → Separation*.
7. Speichern mit **⌘S**.

### Hinweise zum Code

- **`hud.gd`:** Eine Methode wie `update_lives(lives: int)`. Idee: über die Kinder von `$Lives` laufen und jedes Herz nur
  zeigen, wenn sein Index kleiner als die Anzahl Leben ist. Die Schleife mit Index kennst du aus Kapitel 1 (Highscore).
  `visible` kann man direkt mit einem `bool`-Ausdruck setzen, wie `flip_v = velocity.y > 0` beim Player.
- **`player.gd`:**
  - `_on_body_entered`: `hit` senden und Unverwundbarkeit starten, aber nicht mehr verstecken.
  - Eine neue Methode für das endgültige Ausscheiden, die das bisherige `hide()` übernimmt.
  - In `start()`: Prüfe, ob nach einem Treffer alles wieder sauber zurückgesetzt wird, also Kollision an und volle Sichtbarkeit.
    Was passiert, wenn das Blinken noch läuft, während ein neues Spiel startet?
- **`main.gd`:**
  - Eine `lives`-Variable plus `@export` für die Startanzahl.
  - Die Signal-Verbindung `hit` → `game_over` passt nicht mehr: Bei einem Treffer ist nicht automatisch Game Over.
    Im Node-Dock die Verbindung trennen und mit einer neuen Methode verbinden, die Leben abzieht und entscheidet.
  - In `new_game()`: Leben zurücksetzen und das HUD aktualisieren.

### Testen

- Treffer 1 und 2: Ein Herz verschwindet, der Player blinkt und kann kurz nicht getroffen werden.
- Treffer 3: Game Over wie bisher, inklusive Death Sound und Highscore-Aktualisierung.
- Neues Spiel: wieder 3 Herzen, der Player ist normal sichtbar.
- Während des Blinkens pausieren (Esc): Was passiert mit dem Tween? Tweens gehören zum Node, der sie erzeugt hat, und
  pausieren mit ihm.

---

## Bezug zu Tower of Exile

| Feature | Taucht dort wieder auf als |
|---|---|
| Highscore (Daten in Main, HUD zeigt an) | Leben, Gold, Inventar im HUD |
| Speichern mit `user://` + ConfigFile | Spielstände, Einstellungen |
| Spielfeld relativ statt absolut | UI, die auf verschiedenen Auflösungen funktioniert |
| Schwierigkeit über `@export`-Werte | Gegner-Balancing pro Etage |
| Pause mit `process_mode` | Pausemenü, Inventar öffnen |
| Leben, Unverwundbarkeit, Tween | Schadenssystem, Hit-Feedback |
