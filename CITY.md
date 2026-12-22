# Repairing the streets of the six cities

The real backgrounds of the game, in `cities/`: six Brazilian cities, three panels each, joined side by side into one long street. The
places where two panels meet were blended by machine and it shows: ghosts, mirrored copies, half-faded objects. Your job is to repair
them, and the small defects in the middle, without changing the place. The drawings may be used only to contribute here (`LICENSE`, section 6).

## Paste this into Claude Code

```text
In the brawler-bonus-kit repository, repair the street of one city without asking me anything.
1. If there is no clone yet: gh repo fork davidluky/brawler-bonus-kit --clone. If there is no remote called kit:
   git remote add kit https://github.com/davidluky/brawler-bonus-kit. Then git fetch kit, then
   git worktree add ../city-rio -b work/city_rio kit/main, enter it, run: bash kit.sh setup
2. Read CITY.md and cards/city_rio.md, and look at the finished example: bash city.sh compare _example_city, then open
   the pictures in build/_example_city/.
3. bash city.sh inspect rio, open every picture it makes and LOOK. Write down each real defect with its box.
4. bash city.sh start rio 1 (then 2, then 3), repair the picture with a script of your own kept outside the repository, list each
   repair in the .json, run bash city.sh check city_rio until it is GREEN, then bash city.sh compare city_rio, look at every
   picture, and redo the repair that you can still find without knowing where it was.
5. Open one pull request with the three panels. Change nothing outside pieces/city_rio/.
```

## How the street is built

- Each panel is 2172 x 724 px. The game shows 2156 columns and covers the last 16 with the next panel: **column 2155 of a panel touches
  column 0 of the next**. When you repair a seam, repair both panels, and copy columns 0 to 15 of the next one into 2156 to 2171.
- The fighters walk on the road, from about y = 515 down. Keep it calm and flat: nothing there may look like an object.
- The game adds signs, people walking, smoke, light and water on top. Blank boards and plates stay blank: **never draw letters, numbers or logos.**
- `keep` in `cities/<city>.json` lists the boxes the game animates by cutting them out of the drawing (red in `inspect`). Not a pixel may change there.

## The defects to look for

| kind | what it looks like |
|---|---|
| `seam` | a vertical line where colour, light or an object breaks |
| `faded double` | a half-transparent object over another one |
| `mirrored copy` | the same thing reflected at the two sides of a seam |
| `crooked line` | a wall, a rail, a window or the horizon that breaks or tilts |
| `repeated thing` | the same person, sun or boat twice within one screen (1632 px) |
| `fake letters` | scribbles that pretend to be writing: replace them with a clean surface |
| `floating thing` | something without support, or cut in the air |
| `broken outline`, `loose pixel`, `wrong light`, `other` | say what |

The best repair is small and made of the panel itself: cover a ghost with clean road, sky, wall or leaves taken from the same
panel, at the same height, with a soft edge; finish an object that was cut with its own outline. You may use an image generator for a
missing piece, if it looks like the rest at twice the size. Do not smooth, sharpen, recolour or "improve" the rest.

## What you deliver

In `pieces/city_<city>/`: `1.png`, `1.json` and so on, only the panels you changed. `start` creates both.

```json
{"city": "rio", "panel": 1,
 "defects": [{"kind": "faded double", "box": [2110, 262, 62, 146], "what": "half a window dissolves into the next wall"}]}
```

`box` is [x, y, width, height]. Pixels may change only inside the boxes. A large repair may have a large box; do not use one box for everything.

## What `check` proves

Same size. No change outside the boxes or inside the animated places. No transparent pixel. The two sides of each seam no more than 6 of 256 rougher
than today, or than usual neighbours in that panel. The files in `cities/` untouched. It cannot see beauty: that is your eye, with `compare`.
