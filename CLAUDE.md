# Oxare

Puzzle game on Godot 4.8 (GDScript, Jolt). Art is procedural geometry, no models or photos. The web version it grew out of (TypeScript, Three.js, Rapier) is in its own repo, https://github.com/kennyzhang0819/oxare.

- docs/godot.md says how to run, check and export it, how levels are made and where things are; docs/styles.md what the look is.
- On every change run the checks: `godot --headless --path . --fixed-fps 120 --script res://tests/run.gd` (`-- part=1/4` splits it; a fresh clone or a new `class_name` needs `godot --headless --path . --import` first).
- Levels are scenes (`levels/`) of piece scenes (`pieces/`), edited in Godot's editor. Prefer Godot's own way: nodes, signals, resources, scenes and the inspector, before code that does it by hand.
- Pieces are `@tool` scripts that build themselves from exported settings in `_build()`. Everything generated goes through `Made`, or it is saved into the level.
- The game is the metal ball (`ball/`) in the rain, on an endless plane with nothing to fall off, and the focus is on puzzles (docs/godot.md "Building with the ball on the ground"). Levels are `Ground`s in `levels/ground/`, listed by their file names, one new idea each, with the way through for the bot in `tests/ground/`. Walls and rooms are built out of platforms: `bulkhead`, `doorway`, `deck`, `ramp`.
- No words explaining a level, only its name.
- The ball's levels in the sky and the rooms on foot (`hero/`, `Room`, `levels/dusk/`, hidden in the catalog) are still in the game; keep them working. Controls on foot stay at moving and jumping, with cages pushed by walking into them.
- Two looks (docs/styles.md): rain in grey for the ball; dusk for rooms, light blue going pink, where colour says which plate opens which gate. Dark is in your way, lit is yours, in both. Pieces are built from the one stock in `Machined` and painted with `Paint`'s materials only, with nothing drawn on them. What is touched answers in the same moment.
- Feel numbers are in `hero/moves.tres` and `ball/feel.tres` (T while playing turns them live).
- The ball's floor is one welded mesh (`FloorMesh`); separate bodies per platform make the ball hop at every seam. Seams weld only where corners coincide, so keep piece edges on the 0.5 grid.
- Units: 1 on x/z is one placement-grid cell, 1 on y is one platform thickness and one height layer. Size new pieces in those.
- The user judges feel by playing; do not "fix" the feel numbers without being asked.
- The ball's controls are Aerox-style: steer input rotates the camera yaw, throttle pushes along the camera forward. Keep it that way.
- Comments: only where a dev would otherwise break something; one short plain line. Explanations go in docs/, kept up to date.
