# Changelog

## 0.9.0-test
- Choose your character in the menu (`Esc`, first tab): Jebbe or Juan. You can switch at any time, also in multiplayer. The story mode stays Jebbe's
- New character Juan: 1.85 m, heavy build, blond curls, blue eyes, moustache. Jebbe got a belly
- Other players are now shown as the character they chose, with their own clothes, on foot and in cars
- Fixed: the other player's car jerked back and forth when slowing down. Movement is now time-stamped and played back smoothly, about a tenth of a second behind
- People in the neighbourhood talk. Eight ridiculous voices with forty lines, shown above their heads. All generated, no recordings of real people
- Cyclists who get knocked off their bike scream, each in their own way. The scream breaks off if they lose consciousness
- Fixed: the jaw of the driver could be pulled out of place while the car leaned
- Both players need this version

## 0.8.9-test
- Multiplayer: ride along. Press `E` next to the other player's car to sit beside them, look around with the mouse, `C` changes the camera
- Multiplayer: you now see the other player at the wheel instead of a random stranger, and hear their engine, horn and crashes. Turn signals are shared too
- Multiplayer: name and distance above the other player, and an arrow at the edge of the screen when they are out of view
- Multiplayer: cars you ram or push are now in the same place for both players
- Fixed: two players getting into the same parked car at once ended up in two cars stuck inside each other. Now one drives and the other sits beside them
- Fixed: an error that repeated every frame after an injured driver got up, while bystanders were watching
- Both players need this version. 0.8.8 and older cannot connect to it

## 0.8.8-test
- Fixed: cars in traffic vanished when you hit them or tried to steal them. The car was moved to the centre of the map at the moment it came loose from traffic. The explanation given in 0.8.7 (depth equality on some graphics cards) was wrong, and that workaround has been removed
- Fixed: the automatic gearbox now shifts on engine speed instead of road speed, so the needle no longer sits in the red
- Fixed: changing the window size from the menu cut off the picture instead of scaling it
- Fixed: joining with `--verbind` gave up when the host was still loading. It now keeps trying
- New look for the menu (`Esc`), with explanations for each option and support for keyboard and controller
- `./samen_test.sh` opens two connected windows side by side to try multiplayer on one computer
- Windows version with every release, on the GitHub releases page

## 0.8.7-test
- Fixed: damaged cars could turn invisible on some graphics cards, also after breaking a window. They are now drawn in a way that does not depend on exact depth equality, and the game checks at start-up which method works (`schadetest.txt`)
- Fixed: bodies and bicycles became non-solid once they lay still. Wheels now climb over them, with injuries, bent frames and tyre marks
- Fixed: cars could pass through poles and trees at speed. Signs and lamp posts shear off and fall in the direction of the impact. Trees stay up
- Fixed: a victim could shoot metres across the ground when hit again
- Fixed: opening a car door could push Jebbe through a block of houses into another street
- Fixed: a flat sheet covered the whole cabin of every car. Interiors are visible now, with working gauges, a centre screen, gear lever, pedals, door panels and a real rear-view mirror
- Automatic gearbox shifts at full throttle without lifting, for every wheel size, and no longer bogs down when pulling away
- Turn signals with `-` and `+` (or D-pad), self-cancelling, with clicking relay and dashboard arrows
- New menu (`Esc`): graphics with Apply, Cancel and Defaults, and separate volumes with mute. Settings are saved
- Jebbe turns, starts and stops with weight, and running is a real run instead of a fast walk
- Bystanders move their eyes, blink, look at cars and people, step back from violence, react to accidents and sometimes jump aside
- After hitting someone the street goes quiet and you hear your own heart. Blood on the windscreen, no slow motion, no score

## 0.8.6-test
- The open world starts dry. `R` turns the drizzle on and off
- No more birdsong

## 0.8.5-test
- New HD test scene (`./openwereld_hd.sh`), separate from the original. Same streets, houses and controls
- Sky light is now blocked by buildings, eaves and cars, using a height map around the camera. Nearby surroundings reflect in glass, paint and puddles
- New brick, roof tile, paving, hedge and tree shaders, 16x texture filtering, finer winter trees
- Puddles fill the joints between stones. Rain streaks and splashes stop at roofs and awnings
- Low, Medium, High and Ultra settings, and a built-in measurement (`F4`)
- Fixed in the original scene: house windows lost their rooms, curtains and lights in 0.8.4

## 0.8.4-test
- Fixed: a car you hit could disappear or be torn to shreds, mostly at high frame rates. Damaged cars now always stay where they end up
- The body no longer sways. Stiffer springs and dampers, stability control, calmer steering at speed
- Five new car models of our own design, with invented makes: Kievit Sloot, Van Dalen Polder, Schuur 9, Hogendijk Terp and Twee Kikker. Real panel gaps, headlights, grilles, see-through windows and full interiors. Metallic paint, rain on the glass, five wheel designs
- The inside camera (`C`) now shows the dashboard and steering wheel, and you can see Jebbe behind the wheel
- Every car in traffic has a driver. You can pull the door open and drag them out, then drive off, let them go, or hurt them. Doors can be locked. Injuries build up per body part and are medically plausible. You can stop at any moment and call 112
- First Windows build (`export_presets.cfg`), tested only without graphics under Wine

## 0.8.3-test
- Test location: Jebbe can drive. Get into any parked car with `E`
- Cars crumple. The body is a grid of 135 points joined by over 600 beams that yield and stay bent: noses fold, cars wrap around lamp posts, doors cave in. Bonnets, bumpers, doors and wheels can come off, windows burst, windscreens star, radiators steam, a bent axle pulls to one side, and the engine can die
- Automatic by default. `B` switches to manual, with or without a real clutch. With the clutch you can stall it. There is a rev counter, engine braking, wheelspin and grinding gears
- Cyclists and pedestrians can be hit, with injuries that follow from speed and from what each body part strikes. Whether you call 112 and stay, or walk away, is up to you
- First groundwork for playing together: one player hosts, the other joins by IP address (`F2`). See ONLINE.md
- `Z` slow motion

## 0.8.2-test
- Test location: people. Eight new locals (five women, three men) with their own faces, winter coats and hats
- Cyclists that really ride: feet on the pedals, hands on the bars, leaning into bends, counter-steering, wobbling at low speed, coasting, a foot down when they stop. Some signal, some are on their phone
- Pedestrians with real walking motion, umbrellas when it rains, dogs on a leash, a smoker by the flats and a neighbour with folded arms who keeps an eye on you
- Cycle paths now form a connected network, with a cycle ring around the roundabouts and zebra crossings. Cars give way to cyclists

## 0.8.1-test
- Test location: driving traffic. Cars follow real lanes, steer with their front wheels, and each wheel rolls and rests on its own bit of road
- They give way, use the roundabout, indicate, brake, slow down for speed bumps and stop for Jebbe. Stand in the way too long and they honk. Jump out too late and you get hit
- New road parts: rounded corners at side streets, speed bumps, wider roundabout entries, and a main road that runs on through the polder
- Better wheels and ground shadows for parked cars
- Fixed: "Too many instances using shader instance variables"
- Fixed: startup message "This function should never be used outside the editor"

## 0.8-test
- New separate test location: an open Dutch neighbourhood that keeps going. Start it with `./openwereld.sh`. The game itself is unchanged
- Terraced houses from three periods, walk-up flats, shops, a business park, back alleys, polder and ditches
- Overcast day, dusk and evening, drizzle, wet streets, warm street lights, no neon
- Walking only for now: no other people or fights there yet

## 0.7.1
- New graphics level Ultra (F1): neon light bounces off walls and street, softer shadows, finer fog and reflections. For strong graphics cards
- The chosen graphics level is remembered

## 0.7
- A knife lies there. Pick it up, kick it away or leave it. Everyone fights differently once someone holds it
- Cuts land where they were made: sleeves and shirts open, forearms get cut when blocking, belly wounds open in layers. Afterwards you can call 112 and press your coat on the wound
- The next day you walk back through the same place: a stain, flowers, a wanted poster with a terrible drawing of you
- An evening paper that writes about what you did
- Finishing scenes cleaned up: hands really hold on, arms no longer pass through bodies, no more jumping into position
- Fixed: punches and grips ended up to 7 cm short

## 0.6
- Walking now uses real motion capture; people who are hurt or tired shuffle. The trembling after a fight is gone
- New choices after a fight: break his fingers one by one, or close his throat. You can stop at any moment
- Finger bones, joints, swelling and X-ray view
- Smaller blood pools

## 0.5
- New choice after a fight: break his arm. You pull yourself and can let go until the last moment
- Open forearm fracture in layers: skin, fat, muscle, bone. Little blood
- New sounds: tearing cloth, straining bone, two separate cracks, screams
- People you meet again wear a cast

## 0.4.1
- New name: Just a Man with Glasses (existing progress is kept)
- Overload now comes in short waves instead of lasting the whole fight
- Floating words removed from the screen
- Jebbe is on his own: at home he can rest, listen to music or play games

## 0.4
- Realistic human characters, Jebbe's story, overload, endless nights
- Fixed: people could briefly pass through walls while getting up

## 0.3
- Five nights, X-ray fractures, new locations, shop and saving
