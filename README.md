# SHIFT · My Shift as a Teacher

An exam review game in the style of *Papers, Please*, made in Godot 4.7 with GDScript. You are a teacher working an exam review shift from 9:00 to 14:00. Sixteen students come in, you check their papers against the rules, and you stamp PASS or FAIL. A game takes about 20 minutes.

## What's in the repository

```
my_shift_as_a_teacher/   the game (Godot project)
docs/design/             design: game components and rules
docs/personajes/         character sheet from the previous version (24 students)
shift/                   original skeleton, not part of the game
```

How to play, the code structure and the game's AI are described in [`my_shift_as_a_teacher/README.md`](my_shift_as_a_teacher/README.md). Credits are in [`my_shift_as_a_teacher/CREDITS.md`](my_shift_as_a_teacher/CREDITS.md).

## Play with the executable (Windows, no Godot needed)

1. Download `SHIFT-windows.zip` and unzip it.
2. Double-click `SHIFT.exe`.

The `.exe` contains the whole game: you don't need to install Godot or anything else. It needs 64-bit Windows with OpenGL 3.3. The executable is not signed, so Windows may show a SmartScreen warning; if it does, click **More info → Run anyway**.

The executable is not in the repository. It is shared separately (for example, attached to a GitHub release) and built as explained below.

## Play from Godot

1. Install [Godot 4.7](https://godotengine.org/download) (the standard version, not .NET).
2. Open Godot, click **Import** and pick `my_shift_as_a_teacher/project.godot`.
3. The first time, the editor imports the assets; this takes a few seconds.
4. Press **F5** (or the ▶ button at the top right) to play.

From the terminal:

```bash
godot --path my_shift_as_a_teacher
```

Press **F11** to toggle full screen. The game scales to any resolution; on screens that are not 16:9 it adds thin bars to keep the aspect ratio.

In the editor, **F1** shows each student's expected verdict (debug builds only).

## Build the executable

The project includes the **Windows Desktop** export preset (`export_presets.cfg`). It packs the game inside the `.exe` and includes the `*.json` files in `data/`.

Once, install the export templates: in the editor, **Editor → Manage Export Templates → Download and Install**.

Then, from the editor: **Project → Export… → Windows Desktop → Export Project**, and untick **Export With Debug** for the final version.

Or from the terminal:

```bash
cd my_shift_as_a_teacher
godot --headless --export-release "Windows Desktop" build/windows/SHIFT.exe
```

The result goes to `my_shift_as_a_teacher/build/windows/SHIFT.exe`. The `build/` folder is in `.gitignore`.

## Tests

```bash
cd my_shift_as_a_teacher
godot --headless --path . res://tests/test_rules.tscn
godot --headless --path . res://tests/test_playthrough.tscn
godot --headless --path . res://tests/test_ai.tscn
```

All three exit with code 0 when everything passes.
