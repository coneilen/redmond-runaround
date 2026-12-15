# Gameplay evolution

## Reference review

The second-pass design was informed by the [The Simpsons: Hit & Run gameplay overview](https://en.wikipedia.org/wiki/The_Simpsons:_Hit_%26_Run#Gameplay), particularly its driving-led sandbox, varied timed missions, useful collectible economy, vehicle selection, hidden vehicles, warning/chase meter, and card-unlocked bonus activities.

The implementation uses original characters, setting, dialogue, music, mission content, artwork, and code. It does not reproduce the original game's maps, story, assets, or missions.

## Mechanics translated into Redmond Runaround

| Design idea | Original implementation |
| --- | --- |
| On-foot and driving sandbox | A connected Redmond and Overlake with enterable landmarks, conversations, traffic, collectibles, and interactive fixtures |
| Varied timed missions | Collection/delivery, checkpoint driving, fetch/return, a ten-gate rival race, pop-up kiosks, a timed school bus route, and a mixed driving/walking finale |
| Coins with a purpose | Coffee cups purchase vehicles and pay parking-enforcement fines |
| Accessible vehicle selection | Four CARS phone booths buy and select persistent vehicles without searching for the physical car |
| Hidden vehicles | Seven cards reveal the Marymoor Lake Launcher as well as its phone-garage unlock |
| Trading-card bonus unlock | Seven hidden raccoon cards unlock Overlake Overdrive's rival race |
| Warning and police response | A family-friendly ruckus meter rises after traffic impacts and rises slightly when clearing rogue kiosks; parking enforcement chases, fines, or loses the player |
| Instant retries | Conversations and the stadium offer immediate mission replays |

## Expanded geography

The original town remains intact. A bridge across Lake Sammamish now leads to Overlake:

- Cloud Nine Mall, with an enterable interior and Andrew's Malware Mallfunction mission
- Overlake Overdrive stadium and its multi-road rival circuit
- Four additional road segments forming a connected district loop
- Houses, trees, parking areas, mission props, a CARS phone, and a hidden raccoon card

The minimap covers both districts and marks Cloud Nine Mall and Overlake Overdrive.

## Deliberate adaptations

- No pedestrian harm, melee combat, weapons, or vehicle explosions.
- Property damage is limited to explicitly fictional rogue advertising kiosks and traffic collision consequences.
- Enforcement is a readable chase-and-fine system rather than a violent failure state.
- Dialogue choices teach controls, point toward missions, provide local jokes, and allow replay instead of starting errands without confirmation.
- Every discovery and purchase saves locally; there is no telemetry or online account.

## Outer districts and ambient life

The pocket guide (Tab / Back) pauses gameplay and separates optional cyan sightseeing pins from gold mission objectives. Pins indicate the approach to a place, not a driving route. Places are original Redmond jokes: a school hamster powers the P.E. department, a giant reading lens toasts an ice-pop-stick office tower, and an escalator to open air returns its riders to a bouncy pastry. The fire, flying rubbish and animal antics are non-damaging scenery.

The working One-Line runs between three elevated stations. Walk up a ramp and use the interaction key to ride to the next stop. The Solar Express prototype nearby is stranded. The Ferris wheel and carousel are animated scenery, not boardable rides.

Only the named cast offers character dialogue, jobs or story progression. Background people use a separate multimesh renderer and do not have interaction targets. Animal models blink, move and react to a nearby player. The original school raccoon interaction remains available.

## Hansel's schemes and the bus route

Andrew first helps Colin close Hansel's ad kiosks, then tips off Theo about a way to keep school rides free. Accept **Fare Game** from Theo to get behind the wheel. At Ridge School, The Cache Bar, the pier and Cloud Nine Mall, keep the bus inside the ring below 1.25 m/s for 0.75 seconds. Driving straight through a stop does not count. The bus remains available at phone booths.

After the route, Andrew offers **Moon With a View** at Cloud Nine Mall. Redirect the three dishes in any order. Approach the final stadium console on foot to take Hansel's face off the moon. Existing saves keep their original five completion flags, with new chapters appended.

## Useful future expansion

- More character-specific story chapters and selectable playable cast members
- Outfit unlocks and additional mission archetypes such as following a moving target
- More complex traffic navigation and optional race difficulties
- Additional interiors and a third district
- Developer ID signing and notarized public builds
