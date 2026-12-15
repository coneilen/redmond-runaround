# Redmond Runaround

**Coffee. Chaos. Questionable shortcuts.**

Redmond Runaround is an original, cartoon 3D open-town driving game built with **Godot 4.8** for **macOS Apple Silicon**. Explore two connected districts on foot or behind the wheel, meet 19 neighbors as Colin, complete seven missions, drive six different vehicles, and collect coffee cups and raccoon cards.

This is an early playable vertical slice, not a recreation of any existing game's map or assets.

![Colin outside Byte Size Mart in cartoon Redmond](docs/gameplay.png)

The **0.6.0** source build adds 241 background residents. Look for floating name tags to find the main cast among the walkers, joggers, shopping groups and cheering fans. Screenshots here show the source build.

## Play

Download the macOS ARM64 ZIP from [GitHub Releases](https://github.com/coneilen/redmond-runaround/releases), unzip it, and open **RedmondRunaround.app**.

Early builds are ad-hoc signed rather than Apple Developer ID notarized. On macOS, you may need to **right-click the app → Open → Open**. Only use this workaround for a build downloaded from this repository's official Releases page.

### Controls

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move / steer | WASD or arrow keys | Left stick |
| Camera | Mouse | Right stick |
| Accelerate / reverse | W/S or Up/Down | Right/left trigger |
| Jump on foot | Space | A / Cross |
| Handbrake in car | Space | A / Cross |
| Sprint | Shift | Right shoulder |
| Talk / enter car / exit car | E | X / Square |
| Recover upright | R | Y / Triangle |
| Horn | H | B / Circle |
| Pause / release mouse | Escape | Start |
| Mute / unmute | M | — |
| Fullscreen | F11 | — |

Slow down before exiting the car. If you get stuck, use **Recover**. Progress is saved locally; the game has no telemetry or network features.

## Opening and conversations

The game opens with **The Great Donut Getaway**, a 44-second cartoon short. Byte Size Mart loses its rooftop sign, Zeke loses control of his coffee, and Colin somehow ends up chasing his own car. The original theme, **Quirky Cartoon Romp**, sets a horn and woodwind melody over plucked strings, with recorded orchestral performances ranging from the opening fanfare to the trombone slide as the donut lands.

Skip it with Enter, Space, Escape, E, gamepad A/Start, or the on-screen button. The title screen also has **Replay the Town Tour** if you missed it.

![The original animated cloud-logo opening](docs/intro.png)

![The school raccoon flips through a rolling donut](docs/donut-stunt.png)

Every named neighbor offers dialogue choices, local jokes, mission directions, and playable control tutorials. Passersby may turn and wave, but never prompt for input or start a mission. Errands start only after you choose them. Town objects also offer choices and real effects, including espresso speed boosts, car repainting, a school bell, a raccoon, and a skippable pier stone.

![A multi-choice conversation with Eirini](docs/dialogue.png)

## The town

![Byte Size Mart and its rooftop donut during the town tour](docs/mart.png)

- **Byte Size Mart** — an enterable 25-hour convenience store, donut rooftop sign, breakfast supplies, and unreliable self-checkout.
- **The Cache Bar** — an enterable neighborhood tech pub with server racks, a patio, and Redmond's least reliable Wi-Fi.
- **Redmond Ridge School** — home of the Resilient Raccoons, with a front office, playground, and mission gates.
- **Infinite Loop** — a fictional technology campus and breakfast-delivery destination.
- **Cloud Nine Mall** — an enterable Overlake mall and home of the Malware Mallfunction mission.
- **Overlake Overdrive** — a stadium and road circuit for the unlockable ten-gate rival race.
- Caffeine Cascade, Sammamish Cycles, Marymoor Meadows, Lake Sammamish, houses, parks, and driving shortcuts.
- A bridge across Lake Sammamish connects Redmond to the expanded Overlake district.

## Errands

1. **Byte-Sized Breakfast** — collect four breakfast boxes and deliver them to Infinite Loop.
2. **Detention Dash** — drive through seven gates in order before the morning bell.
3. **Cache Crash** — retrieve a backup router from the school and return it to The Cache Bar.
4. **Malware Mallfunction** — bump six rogue advertising kiosks with your car at Cloud Nine Mall.
5. **Fare Game** — after clearing the kiosks, talk to Theo outside Ridge School. Brake in each gold ring until the free-ride meter fills. The bus is yours to keep.
6. **Moon With a View** — after the bus route, visit Andrew again. Redirect three dishes in any order, then leave your vehicle and walk to the stadium console to stop Hansel's lunar ad.
7. **Overlake Overdrive** — unlock this bonus race with seven raccoon cards, then beat a rival through ten gates.

Talk to **Eirini**, **Omotola** or **Zeke** for the first three independent errands. The three-part Hansel story starts with **Andrew** at Cloud Nine Mall. Every mission can be replayed.

![Driving the school bus on Theo's route](docs/route.png)

[See Hansel's lunar billboard](docs/moon.png)

## Progression and discovery

![Driving the striped Red Comet through Redmond](docs/driving.png)

- Twenty coffee cups and seven hidden raccoon cards are scattered across both districts.
- Cards award cups and unlock the stadium rival race plus a hidden Marymoor vehicle.
- Four CARS phone booths buy and select the **Red Comet**, **Campus Cruiser**, **Raccoon Rally**, **Lake Launcher**, **Byte Size Express** delivery van (14 cups) and **Ridge School Bus** (18 cups or free through Theo's route).
- Fifteen traffic vehicles travel four circuits across both districts, including taxis, delivery vans and a school bus that pauses at school.
- Cars have different speed, acceleration, steering, and mass; purchases and paint choices persist.
- Traffic collisions fill a **ruckus meter**. At full meter, parking enforcement gives chase. Evade it or stop and accept a five-cup fine.
- Nine original town interactions include one-time discovery bonuses and repeatable effects.

See [docs/GAMEPLAY.md](docs/GAMEPLAY.md) for the gameplay-review rationale and future directions.

## Cast

![The twenty-person cast in The Great Donut Getaway](docs/class-photo.png)

[All 20 named portraits](docs/cast.png) · [Colin from four angles](docs/colin.png) · [Zeke at The Cache Bar](docs/zeke.png)

The 20 original cartoon caricatures are based on the supplied profile references: Colin Neilens, Eirini Tsantouli, Zeke Arany-Lucas, Adhiraj Sood, Adrien Tétar, Andrew Clements, Hansel Ip, Axel Palomino, Camilo Vasquez, Elsy Pinzon, Eric Shen, Jaimin Patel, Omotola Elujulo, Tola Adeola, Chaitanya, Chau, David, John, Lin and Theo.

Meet **Chaitanya** at Sammamish Cycles, **Chau** at Caffeine Cascade, **David** by the lake and **Lin** at the stadium. **John** is the resident root-beer expert at **Zeke**'s bar. **Theo** handles the bus playlist while **Principal Omotola** tries to keep the school raccoons in line.

Meet **Hansel**, the scheming boss of Cloud Nine Mall, and **Andrew**, his increasingly reluctant executive assistant. Check back with both of them after each chapter. All roles, dialogue and events are fictional.

| Hansel | Andrew |
| --- | --- |
| ![Hansel at Cloud Nine Mall](docs/hansel.png) | ![Andrew with his clipboard](docs/andrew.png) |

The source photographs are not included in the repository, application, or release packages. See [ASSET_LICENSE.md](ASSET_LICENSE.md) for the distinction between asset licensing and real-person likeness rights.

## Run from source

1. Install [Godot 4.8](https://godotengine.org/download/) (standard, not .NET).
2. Clone the repository:

   ```sh
   git clone https://github.com/coneilen/redmond-runaround.git
   cd redmond-runaround
   ```

3. Open `project.godot` in Godot and press **F6/F5**, or run:

   ```sh
   godot --path .
   ```

All models, characters, buildings, and props are generated by readable GDScript. No Blender project or asset download is required for this version.

## Test

```sh
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/smoke_test.gd
```

The smoke test performs 282 checks across the intro, crowds, portrait framing, cast dialogue, tutorials, interactive objects, collectibles, garage, traffic, driving direction, bus stops, every mission, rival creation, unlocks, rewards, save compatibility and enforcement. GitHub Actions runs the same checks on pushes and pull requests.

Capture the rendered source game directly to `build/` on a Mac with a display:

```sh
mkdir -p build
godot --path . --script res://tests/capture_game.gd -- --car --shot=driving
godot --path . --script res://tests/capture_game.gd -- --talk=Hansel --shot=hansel
godot --path . --script res://tests/capture_game.gd -- --cast
godot --path . --script res://tests/capture_game.gd -- --colin
godot --path . --script res://tests/capture_game.gd -- --bus --shot=route
godot --path . --script res://tests/capture_game.gd -- --moon --shot=moon
godot --path . --script res://tests/capture_intro.gd -- --sheet
```

To render the opening without the skip button, use the source project and FFmpeg:

```sh
mkdir -p build/donut-film
godot --path . --fixed-fps 30 --write-movie build/donut-film/frame.png --script res://tests/capture_intro.gd -- --film
ffmpeg -framerate 30 -i build/donut-film/frame%08d.png -i assets/audio/intro_theme.wav -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 256k -movflags +faststart build/The-Great-Donut-Getaway.mp4
```

## Export for macOS ARM64

Install the matching **Godot 4.8 export templates**, then run:

```sh
bash tools/export_macos.sh
```

The script exports `dist/RedmondRunaround.app`, ad-hoc signs it if `codesign` is available, and creates a release ZIP. Production distribution should replace ad-hoc signing with an Apple Developer ID signature and notarization.

## Regenerate original audio

Godot plays the bundled WAV files directly. The gameplay audio generator uses the Python standard library. To rebuild the opening, install the offline renderer dependencies and download the selected CC0 orchestral recordings into the ignored `build/vsco/` cache:

```sh
python3 tools/generate_audio.py
python3 -m venv build/audio-env
build/audio-env/bin/pip install numpy scipy soundfile
build/audio-env/bin/python tools/orchestra.py
build/audio-env/bin/python tools/generate_intro_audio.py
```

The [full orchestral arrangement](tools/romp_score.py) develops the hook from the [four-part ABC sketch](tools/quirky_cartoon_romp.abc). The renderer uses the arrangement directly to select articulations, alternate takes, seat each section and mix the hall reflections into `assets/audio/intro_theme.wav` at 44.1 kHz stereo. The 32 bars at 174 BPM include a 3/4 bar and a 5/4 bar. Keep the beat cues in `scripts/intro_director.gd` in sync when editing the score.

## Project layout

- `scripts/main.gd` — game state, input, interaction, saving, and audio
- `scripts/redmond_world.gd` — modular town and landmark construction
- `scripts/cartoon_character.gd` — shared procedural character rig
- `scripts/cast_data.gd` — cartoon appearance and silhouette profiles
- `scripts/face_design.gd`, `scripts/cast_details.gd` — sculpted head meshes, eyewear and personal details
- `scripts/arcade_car.gd` — four-wheel arcade vehicle physics
- `scripts/mission_manager.gd` — timed missions and objectives
- `scripts/hud.gd`, `scripts/minimap.gd` — interface and live map
- `tests/` — automated gameplay smoke test
- `tools/` — deterministic audio and export tooling

## Roadmap

- Selectable playable cast members and character-specific chapters
- Additional mission chains, moving-target objectives, and unlockable cosmetics
- Improved pedestrian and traffic navigation
- More character animation and voiced dialogue
- A third district and additional interiors
- Remappable inputs and additional accessibility options
- Developer ID signed and notarized releases

## License

Code is available under the [MIT License](LICENSE). Original art and audio are covered by [ASSET_LICENSE.md](ASSET_LICENSE.md). This project is not affiliated with or endorsed by Microsoft, The Simpsons, or any real Redmond business.
