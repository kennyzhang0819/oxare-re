# How the game is built

The game is on Godot 4.8, built the way Godot wants it: levels, pieces and screens are scenes, the look is a resource, and levels are made in Godot's own editor. The [web version](https://github.com/kennyzhang0819/oxare) is where it came from and has a repo of its own.

It is a puzzle game about a polished metal ball in the rain. Its levels stand **on the ground**, an endless plane with nothing to fall off, and are built up from it out of platforms: walls, rooms, raised decks. They are in `levels/ground/`. The ball's first levels, which hang in the sky, come after them. The rooms at dusk, played on foot, are still in it but left off the level select.

## Run it

Install [Godot 4.8](https://godotengine.org/download) (the standard build), open `project.godot` and press Play. Or from the repo root:

```
godot --path . --import   # once after cloning
godot --path .
```

The very first import complains that the theme's fonts and icons can't be loaded, as it reaches the theme before them. It only does so once.

| | The ball | On foot |
| --- | --- | --- |
| WASD, arrows, left stick | roll, and turn the view | run, and push what is walked into |
| Mouse, drag, right stick | turn the view | turn the view; the wheel goes nearer |
| Space, A | | jump, higher when held |
| R | on the ground, back to the start, cells too; in the sky, back to the last star. Stars stay collected | back to the start, lanterns too; stars stay collected |

Esc pauses, F11 is fullscreen. On a touch screen there is a joystick, and a button to jump on foot.

Run from the project (not from an exported build), **T** opens the dials of whoever is played. Save there writes them to `hero/moves.tres` or `ball/feel.tres`.

## Building with the ball on the ground

Make one from `level/new_level.tscn` (Project > Tools > New Level), a scene with `level/ground.gd` on its root, a `Ground`. It lies on a plane at height 0, in the rain. **Save it in `levels/ground/` as `02_its_name.tscn` and it is in the game**: the catalog lists that folder by itself, in the order of the numbers, and calls the level "Its name". It needs besides:

- `tests/ground/02_its_name.gd`, the way through for the bot, as `STOPS` (what they can say is at the top of `tests/routes.gd`).
- its pictures: `godot --path . res://tools/take_level_pictures.tscn -- ground/02`, seen by its camera named `Picture`.

| | |
| --- | --- |
| `platforms/bulkhead` | a wall of any size, like platforms laid one on another. Its length is its x: turn it by 90° to run along z |
| `platforms/doorway` | put under a bulkhead, cuts a way through it between two posts that stand higher. Move it along x |
| `platforms/deck` | a platform that stands on the ground, solid all the way down. How high it is is its own y |
| `platforms/ramp` | from the ground or a deck up to the next: its near end lies level with the ground |
| `machines/shutter` | put under a doorway, fills it: *Size* is the doorway's *Opening* by the wall's height |
| `platforms/slab` | a bridge from one deck to another, or what a `rig` moves. Nothing is under it |
| the rest | as below. Plates, pads, winches and stars go right on the ground, at height 0 |

**A room**, step by step: draw it on the 0.5 grid by the middle lines of its walls, which are 1 thick. Let two walls run the whole way and the other two end against them, half a unit short of the middle line at each end: a room of 12 by 8 inside is two of 14 at z ±4.5 and two of 8 at x ±6.5. Walls that only touch meet cleanly; never let them overlap. Put doorways in, shutters in those. A deck can stand in for a wall, and a wall that ends against a deck is closed by it. A deck and the ramp up to it share an edge, so their floors weld: a ramp 8 long up to a deck that ends at z -12 has its middle at z -8.

| Measure | |
| --- | --- |
| Walls | 2 high; 3 round a deck 2 high, or in the way of a speed pad on the ground |
| Doorways | 3 open, 4 for the main one. The ball is 1 across, a cell 1.1; 2 is the least for a cell |
| Rooms | at least 6 by 6, and 8 or more where a cell is to be pushed about. 3 is the narrowest way for the ball |
| Decks | 1 or 2 high, 4 wide or more where the ball comes to turn |
| Ramps | 6 long up to 1, 8 long up to 2, 4 wide. Under a ramp higher than 2 the ball could get stuck |
| Under a bridge | 3 high at least, and short: the view can't see in under it |

What the ball does by itself (*Speed* 17 is a pad's own):

| | |
| --- | --- |
| goes over a wall | up to 0.75 high. 1 stops it, straight on or along it, on the ground and on a deck |
| climbs, shot at a wall by a speed pad | 1.8: it can get over 2, and 3 holds it |
| at the top of a ramp, onto a deck | hops 0.4 where it is 6 long up to 1, 0.6 where 8 up to 2, and is back down 4 further on. A wall 1 over the deck holds it from 3 on. 6 long up to 2 throws it over |
| off a ramp's free end, 8 long up to 2 | clears a gap of 4 to a deck as high, lands 8 on on the ground. With a pad right before the ramp 11 and 14, and it is 4 up on the way, over any wall |
| off a deck's edge at full speed | lands 4 on from 1 high, 7 from 2, 8.5 from 3. It can't come back up but by a ramp |
| pushes a cell | anywhere level, and off an edge: it lands 2.5 on from 1 high, 3 from 2. Not up a step, nor back out of a corner |

A wall next to a deck counts from the deck. Where a ramp points at a wall, or a pad stands near one, drive at it to see.

**Nothing falls** out of these levels, so there are no falls to count. R puts the ball back at the start and every loose thing where it began, even if that is up on a deck; stars, and plates that light *For good*, keep what they have. So a cell can be stuck but a level can't, as long as all of it can be reached from the start again: a way in that shuts behind the ball needs a way out, or it is R each time.

**The view** is low behind the ball, 2.5 off the ground, and sees over walls 2 high but not down behind them: what stands in a room shows from its door, or from up on a deck. When something solid comes between the two, the view goes up and looks down over it (`ChaseCamera`, `Layers.SIGHT`: bulkheads, doorposts, shutters, decks and ramps). Nothing here has a roof.

Each level brings one new thing. These build up in turn:

| Level | Brings | With |
| --- | --- | --- |
| 1 Inside | height is a way in: a room without a door is entered off the deck beside it, and its star opens the way out | bulkhead, doorway, deck, ramp, star, wire, shutter |
| 2 | something has to stay behind: a gate that is open only while its plate is pressed, with one cell for two plates, so it is what is behind the first gate that lets the cell go on to the second | cell, plate (*While pressed*), wire, shutter |
| 3 | which edge: a cell starts up on a deck and can only go down, once. Each side of the deck drops it in another walled room, and only one order of rooms or one edge works out; seen from above, all of it can be read first | deck, ramp, cell pushed off, plates in rooms without doors |
| 4 | speed goes over walls: the ramp that ends short by itself carries the ball over with a pad before it, and a pad sends a cell where the ball can't follow, through a slot or across the yard onto a plate | booster, ramp with a free end, plate (*For a while*), narrow doorway |
| 5 | the building itself moves: a winch turns a bridge between decks, each way it points reaching another part, and what 1 to 4 brought is needed in those parts, with a cell carried over on the bridge | winch, rig, slab, and all of the above |

## Making rooms

These are the levels on foot, in `levels/dusk/`. The set is hidden in the catalog; they still open and play from the editor.

Make one like any level (below), but with `level/room.gd` on its root, a `Room`. It stands on a plane at height 0; there are no platforms to build.

- It needs a `marks/start` with *Flush* on, turned the way the hero first looks, and one `room/halo`, the way out. With stars in the room the halo stays dark until they are all collected.
- Things that belong together get the same *Hue*: a plate, its wire and its gate. That is what the colours are for; stars are gold.

| | |
| --- | --- |
| `room/wall` | pale stone, any size: walls, ledges, steps |
| `room/lantern` | a cage to push by walking into it, and to stand on; it weighs a plate down. 1 high |
| `room/halo` | the way out |
| `interactables/plate`, `wire`, `star`, `machines/shutter` and the rest | as below |

What the hero can do, and so what a wall has to be:

| Height | |
| --- | --- |
| up to 1.55 | jumped onto from the ground |
| up to 2.5 | jumped onto off a lantern |
| 2.8 | not at all: walls and gates are this high |

It leaps 5 across at the very best. So whatever it can stand on that is higher than 1.2 is 6 away from a wall it must not get over, or it goes in along the top.

**Pushing** is all the hero does with its hands: a lantern slides the way it is walked into, square to its side, and is drawn to the middle of a plate it is left on. It cannot be pulled, so leave room (1 unit) to get in behind it: one against a wall only goes along it. Off a ledge it tumbles clear by itself. R puts everything back, for one stuck in a corner.

| Room | Brings |
| --- | --- |
| 1 Arrival | running, jumping, stars |
| 2 Weight | a lantern on a plate, and as a step |
| 3 Over the edge | lanterns pushed off a ledge, and a gate that needs two plates |
| 4 Set free | a lantern lets another out, and then both are needed |
| 5 Through | all of it: a step up, one pushed off, and one through a gate onto a plate inside |

`tests/walks.gd` has the way through each of them, step by step. A new room needs one.

## Making levels

Open a scene in `levels/`, or make one with Project > Tools > New Level, which starts one on the ground. The level is shown in its rain and light as you work, and F6 (Cmd+R on a Mac) plays it.

- **Pieces** are the scenes in `pieces/`. Drag one in and set it up in the inspector; every setting has a tooltip or says what it is.
- **Sizes**: drag the dots on a selected piece's sides. They move in half units, which keeps platforms on the grid their floors are welded on; for the same when moving pieces, turn on snapping (Y) and set it to 0.5 or 1. Hold Alt to size both sides at once.
- **Moving platforms**: put a `mover` in and whatever should ride it under it, then draw its curve; or a `rig` for one that moves when it has light. Beans, tubes, rails and fences are drawn as curves too.
- **Holes**: put a `hole` under the slab it goes through.
- **Its card**: the level select's picture is what the camera named `Picture` sees. A level with stars has two: as it is found, and from when it has been finished with all of them collected. Project > Tools > Take Level Pictures takes them all again; do it after changing the look.
- `levels/catalog.tres` holds the names, the order and which levels or whole sets are hidden. A set with a *Folder* lists what is in that by itself. The sets taken over from the original game, Classic and Neo, and the rooms at dusk are hidden: they still open and play from the editor.

Units are the web version's ([levels.md](https://github.com/kennyzhang0819/oxare/blob/main/docs/levels.md) "Units"): 1 along the ground is one grid cell, 1 up is one platform's thickness.

To bring over a level made in the web version's editor, from the repo root: `godot --headless --path . --script res://tools/import_web_levels.gd -- 05 n01`, with the names of its files in `src/levels/` of the web version, cloned next to this repo as `oxare`. It replaces the scene of that name, changes made in Godot included.

## How a level runs on light

The levels on the ground, the rooms and the ball's first set, `levels/first_light/`, are built on this. The web version has none of it.

- A level with **stars** in it keeps its goal shut until the ball has touched every one. The level finds them by itself; nothing needs connecting. They are counted at the top of the view. In the sky the ball, when it falls, comes back to where the last star it touched was, unless that rides on a `mover` or `rig`: give the deck before it one of its own.
- A **wire** carries light from a star, plate or winch to machines. Drag it in, draw its curve from one to the other, and set *From* and *To* in the inspector. The light runs along it at 90 units a second, just slow enough to see where it goes, and is gone at once.
- A **machine** needs light from every wire that ends at it.
- Nothing is explained in words: a level shows its name as it opens and no more, so what is new in it has to be plain to see.

| Makes light | |
| --- | --- |
| `interactables/star` | a star of light hanging over the deck. Collected the moment it is touched. Start its wire right under it |
| `interactables/plate` | lights at once when the ball or a cell is on it: for good, only while pressed, or for some seconds, which its frame counts down |
| `interactables/winch` | a wheel to push round, whichever way. Gives as much light as it is wound; stays there and locks once full, or holds a while and runs back |

| Runs on it | |
| --- | --- |
| `machines/shutter` | a gate whose blades sink into the deck |
| `machines/span` | a bridge that assembles itself, near end first |
| `machines/rig` | moves whatever is put under it as a child, by *Shift* and *Turn*. On a winch it goes just as far as that is wound |
| `machines/crane` | a magnet that picks the ball up from its ring and sets it down somewhere else |

| To play with | |
| --- | --- |
| `interactables/cell` | a heavy cage to push onto a plate, or off a ledge onto one. Off the level it comes back to where it began, or to the first lower deck it came to rest on |
| `launchers/booster` | a speed pad: shoots whatever touches it, the ball or a cell, along itself there and then, straight down its middle, whichever way it came. The view swings round with the ball |

Gaps: off a ramp 3 long and 1.6 high the ball flies 10 units by itself, and 16 with a speed pad (*Speed* 17) right before the ramp, so a gap of 12 needs the pad and leaves room for error. Shot off an edge without a ramp it lands about 9 on, 2 further down, and so does a cell, which then slides on until something stops it: put a barrier behind the plate it is meant for. Give the way back a lane of its own, as the back of a ramp is a wall. At a corner put a pad in it, pointing the new way.

What is behind the ball can hide it: unless set otherwise in the options the view is from 4 behind and 2 above. Leave 2.5 units of deck behind a press 1 high before the next thing the ball has to wait for.

| Level | Brings |
| --- | --- |
| 1-1 Spark | stars, and a bridge that needs all three |
| 1-2 Contact | plates: one that stays, one that runs out, two at once; a gate |
| 1-3 Dead weight | cells: straight on, round a corner, over a ledge |
| 1-4 Overdrive | speed pads: over a gap, round two corners, and one to shoot a cell across |
| 1-5 Winch | winches: a bridge to swing in, a deck to pull down and ride up, two that dock in turn |
| 1-6 The works | all of it round one hub, in any order, and a crane |

## Other pieces the web version doesn't have

Most are in `levels/workshop/01_steelyard.tscn`, one after another.

| Piece | |
| --- | --- |
| `obstacles/piston` | a press that comes up out of the platform and sinks back flush. Several with different head starts make a wave, and a tall one is a lift |
| `obstacles/pendulum` | a sprung wheel swinging across the lane, which knocks the ball away |
| `obstacles/turnstile` | barriers round a post that the ball shoves its way through |
| `obstacles/posts` | a field of slim posts to weave through |
| `platforms/turntable` | a round platform that turns; what is put under it as a child turns with it |
| `platforms/roller` | a drum turning under the ball, to steer against |
| `platforms/balance_plate` | a round grille that leans whichever way the ball goes |
| `platforms/drop_plate` | tiles that fall apart a moment after the ball is on them, and come back |
| `rails/chute` | a half-pipe along a curve, half a tube's cage |
| `platforms/slab`, Surface | Grating or Slats, instead of plates or glass |

## Where things are

| | |
| --- | --- |
| `pieces/` | the pieces, by kind: `obstacles/` are in the way, `interactables/` are for using, `machines/` run on light, `launchers/`, `loose/` and `rails/` come from the original; `made.gd` is how each builds itself from its settings |
| `level/` | `Level`, the root of a level in the sky, `Ground` of one on the plane, `Room` of one on foot, which is a `Ground` too, and the catalog's resources |
| `levels/` | the levels, their pictures and the catalog |
| `ball/` | the ball and `feel.tres`, its dials |
| `hero/` | the one on foot: `hero.gd` is what it does, `figure.gd` what it looks like and how it moves, `moves.tres` its dials |
| `play/`, `menu/` | playing a level, `play.tscn` with the ball and `walk.tscn` on foot; the title and level select |
| `ui/` | the theme, the smoked glass, the options |
| `globals/` | `Game` goes from screen to screen, `Settings` remembers choices and best times (`user://oxare.cfg`) |
| `styles/`, `world/` | the look ([styles.md](styles.md)), and the sky, sea, sun and rain it dresses |
| `art/` | materials and shaders |
| `geometry/` | outlines, sweeps and meshes in code, nothing in it knows about the game |
| `addons/level_tools/` | the size handles and the Tools menu entries |
| `tools/`, `tests/` | the importer and the picture taker; the checks. Neither goes into a build |

**A new piece** is a scene with a `@tool` script. It draws and collides from its settings in `_build()`, calls `Made.again(self)` from each setter, and hands everything it makes to `Made`, so none of it is saved into levels. `Model.shared()` keeps one mesh for all pieces set up alike. Paint it with `Paint`'s materials only, and build it so its shape says what it does ([styles.md](styles.md)).

## Physics

Jolt at 120 steps a second, drawn in between by Godot's physics interpolation. Given the same 5 seconds of input the ball ends within 0.01 to 0.12 units of where the web version puts it, on every level but the two where it goes over an edge in that time, as edges are finer here.

- **Friction and bounce**: the web version's engine averages a pair's values; Godot takes the lower friction and adds the bounces. The ball has friction 1, so every other body is given `(1 + friction) / 2`, and half its bounce.
- **The floor is one body.** A level welds its still, level platforms into one mesh as it opens (`FloorMesh`), because separate ones make the ball hop at every seam. Edges only weld where their corners meet, hence the half-unit grid. [platforms.md](https://github.com/kennyzhang0819/oxare/blob/main/docs/platforms.md) has how floors and seams work. An open edge is finer here than in the web version: rounded over 0.16, dropping 0.12 (`Platform.LIP`, `LIP_DROP`), while a seam stays 0.45 wide, or the ball would hop on it.
- **The plane** is a body of its own under the welded floor. A ramp's foot lies level with it and its lip is under it, so the ball feels nothing there. It is drawn 0.01 lower, for what lies level with it to show.
- **The ball steps last** (`process_physics_priority`), so what pieces did to it this step counts at once.
- **What rides a mover** is its child, and the mover carries it with a tween in the physics step.
- **Layers** are named in the project settings and in `Layers`.

## Graphics

Forward+, with four levels of quality in the options (`world/quality.gd`): resolution scale, antialiasing, shadows, ambient occlusion, reflections, cloud and mist detail and how much weather there is. A graphics card of its own starts on High, anything else on Medium, a phone on Low. Options > Performance stats shows what a frame costs.

## Checks

```
godot --headless --path . --fixed-fps 120 --script res://tests/run.gd
```

They play every level's start, roll a bot through the levels on the ground (`tests/ground/`, a file for each) and the ball's first set (`tests/routes.gd`), solve every room with one on foot (`tests/walks.gd`), run each piece's physics, measure that the ball stands out, and go through the screens from title to finish. A script error anywhere fails them too. After `--`, `part=1/4` runs a quarter, so four can run at once, and `only=tube` the cases whose name contains "tube". A fresh clone or a new `class_name` needs the import above first.

## Export

Project > Export, with presets for macOS, Windows and Linux (install the export templates when it asks). Builds land in `build/`, which git ignores. The macOS preset signs ad hoc only: to give the build to other people it needs your own signing identity.
