# Things to watch, in CobaltC

Five programs for the graphics card, full screen, with no sound. Each is a standalone `.cb` file; `cobc -v` reports "lowered pathless and decided" for all of them. Build with `cobc -o NAME NAME.cb`.

| File | What it is | Try |
|---|---|---|
| `xmastree.cb` | A Christmas tree with 700 lamps in falling snow under northern lights, with glass balls, parcels, a snowman and a turning star | `./xmastree`, `./xmastree window`, `./xmastree shot 20 a.ppm`, `./xmastree check` |
| `fireworks.cb` | New Year's Eve over a harbour: a three-minute show with a countdown fired into the sky, the new year written in stars at midnight and a finale; then another, not the same. It can also keep the real time and wait for the real new year | `./fireworks`, `./fireworks midnight`, `./fireworks window`, `./fireworks shot 77 a.ppm`, `./fireworks check` |
| `discoball.cb` | A mirror ball in a disco: 2,016 small mirrors, each throwing its own spots of light over the walls, the lit floor and 36 people dancing, with haze, moving lights, lasers and neon. Six ways of lighting the room and five places for the camera | `./discoball`, `./discoball window`, `./discoball shot 20 a.ppm`, `./discoball check` |
| `reef.cb` | A coral reef at night: moonlight in shafts and moving lines, corals that glow in their own colours, 5,632 fish in four shoals, mantas that scatter them, jellyfish, and the night the corals spawn. Five moods and five places for the camera | `./reef`, `./reef window`, `./reef shot 50 a.ppm`, `./reef check` |
| `balloons.cb` | Sixty-four hot-air balloons over a mountain lake, through a whole day in about two and a half minutes: mist at first light, sunrise, morning, afternoon, sunset, and a night when the balloons glow and paper lanterns rise. The lake mirrors it all | `./balloons`, `./balloons window`, `./balloons shot 30 a.ppm`, `./balloons check` |

`xmastree` controls: space for the next way of lighting the lamps, `f` full screen or window, `p` pause, `esc` or `q` leave. It has no sound, and needs OpenGL 3.3 and its library (`libGL.so.1`) as well as SDL2's.

`fireworks` controls: click for a shell that breaks where you point, space for five at once, `n` straight to the countdown, `f` full screen or window, `p` pause, `esc` or `q` leave. With `midnight`, `n` and `p` do nothing. It needs the same libraries.

`discoball` controls: space for the next way of lighting the room, `c` for the camera's next place, `f` full screen or window, `p` pause, `esc` or `q` leave. It needs the same libraries. The dancers keep 120 beats a minute, if you put on your own music.

`reef` controls: space for the next mood of the night, `c` for the camera's next place, `f` full screen or window, `p` pause, `esc` or `q` leave. It needs the same libraries.

`balloons` controls: space hurries the day on to its next part, `c` for the camera's next place, `f` full screen or window, `p` pause, `esc` or `q` leave. It needs the same libraries.

## Videos for a TV

`./film.sh reef` makes `video/reef.mp4`, and likewise for the others; `./film.sh reef 60` makes a minute of it. The film is 1920×1080 at 60 pictures a second, H.264 with a silent sound track. It is not a recording of the screen: the program's `film` mode draws every picture at its best quality, however long each takes, and hands them to `ffmpeg`. On this machine that takes about two and a half times as long as the film lasts, and the computer is busy meanwhile.

If a TV will not play 60 pictures a second at this size, `ffmpeg -i video/reef.mp4 -r 30 -c:v libx264 -crf 18 -c:a copy reef30.mp4` makes one of 30.

## The graphics card these are written for

An **NVIDIA GeForce GT 710**, a small and slow card, with NVIDIA's driver 470.256.02, on a 1920×1080 screen at 60 pictures a second. How much each program draws was chosen to suit that card, and every time given below was measured on it. None of them has been run on any other.

- **What a card must have:** OpenGL 3.3.
- **A slower card, or a larger screen:** each program notices when pictures come late and lowers its own quality, in up to five steps. On the GT 710 `reef` and `balloons` already do so, to 76% and 62% of the size; `discoball` went to 88%.
- **A faster card** should hold the best quality, but gets nothing more than that: the numbers of fish, balloons, trees and so on are fixed. To ask more of one, raise the samples or the size in `quality()`, or the counts among the constants near the top of each file. Some counts are also written into the shaders and tables, so run the unit tests and `check` after a change.

## How `xmastree` is put together

- **The processor builds the tree once**, in about half a second: 349,152 fir needles on 620 branches, each needle told which two lamps are nearest to it. After that it gives the card only the time and the camera's place for each picture.
- **The lamps' colours are a small picture**, a pixel to a lamp, worked out afresh on the card each time. The needles, balls, snow and flakes all read it, so they are lit by the lamps as they are at that moment.
- **Everything that moves is worked out on the card from the time:** the needles' sway, the star's turn, 9,000 snowflakes, the northern lights.
- **It asks less of a slower card.** If 90 pictures in a row average over 20.8 ms, it uses fewer samples, then a smaller picture stretched to fit: five steps in all.

Checked on 2026-12-22 for `xmastree`:

- `cobc --unittest --run xmastree.cb`: 8 tests pass. Among them: the two lamps given to a needle are the nearest of all 700 (400 places tried); the camera keeps the whole tree in the picture at four shapes of window. No test touches the card.
- `./xmastree check` does, and passes: of 208 lamps on the camera's side, 190 are bright at the pixel where the camera's sums in CobaltC put them (the rest are behind needles or balls, or dim just then; it asks for 85%). At 1920×1080 a picture takes this card (GeForce GT 710) about 14 ms at the best quality, against the 16.7 ms there are at 60 a second.
- **Full screen on this desktop** it stayed at the best quality, and used under 1 second of processor time in 9.
- **The keys** `space`, `p`, `f` (both ways) and `esc` were sent to the live window by a script and did what they should.
- **Pictures** of all six ways of lighting were looked at. An unknown word, an unwritable path and a driver with no OpenGL each exit 1 with a message.

Not checked for `xmastree`: the steps down in quality happening live, since this card never needed them (each was drawn and timed by `check`); any other card or screen; and a run longer than about 15 seconds.

## How `fireworks` is put together

- **No star is stored or moved.** A shell is some twenty numbers. From those, its age and a star's own number the card works out where the star is, and where it was for each piece of its trail.
- **The programme** is written in CobaltC from a random start: 75 seconds before midnight and 104 after, in acts, with ten kinds of shell. The figures and letters are strokes on a 4 by 6 sheet, turned into 1,024 places each.
- **Smoke, town and water are made a pixel at a time.** Smoke hangs where shells burst, drifts, and is lit by the twelve brightest things burning. The water gives back the finished sky, broken by ripples.
- **The tower clock shows the time of the show**, which with `./fireworks midnight` is the real time. The real new year is found with C's `localtime_r` and `mktime`, so it follows this computer's time zone.
- **It asks less of a slower card** as `xmastree` does: four steps, each a smaller picture with fewer stars.

Checked on 2026-12-22 for `fireworks`:

- `cobc --unittest --run fireworks.cb`: 11 tests pass. Among them: one number a second in the countdown and the right year after it; in 39 different shows no shell but numbers and mines bursts in the last seconds, and all are out before the end; the show starts again; started nine days early, it stays quiet, and started 200 seconds early it counts down once.
- `./fireworks check` passes: a figure 7 alone in the sky lights all 1,024 of its places where the camera's sums in CobaltC put them, and nothing else. At 1920×1080 the busiest moments take this card (GeForce GT 710) about 11 ms a picture, against 16.7 at 60 a second.
- **Full screen on this desktop**, through midnight: best quality throughout, 1 second of processor time in 37. The keys and a click were sent by a script and did what they should. `./fireworks midnight` showed the right time on the tower.
- **Pictures** of all ten numbers and every act were looked at. An unknown word, an unwritable path and a driver with no OpenGL each exit 1 with a message.

Not checked for `fireworks`: `midnight` reaching a real new year (the tests run its programme through one, but not the clock); a whole three-minute show live without a jump; the steps down in quality happening live; any other card or screen.

## How `discoball` is put together

- **The spots of light are followed, not painted.** For each picture the card takes every lamp's light to every mirror, flat and hung a little crooked, and on to the wall it meets, and draws the spot into a map of the walls, floor and ceiling. The room, the people and the ball all take their light from that map.
- **The ball shows the room**, a flat piece of it in each mirror.
- **The room is drawn by following lines of sight** in a shader; the polished floor sends them on. The people are drawn as rounded limbs, from a small picture in which the card has worked out how everybody stands at this beat.
- **It was first drawn the other way about**, each pixel asking which mirror lights it. That took 82 ms a picture; the map, and drawing the nearest people first, brought it to 15 to 20.
- **It asks less of a slower card** as `xmastree` does: five steps in all.

Checked on 2026-12-22 for `discoball`:

- `cobc --unittest --run discoball.cb`: 10 tests pass. Among them: every mirror's light obeys the law of reflection and lands on a wall; the lights and the camera never jump; the camera stays in the room and keeps the ball in the picture.
- `./discoball check` passes: of 440 spots followed to a wall by CobaltC's own sums, 414 are bright in the card's picture there; of 1,876 places between spots, 1,711 are not. It asks for 90% of each. At 1920×1080 this card (GeForce GT 710) takes 15 to 20 ms a picture at the best quality and 13 to 16 at the next, against the 16.7 there are at 60 a second.
- **Full screen on this desktop** it had gone down one step by itself, to 88% of the size, by the end of a run of about 37 seconds. When it did so was not recorded. It used 1 second of processor time in the first 31.
- **The keys** were sent by a script and did what they should. Paused, two photographs of the screen differed in 6 pixels of two million; why was not looked into.
- **Pictures** of all six ways of lighting and all five places of the camera were looked at. An unknown word, an unwritable path and a driver with no OpenGL each exit 1 with a message.

Not checked for `discoball`: a run longer than about 40 seconds, and any other card or screen. There is no strobe light and nothing is meant to flash faster than twice a second over a large part of the picture, but it was not measured against any standard for people sensitive to flashing light.

## How `reef` is put together

- **The fish decide for themselves.** For each picture the card moves every fish by what is about it: six neighbours in its shoal, the bed, the mantas, the camera, and what the shoal circles. Their places live in two tables on the card, each step written from the last. The processor never sees them, except in `check`.
- **The moonlight's lines are worked out from the waves**: how much a small square of light is squeezed on its way down says how bright it is there. The same picture lights the bed, the corals, the fish and the shafts in the water.
- **Everything that grows is tubes round curves**, from one shader: 420 corals of seven kinds, planted by CobaltC on the rock, none on top of another. Triangles share their corners through a list of numbers, which cut what the corners cost to under half.

Checked on 2026-12-22 for `reef`:

- `cobc --unittest --run reef.cb`: 11 tests pass. Among them: every coral stands on rock and clear of the camera's way; the camera never jumps or touches the bed; the mantas and jellyfish keep off the reef, and the mantas clear of one another and of the camera.
- `./reef check` passes, in about 22 seconds. After swimming for 25 seconds, no fish is in the bed or out of the water, and none has strayed over 7 metres from what its shoal circles. Of 908 lines of sight that CobaltC followed to sand, the picture agrees how far off it is in 807; corals standing in the way should account for the rest, which was not looked into. Of 58 jellyfish in view, 57 shine where they should.
- **A fault was found and cured**: about one picture in a hundred had a white square in it, from a pixel at the edge of a sliver worked out from a point outside it. The same 700 pictures now have none, and `check` looks through 700 others.
- **Speed**: at 1920×1080 this card (GeForce GT 710) takes 17 to 21 ms a picture at the best quality, 15 to 18 at 88% of the size and 13 to 15 at 76%. In both live runs, of about half a minute, it had settled at 76% by the end. It used 1 to 2 seconds of processor time in 29.
- **The keys** were sent by a script and did what they should. Paused, two photographs of the screen were the same in every pixel.
- **Pictures** of all five moods and all five places of the camera were looked at. An unknown word, an unwritable path and a driver with no OpenGL each exit 1 with a message.

Not checked for `reef`: a run longer than about half a minute, and any other card or screen.

## How `balloons` is put together

- **CobaltC makes the land once**: a table of 768 by 768 heights over eight kilometres, with a gap in the range where the sun comes up and another where it goes down. It also places 7,000 firs and 56 houses. After that it sends the card only the hour's colours, the camera, and where the balloons and geese are.
- **The mountains' shadows** are worked out afresh for each picture, by stepping from the ground toward the sun or moon. The mist is lit through the same shadows.
- **The lake is a second picture** of everything upside down, half as large, broken up by small waves.
- **The balloons' cloth** is eight patterns worked out in a shader, lit by the sun from outside and through the cloth, and by the burner from within.

Checked on 2026-12-22 for `balloons`:

- `cobc --unittest --run balloons.cb`: 10 tests pass. Among them: the balloons keep clear of the ground, of one another and of the camera; the camera never touches the ground or jumps, and faces both sunrise and sunset; the colours of the day never jump.
- `./balloons check` passes. Of 1,584 lines of sight CobaltC followed to the lake, the picture agrees how far off it is in 1,567; of 1,047 to land, 894, where trees and houses in the way and the card's coarser net of the land should account for the rest, which was not looked into. All 204 balloons in view are where they should be, and 109 of 110 images in the lake. None of 500 pictures has a pixel gone wrong.
- **Speed**: the heaviest of the five. At 1920×1080 this card (GeForce GT 710) takes 20 to 25 ms a picture at the best quality, 17 to 18 at 76% of the size and 14 to 15 at 62%, which is where a live run of about 45 seconds had settled by its end. It used 3 seconds of processor time in 38.
- **The keys** were sent by a script and did what they should. Paused, once the quality had settled, two photographs of the screen were the same in every pixel.
- **Pictures** of all six parts of the day and all five places of the camera were looked at. An unknown word, an unwritable path and a driver with no OpenGL each exit 1 with a message.

Not checked for `balloons`: a run longer than about 45 seconds, so a whole day has not been watched live from end to end; and any other card or screen.

## Limits

- `xmastree` gives the card the time as a 32-bit float. After about a day of running, that can no longer tell one picture's time finely from the next, and the snow should begin to fall in small jerks; starting it again cures that. This is worked out, not seen.
- `discoball`'s dancers have no faces, cast no shadows and do not show in the ball. A spot that falls on somebody still shows on the floor behind them.
- `reef`'s animals and corals cast no shadows, and fish of one shoal may pass through fish of another.
- `balloons`: the balloons cast no shadows, nobody is in the baskets, and most of the farther trees are left out of the lake's picture.
