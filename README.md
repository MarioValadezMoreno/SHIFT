# SHIFT · My Shift as a Teacher

Juego de revisión de exámenes estilo *Papers, Please*, hecho en Godot 4.7 con GDScript. Eres un profesor en su jornada de revisión, de 9:00 a 14:00. Recibes a 16 alumnos, cruzas sus papeles con la normativa y sellas APTO o NO APTO. Una partida dura unos 20 minutos.

## Contenido del repositorio

```
my_shift_as_a_teacher/   el juego (proyecto de Godot)
docs/design/             diseño: componentes y reglas del juego
docs/personajes/         ficha de personajes de la versión anterior (24 alumnos)
shift/                   esqueleto inicial, no forma parte del juego
```

Cómo se juega, la estructura del código y la IA del juego están en [`my_shift_as_a_teacher/README.md`](my_shift_as_a_teacher/README.md). Los créditos, en [`my_shift_as_a_teacher/CREDITS.md`](my_shift_as_a_teacher/CREDITS.md).

## Jugar con el ejecutable (Windows, sin Godot)

1. Descarga `SHIFT-windows.zip` y descomprímelo.
2. Haz doble clic en `SHIFT.exe`.

El `.exe` lleva el juego dentro: no hace falta instalar Godot ni nada más. Requiere Windows de 64 bits con OpenGL 3.3. Como el ejecutable no está firmado, Windows puede mostrar el aviso de SmartScreen; en ese caso pulsa **Más información → Ejecutar de todas formas**.

El ejecutable no está en el repositorio. Se reparte aparte (por ejemplo, adjunto a una *release* de GitHub) y se genera como se explica abajo.

## Jugar desde Godot

1. Instala [Godot 4.7](https://godotengine.org/download) (versión estándar, no la de .NET).
2. Abre Godot, pulsa **Importar** y elige `my_shift_as_a_teacher/project.godot`.
3. La primera vez el editor importa los recursos; tarda unos segundos.
4. Pulsa **F5** (o el botón ▶ de arriba a la derecha) para jugar.

Desde la terminal:

```bash
godot --path my_shift_as_a_teacher
```

En el editor, **F1** muestra el veredicto esperado de cada alumno (solo en builds de depuración).

## Generar el ejecutable

El proyecto incluye el preset de exportación **Windows Desktop** (`export_presets.cfg`), con el juego empaquetado dentro del `.exe` y los `*.json` de `data/` incluidos.

Una sola vez, instala las plantillas de exportación: en el editor, **Editor → Gestionar plantillas de exportación → Descargar e instalar**.

Después, desde el editor: **Proyecto → Exportar… → Windows Desktop → Exportar proyecto**, y desactiva **Exportar con depuración** para la versión final.

O desde la terminal:

```bash
cd my_shift_as_a_teacher
godot --headless --export-release "Windows Desktop" build/windows/SHIFT.exe
```

El resultado queda en `my_shift_as_a_teacher/build/windows/SHIFT.exe`. La carpeta `build/` está en `.gitignore`.

## Tests

```bash
cd my_shift_as_a_teacher
godot --headless --path . res://tests/test_rules.tscn
godot --headless --path . res://tests/test_playthrough.tscn
godot --headless --path . res://tests/test_ai.tscn
```

Los tres terminan con código de salida 0 si todo va bien.
