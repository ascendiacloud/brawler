# weather_rio_rain: Summer rain

**Kind** weather. **City** `rio`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_rio_rain weather`. It is a second weather for this city: `pieces/weather_rio/` stays as it is.

**The idea.** The rain that everybody in this city knows: the sky is blue, one fat cloud arrives, it pours for a few seconds with the sun still shining, and then everything steams. It arrives with a noise, does not apologise and leaves.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **Calm:** sun. A few drops fall first, big ones, far apart, each with a dark spot on the floor.
- **It pours, about 6 seconds:** golden rain, because the sun is still there. Water runs along the arches and falls from their edge in thin threads. Flowers of the big pink plant come down with it.
- **It stops, in one second:** the threads turn into drops, the drops get slower. Steam rises from the street and drifts away.
- **The prize:** a rainbow comes out behind the arches, stays a few seconds and fades. Then the next cloud, not always after the same time.

**The painting.** It shows the white arches with blue sky, the yellow tram on top at (612, 60), and four musicians at the left, up to x 420, between y 260 and y 355. The painted people do not notice the rain, so keep them dry: the plants and a small awning of your own over them, or simply less rain there. The rainbow goes in the sky and behind the arches, never in front of them. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** Few drops in `draw_front`, short and thin. The splash is at the feet, at the depth where the drop fell.

**The light version.** A third of the drops, no steam, and the rainbow. `check` asks that it costs less than the full one.

**Sounds.** The first fat drops, the noise that grows and stops at once, the drip after it.

**What cannot happen.** The storm of Santos again: no dark sky, no lightning, no thunder. Rain that starts and stops like a switch. A rainbow over a fighter. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_rio_rain` GREEN. Film it, and put one picture of your film beside one of `weather_rio`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** The end of the rain, second by second: threads, drops, steam, rainbow. The second part of the film shows the light version.
