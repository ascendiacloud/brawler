# weather_salvador_lanterns: The night of the lanterns

**Kind** weather. **City** `salvador`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_salvador_lanterns weather`. It is a second weather for this city: `pieces/weather_salvador/` stays as it is.

**The idea.** The market in the evening. Paper lanterns hang on the lines over the street and somebody lights them one by one. The whole street glows in orange and pink, and the lanterns swing with every breath of wind.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **From the first second:** dusk. The lanterns hang dark, already moving a little.
- **After that:** they light up one at a time, from the left to the right, each with a small tremble before it holds. Each one lays its colour on the awnings and on the stones under it.
- **When all of them burn:** a breath of wind runs along the line. Each lantern swings a moment after the one before it, and its pool of light on the floor swings with it, the other way.
- **Once in a while:** one goes out, smokes, and is lit again. Small paper lanterns rise behind the hill, far away, slowly, three or four at a time.

**The painting.** The lines of little flags cross the picture from the pole on the left to the tree on the right, hanging between y 100 and y 165: put the lanterns on a line of your own just below them. A street lamp is painted at (137, 73). The church on the hill is at (680, 75): let a few of its windows light up. Dusk is a violet veil in `draw`. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** They stay as bright as they are now. The lanterns hang in `draw`, behind the fighters, so none of them ever covers a face.

**The light version.** Five lanterns, already lit, with their pools of light. No lanterns far away. `check` asks that it costs less than the full one.

**Sounds.** A match, a soft puff when one goes out, the paper in the wind.

**What cannot happen.** Writing on the lanterns. All of them at the same time. Lanterns that swing together like soldiers. A light that jumps to the other place instead of swinging there. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_salvador_lanterns` GREEN. Film it, and put one picture of your film beside one of `weather_salvador`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** One lantern being lit; then the wind running along the line, lantern after lantern, with the light on the floor. The second part of the film shows the light version.
