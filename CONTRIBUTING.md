# Contributing

Thanks for helping make Redmond weirder.

## Before you start

- Use Godot 4.8 standard edition and GDScript.
- Run the smoke test before submitting a pull request.
- Keep new places, characters, dialogue, and artwork original.
- Do not add source profile photographs, personal information, credentials, or signing material.
- Obtain permission before adding a recognizable new person or redistributing someone's likeness.
- Prefer reusable procedural assets and small, readable scripts.

## Validation

```sh
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/smoke_test.gd
```

Please test both on-foot and driving gameplay for changes that affect input, collisions, missions, or camera behavior. Explain manual testing in your pull request.

## Style

Follow the existing four-space-equivalent GDScript tabs, descriptive node names, and typed variables where useful. Keep mission content family-friendly. No telemetry, paid assets with unclear redistribution rights, or copied game/film assets.
