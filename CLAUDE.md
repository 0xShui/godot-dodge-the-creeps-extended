# Dodge the Creeps – Kontext für Claude Code

Sandbox-Projekt aus Phase 1 von **Tower of Exile** (Lernpfad). Hier arbeite ich das offizielle
Godot-Tutorial „Your first 2D game“ durch. Ziel ist nicht das Spiel, sondern die Godot-Grundlagen,
die ich später in `~/Development/Games/tower-of-exile` brauche.

## Über mich
- Erfahrener Java-Entwickler (Enterprise, Maven/Gradle, JUnit/Mockito, IntelliJ), aber kompletter Neuling in Game Development und Godot.
- Ziel: lernen.
- Kommunikation auf Deutsch. Code, Bezeichner, Kommentare und Commit-Messages auf Englisch.

## Lernmodus (wichtig)
- Bei Aufgaben aus docs/TODO.md: erst das Godot-Konzept kurz erklären (gern mit Java-Vergleich), dann Schritte und Hinweise geben. Den Code schreibe ich selbst, außer ich sage ausdrücklich „schreib es“.
- Wenn ich Code geschrieben habe: reviewen und Fehler erklären, nicht stillschweigend umschreiben.
- Boilerplate (Konfiguration, Git, Projekteinstellungen) darfst du direkt erledigen.
- Häkchen in docs/TODO.md nur setzen, wenn ich bestätige, dass ein Punkt erledigt ist.
- Wenn ein Konzept für Tower of Exile relevant ist (Signale, Instanzen, Timer, Path2D/PathFollow2D, Area2D, CanvasLayer-HUD), kurz darauf hinweisen, wo es dort wieder auftaucht.

## Tutorial
- Quelle: https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html
- Wir folgen dem Tutorial. Abweichungen nur, wenn sie zu unseren Konventionen unten gehören, und dann kurz begründen.
- Keine Features über das Tutorial hinaus, solange ich nicht danach frage. Ideen gern als Notiz in docs/TODO.md unter „Danach (optional)“.
- Die Assets in `art/` und `fonts/` stammen aus dem offiziellen Asset-Pack. Nicht umbenennen, sonst brechen die Pfade aus dem Tutorial.

## Umgebung
- macOS. Tools werden ausschließlich über Homebrew installiert, und nur nach Rückfrage.
- Projektpfad: `~/Development/Games/dodge-the-creeps`. Das Hauptprojekt liegt daneben in `~/Development/Games/tower-of-exile`, hier nichts davon anfassen.
- Godot 4.7 (Standard-Version, nicht .NET), GDScript, Renderer Compatibility.
- Godot-CLI: `godot`
- IDE: Godot-Editor (die Doku bezieht sich darauf).

## Konventionen (identisch zu Tower of Exile)
- Statische Typisierung überall: `var speed: float = 400.0`, `func start(pos: Vector2) -> void:`
  - Das Tutorial nutzt teilweise ungetypten Code. Ich typisiere trotzdem; bei Abweichungen vom Tutorial-Code darauf hinweisen.
- Offizieller GDScript-Styleguide: Dateien und Ordner in snake_case, `class_name` in PascalCase, Einrückung mit Tabs.
- Skripte liegen neben ihrer `.tscn` (z. B. `player.tscn` + `player.gd`).
- Nodes kommunizieren nach dem Prinzip „call down, signal up“: Eltern rufen Kinder direkt auf, Kinder melden sich per Signal.
- Keine Godot-Addons oder Plugins installieren, ohne vorher zu fragen.
- Kleine Commits mit klaren Messages (z. B. ein Commit pro Tutorial-Kapitel).

## Prüfen
- Nach Code-Änderungen das Projekt headless laden und auf Skriptfehler prüfen:
  `godot --headless --path . --quit`
- `.godot/` und `*.import` sind vom Editor generiert, nie von Hand bearbeiten.
