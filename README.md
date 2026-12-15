# Redmond Runaround

**Coffee. Chaos. Questionable shortcuts.**

Redmond Runaround is an original, cartoon 3D open-town driving game built with **Godot 4.8** for **macOS Apple Silicon**. Explore Redmond, Overlake and the outer districts on foot or behind the wheel, meet 19 neighbors as Colin, complete ten missions, drive six different vehicles, and collect coffee cups and raccoon cards.

This is an early playable vertical slice, not a recreation of any existing game's map or assets.

![Colin outside Byte Size Mart in cartoon Redmond](docs/gameplay.png)

The **0.8.2** source build includes the three-part episode **The Department of Going Up**, a 42-entry pocket guide, animated civic mishaps, pets and wildlife, and a rideable elevated train. Look for floating name tags to find the main cast among 454 walkers, joggers, shopping groups and fans. Screenshots here show the source build.

## Play

Download the [official macOS Apple Silicon ZIP](https://github.com/coneilen/redmond-runaround/releases/latest), unzip it, move **RedmondRunaround.app** to Applications, and double-click to play. Requires macOS 13 or newer on an Apple Silicon Mac.

Official macOS builds from **v0.8.1** onward are Developer ID signed and notarized by Apple, with the ticket stapled to the app. To verify the ZIP, download `SHA256SUMS.txt` from the same release and run `shasum -a 256 -c SHA256SUMS.txt` in the download directory.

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
| Open / close pocket guide | Tab | Back / Select |
| Guide page / place | Left, right / up, down | D-pad |
| Pin place / clear pin | Enter / X | A / X (Cross / Square) |
| Board One-Line at a platform | E | X / Square |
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

### Take the scenic route

Press **Tab** and choose a destination to put a cyan pin on the minimap. The heading and straight-line distance appear under the cup counter. To reach the civic district from the mart, head east to the center intersection, turn north past Infinite Loop and go under the elevated track. The civic experiments are on guide page 3. Go south past the school for South Market.

![Town pocket guide](docs/guide.png)

**The Missing Floor** carries riders 30 meters into the air. Stand on a moving step, let it carry you over the end, then bounce on the emergency pastry. Next door, **The Big Read** focuses sunlight on **The Popsicle Palace**.

![The moving escalator, giant magnifier and stick tower](docs/place-steps.png)

[The giant lens](docs/place-lens.png) · [Retread Inferno](docs/place-tires.png) · [Trash Summit](docs/place-recycle.png) · [Marymoor Midway](docs/place-fair.png)

Walk up the **One-Line** ramp behind Infinite Loop. Press **E** on the platform to ride to the next stop. The train cycles through Cedar Loop, campus and the midway. Your car stays where you parked it.

![Riding the elevated train](docs/train.png)

### Animal spotting

Find Waffles and five cats around Cedar Loop, monkeys and an elephant at Willow Refuge, and a piglet, horses and a collie at Orchard Stables. Look for the school hamster, the skateboard pup by Coin Cascade, a lobster behind Pier Pressure and the jumping salmon at the lake. Page 7 of the guide marks six viewing spots. Animals have their own routines and may turn to look at Colin.

![Pets and wildlife from the game](docs/animals.png)

## Errands

1. **Byte-Sized Breakfast** — collect four breakfast boxes and deliver them to Infinite Loop.
2. **Detention Dash** — drive through seven gates in order before the morning bell.
3. **Cache Crash** — retrieve a backup router from the school and return it to The Cache Bar.
4. **Malware Mallfunction** — bump six rogue advertising kiosks with your car at Cloud Nine Mall.
5. **Fare Game** — after clearing the kiosks, talk to Theo outside Ridge School. Brake in each gold ring until the free-ride meter fills. The bus is yours to keep.
6. **Moon With a View** — after the bus route, visit Andrew again. Redirect three dishes in any order, then leave your vehicle and walk to the stadium console to stop Hansel's lunar ad.
7. **Overlake Overdrive** — unlock this bonus race with seven raccoon cards, then beat a rival through ten gates.
8. **Exhibit A** *(The Department of Going Up, Part 1)* — talk to **Chau** at Caffeine Cascade, photograph a falling escalator rider, the giant lens toasting the stick tower and Hansel's fee sign, then choose who gets the evidence.
9. **Paper Trail** *(Part 2)* — talk to **David** by the lake pier, catch Marigold the elephant's envelope handoff, then either tail Hansel's purple courier van with **Lin** or file the refund via a Marymoor paw print + the **One-Line** train or a loaner-bus fan club pickup.
10. **Live From Floor 404** *(Part 3)* — talk to **Zeke** at The Cache Bar, drive Theo's loaner bus to the venue, and either run Zeke's three-channel mixing desk on **Raincheck TV** or stage a public bounce demonstration at **The Missing Floor**.

Talk to **Eirini**, **Omotola** or **Zeke** for the first three independent errands. The Cloud Nine Mall storyline starts with **Andrew**, and **The Department of Going Up** starts with **Chau**. Every mission can be replayed.

| Opening cutscene | Framing Exhibit A | Raincheck TV mixing desk |
| --- | --- | --- |
| ![Hansel launches the Department of Going Up](docs/episode-opening.png) | ![Chau's viewfinder framing a falling rider and sign](docs/episode-photo.png) | ![Running Zeke's three-channel studio mixer](docs/episode-mix.png) |

Follow the [double chevrons](docs/episode-marker.png) to a photo spot. Watch for the teal reticle, then press **E**, **Space**, **A** or click to [take a photo](docs/episode-print.png). Look for the same department seal on [Marigold's envelope](docs/episode-envelope.png) and the [purple courier van](docs/episode-courier.png). In the studio, press **1**, **2**, **3** or click the highlighted channel. The raised fader and moving meter identify the speaker.

<details>
<summary>After the hearing (spoilers)</summary>

[Check the fee notice](docs/episode-aftermath.png) · [Read the mart bulletin](docs/episode-board.png) · [Meet the new director](docs/episode-director.png)

</details>

![Driving the school bus on Theo's route](docs/route.png)

[See Hansel's lunar billboard](docs/moon.png)

## Progression and discovery

![Driving the striped Red Comet through Redmond](docs/driving.png)

- Twenty coffee cups and seven hidden raccoon cards are scattered across both districts.
- Cards award cups and unlock the stadium rival race plus a hidden Marymoor vehicle.
- Four CARS phone booths buy and select the **Red Comet**, **Campus Cruiser**, **Raccoon Rally**, **Lake Launcher**, **Byte Size Express** delivery van (14 cups) and **Ridge School Bus** (18 cups or free through Theo's route).
- Twenty-four traffic vehicles travel seven circuits. Drivers yield at crossings, leave room for merging vehicles and look for a clear path around blockages. The school bus still pauses at school.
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
godot --headless --path . --script res://tests/episode_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/traffic_test.gd
```

The smoke test performs 414 checks across the intro, crowds, landmarks, transit, guide, animals, portrait framing, cast dialogue, tutorials, interactive objects, collectibles, garage, traffic, bus stops, every original mission, rival creation, unlocks, rewards, save compatibility and enforcement. The episode suite adds 65 checks covering **The Department of Going Up**'s camera framing, elephant handoff timing, courier pursuit, One-Line and fan-bus routes, studio mixing desk, public demonstration, persistent aftermath, failure/timeout cleanup and save loading.

The traffic simulation blocks the west junction with a parked car and puts a pedestrian in the mart lane. It checks that the entire fleet keeps moving on paved roads, avoids both obstacles and still serves the school stop. GitHub Actions runs all three suites on pushes and pull requests.

Capture the rendered source game directly to `build/` on a Mac with a display:

```sh
mkdir -p build
godot --path . --script res://tests/capture_game.gd -- --car --shot=driving
godot --path . --script res://tests/capture_game.gd -- --talk=Hansel --shot=hansel
godot --path . --script res://tests/capture_game.gd -- --cast
godot --path . --script res://tests/capture_game.gd -- --colin
godot --path . --script res://tests/capture_game.gd -- --bus --shot=route
godot --path . --script res://tests/capture_game.gd -- --moon --shot=moon
godot --path . --script res://tests/capture_game.gd -- --guide --shot=guide
godot --path . --script res://tests/capture_game.gd -- --visit=steps --shot=steps
godot --path . --script res://tests/capture_game.gd -- --train --shot=train
godot --path . --script res://tests/capture_game.gd -- --tour
godot --path . --script res://tests/capture_game.gd -- --animals
godot --path . --script res://tests/capture_intro.gd -- --sheet
godot --path . --fixed-fps 60 --script res://tests/capture_episode.gd -- --mode=print --still
```

The episode capture writes `build/episode-<mode>.png` with `--still`. Modes: `opening`, `long-line`, `marker`, `photo`, `toast`, `print`, `miss`, `envelope`, `courier`, `mix`, `mix-andrew`, `mix-john`, `aftermath`, `demo`, `board` and `director`.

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

This script creates a local test build at `dist/RedmondRunaround.app` and a ZIP. It uses ad-hoc signing when `codesign` is available. Official distribution builds are exported separately, signed with Developer ID and hardened runtime, notarized and stapled before packaging.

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
- `scripts/redmond_sights.gd` — outer neighborhoods, moving projects and rail transport
- `scripts/town_guide.gd`, `scripts/directory.gd` — destination data and guide UI
- `scripts/town_crowd.gd`, `scripts/crowd_mesh.gd`, `scripts/crowd.gdshader` — ambient residents
- `scripts/wildlife.gd` — animated animal rigs and habitats
- `scripts/cartoon_character.gd` — shared procedural character rig
- `scripts/cast_data.gd` — cartoon appearance and silhouette profiles
- `scripts/face_design.gd`, `scripts/cast_details.gd` — sculpted head meshes, eyewear and personal details
- `scripts/arcade_car.gd` — four-wheel arcade vehicle physics
- `scripts/mission_manager.gd`, `scripts/going_up.gd` — campaign dispatch, episode scenes, and branching story state
- `scripts/story_scene.gd`, `scripts/photo_camera.gd`, `scripts/live_mix.gd`, `scripts/episode_marker.gd` — skippable scenes, camera viewfinder, broadcast mixer, and episode waypoints
- `scripts/hud.gd`, `scripts/minimap.gd` — interface and live map
- `tests/` — automated smoke and episode tests
- `tools/` — deterministic audio and export tooling

## Roadmap

- Selectable playable cast members and character-specific chapters
- Additional mission chains, moving-target objectives, and unlockable cosmetics
- Improved pedestrian and traffic navigation
- More character animation and voiced dialogue
- A third district and additional interiors
- Remappable inputs and additional accessibility options

## License

Code is available under the [MIT License](LICENSE). Original art and audio are covered by [ASSET_LICENSE.md](ASSET_LICENSE.md). This project is not affiliated with or endorsed by Microsoft, The Simpsons, or any real Redmond business.
