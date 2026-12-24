# weather_curitiba_frost: Frost

**Kind** weather. **City** `curitiba`. **Guide** [AGENTS.md](../AGENTS.md), "A weather". **Start** `bash kit.sh new weather_curitiba_frost weather`. It is a second weather for this city: `pieces/weather_curitiba/` stays as it is.

**The idea.** The coldest morning of the year. The lawn is white, the bench has a skin of ice, and the lake smokes. Then the sun comes over the buildings, and where its light touches the grass, the white turns back into green, slowly, like a curtain.

**What happens.** Decided in `tick`, so that all players see it at the same moment.

- **The beginning:** white grass, a pale blue light, tiny points that sparkle here and there, never all together. Threads of vapour rise from the lake, straight up, because there is no wind.
- **The sun:** a line of warm light walks over the lawn. Behind it the frost melts: the grass turns green, drops shine, the bench drips. In front of it everything is still white.
- **Then a cloud:** the light goes away and the frost comes back, growing from the edges in small needles. The time is never the same twice.
- **Life:** a jay lands on the bench, slips a little, looks offended and shakes itself. Now and then a thin sheet of ice on a puddle breaks by itself, with a star of cracks.

**The painting.** It shows the lake between y 235 and y 315, the lawn in front of it, a lamp whose glass is at (416, 192), a bench at about (510, 305) and the large pine at the left. The sky is pink: a thin cold veil makes it early morning. For the bird you may use the drawings `jay` and `jay_flying` with `Kit.Art.put`. In a fight the camera moves up to 480 px (`view_x`), and beside the painting stands the same one turned as in a mirror: a thing at `x` is there again at `1920 - x`, less `view_x`.

**The fighters.** The floor of the street stays free of white, with a little frost only along its far edge: white shoes on white ground cannot be read. A small cloud of breath over the lawn is welcome, but do not try to put one on their mouths: a weather does not know where they are.

**The light version.** The frost and the line of light, without needles, vapour or bird. `check` asks that it costs less than the full one.

**Sounds.** Tiny cracks of ice, drops, the wings of the jay.

**What cannot happen.** Snow: nothing falls from the sky. The mist and the pine nuts of the other weather of this city. Sparkles like a Christmas tree. A loop that the eye catches. A fighter who is harder to see than without the weather. More than two flashes in a second.

**How to prove it.** `bash kit.sh check weather_curitiba_frost` GREEN. Film it, and put one picture of your film beside one of `weather_curitiba`: somebody who sees both must say at once that they are two different days.

**What to look at in the film.** The line of light on the lawn: green behind, white in front, and between them a moment of drops. The second part of the film shows the light version.
