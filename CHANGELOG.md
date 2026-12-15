# Changelog

## 0.8.2 — Traffic flow and recovery

- Corrected the west-side route that sent drivers into oncoming traffic. Drivers now yield at crossings, leave space to merge and check for obstacles beyond turns.
- Drivers can back up when clear, pass a blockage and return to their lane. Inactive patrol cars and race rivals no longer block the road.
- Added a 24-vehicle traffic regression test covering a blocked junction, a pedestrian in the road and the school bus stop.
- Added Resume, Restart and Exit Game to the Escape menu.

## 0.8.1 — Episode art and interface

- Added a department seal, framed fee notice, community bulletin board, executive raccoon outfit, sealed envelope and a distinctive 404 roof sign for the Shredder Express.
- Gave episode waypoints grounded rings and animated chevrons. Updated the scene banner, speaker badge and skip controls.
- Added a live framing reticle and clean instant prints to Chau's camera. Kept Colin and the beacons out of the viewfinder.
- Rebuilt Zeke's desk with three color-coded channel strips, cue-driven meters, fader positions and an on-air light.

## 0.8.0 — The Department of Going Up

- Added the first three-job, branching sitcom episode, **The Department of Going Up**, starting with **Chau** at Caffeine Cascade and weaving **Colin**, **Hansel** and **Andrew** together with **Chaitanya**, **David**, **Lin**, **Theo**, **Zeke** and **John**.
- **Exhibit A** adds an interactive camera viewfinder (`PhotoCamera`) that evaluates live rider timing, Hansel's fee sign and the giant lens toasting The Popsicle Palace, followed by a choice of giving the evidence to **Raincheck TV** or **Andrew**.
- **Paper Trail** pairs **David** with an animated trunk-dipping envelope handoff from **Marigold** the elephant, then branches into either **Lin**'s courier van pursuit to Trash Summit or **Andrew**'s choice of a Marymoor raccoon paw print + **One-Line** train ride versus a loaner-bus fan club pickup.
- **Live From Floor 404** puts Colin in **Theo**'s loaner bus and branches into either **Zeke**'s three-channel **Raincheck TV** mixing desk (`LiveMix`) or a public escalator-to-pastry demonstration, leaving persistent aftermath signs, mart bulletins, TV headlines, raccoon promotion and updated NPC dialogue.
- Added skippable in-engine story scenes (`StoryScene`) that pause mission timers and restore cameras, crowds, vehicles and controls cleanly on skip or completion, plus timeout cleanup and replay options for every episode job.
- Added `tests/episode_test.gd` (65 checks covering both branches, timing rejection, both endings, failure/timeout cleanup, replay and save migration) and added it to CI.

## 0.7.0 — The Missing Floor

- Extended the street grid with a civic district, northern loop, western bypass, South Market and eastern ridge. The pocket guide has 36 landmark entries and six wildlife destinations.
- Added the 30-meter escalator to open air with 16 looping riders, a bouncy landing, a swaying wooden tower, a giant lens, a burning tire pile, an animated trash mountain and other civic mishaps.
- Added a three-station elevated train, a stranded solar prototype, an animated midway, new shops and interiors, homes and viewpoints.
- Added 28 animals, six jumping salmon and an updated park raccoon. Expanded the pedestrian population to 454, plus the escalator riders, and traffic to 24 vehicles.
- Extended the smoke suite to 412 checks, including directory navigation, routes, transit, animals and landmark coverage.

## 0.6.0 — A busier town

- Added 241 unnamed residents roaming footpaths, jogging, chatting and cheering in Redmond and Overlake. They glance and wave at Colin without entering conversations or triggering objectives.
- Batched the crowd into 32 shared looks and animated their limbs on the GPU. Residents stay out of cinematic and portrait shots.
- Added route, interaction isolation and visibility checks. The smoke suite now runs 282 checks.

## 0.5.0 — The whole town

- Added Chaitanya, Chau, David, John, Lin and Theo. Updated Camilo and Omotola and gave all 20 characters individual faces and proportions, animated cameos and a group photo.
- Continued Hansel and Andrew's story with Fare Game and Moon With a View, including a free bus route, satellite dishes and an on-foot finale.
- Expanded the garage with a school bus and delivery van. Increased traffic from four to fifteen vehicles, with taxis, school stops, lane following and Overlake routes.
- Sculpted individual jawlines and cheeks, tailored outfits and glasses, and updated Zeke's pink hair, Colin's rounded silhouette and Andrew and Camilo's taller builds.
- Corrected forward acceleration relative to the headlights and chase camera. Expanded the smoke suite to 273 checks.

## 0.4.3 — Smoother orchestral phrasing

- Gave Quirky Cartoon Romp a steadier pizzicato pulse and longer horn and woodwind phrases. Bowed violins, violas and cellos carry the harmony across cuts.
- Simplified competing runs in the chase and reserved the biggest brass accents for the visual punchlines. The 44-second opening keeps its original timing.

## 0.4.2 — Orchestral opening

- Reorchestrated Quirky Cartoon Romp with recorded brass, woodwinds, string sections, harp, mallets and orchestral percussion from VSCO 2 Community Edition.
- Added off-beat brass answers, Lydian key changes, a muted trumpet and bassoon exchange, and a full ensemble stinger timed to the photo.
- Added a reproducible offline sample renderer. The 128-beat cut and stereo WAV playback remain compatible with the existing game.

## 0.4.1 — Quirky Cartoon Romp

- Set the opening to the full four-part ABC composition at 174 BPM. Godot plays a stereo General MIDI render with synchronized cartoon effects.
- Retimed the film to 128 quarter notes. The 5/4 bar leads into Hansel's donut gag, and the last chord lands on the photo caption.
- Added score regeneration instructions and two timing checks, bringing the smoke suite to 158 checks.

## 0.4.0 — The Great Donut Getaway

- Replaced the five-stop opening tour with a 28.8-second comedy short starring Eirini, Zeke, Omotola, Colin, Hansel, Andrew and a raccoon.
- Added a stereo orchestral score and synchronized sound effects, from the first falling sign to the last camera shutter.
- Added a separate film stage, fresh replay state, frame-accurate stills, a storyboard sheet and a clean movie capture mode.
- Expanded the smoke suite to 156 checks, including music length, stunt timing, skip, replay and natural completion.

## 0.3.0 — Visual overhaul

- Added ink outlines, a layered mountain sky, cel-shaded characters, new hairstyles and outfits, and animated conversation portraits.
- Added Hansel as Cloud Nine Mall's fictional boss and Andrew as his executive assistant. Both react to the status of Malware Mallfunction.
- Rebuilt vehicle bodywork with sloped glass, lights, trim and model-specific details. Repainting affects only the selected car.
- Added storefront marquees, gabled houses, sidewalks, traffic signals, trees and parkway details. Reframed the tour and opening view and refreshed the HUD and map.
- Expanded the smoke suite to 145 checks and added direct screenshot and cast-sheet capture options.

## 0.2.1 — 2026-12-14

- Added a clearly labeled **Replay the Town Tour** button to the title screen
- Verified intro replay returns cleanly to the title screen
- Expanded the smoke suite to 97 checks

## 0.2.0 — 2026-12-14

Intro, dialogue, interactivity, and expanded gameplay.

- Original 18-second cloud-logo cinematic with five landmark camera shots, skip controls, and an original orchestral cartoon score
- Multi-choice conversations for every character and interactive town object
- In-game tutorials for movement, driving, missions, collectibles, garages, and progression
- Nine town-object interactions with dialogue, animations, discovery bonuses, espresso boost, and car paint
- Connected Overlake district with bridge, mall, stadium, houses, and rival-race roads
- Five complete missions: collection/delivery, checkpoints, fetch/return, kiosk clearing, and a ten-gate rival race
- Seven persistent raccoon cards unlock the bonus race and hidden Lake Launcher
- Four CARS phone booths buy and select four persistent vehicles with different handling
- Persistent car colors, garage ownership, cards, discoveries, missions, and cups
- Family-friendly ruckus meter, parking-enforcement chases, escapes, and cup fines
- Expanded 95-check automated smoke suite

## 0.1.0 — 2026-12-14

First public playable vertical slice.

- Native macOS ARM64 Godot 4.8 application
- Compact cartoon Redmond with original landmarks and enterable interiors
- Byte Size Mart, The Cache Bar, Redmond Ridge School, and Infinite Loop
- Thirteen photo-inspired procedural cartoon characters
- On-foot movement, sprinting, jumping, and interaction
- Arcade car physics, enter/exit, handbrake, traffic, horn, and recovery
- Byte-Sized Breakfast, Detention Dash, and Cache Crash missions
- Twenty collectible coffee cups, mission rewards, and local saved progress
- Title screen, pause menu, minimap, HUD, dialogue, and interaction prompts
- Keyboard/mouse and controller input, including right-stick camera
- Original procedural artwork, icon, music, and sound effects
- Automated 23-check gameplay smoke test and GitHub Actions validation
