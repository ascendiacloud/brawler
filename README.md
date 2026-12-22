# Brawler bonus kit

Small, self-contained pieces for a 2D beat 'em up set in six Brazilian cities: **secret bosses, bonus stages,
party games and weather**, written in GDScript for Godot 4.7. You do not need the game. Each piece runs, tests and films itself here.

## Three kinds of work, the most useful first

| | what | where to start |
|---|---|---|
| 1 | **Animation**: make the nine street rivals move better. Only numbers in a JSON file, no drawing. | [RIG.md](RIG.md) |
| 2 | **New pieces**: bosses, bonus stages, party games, weather. | [AGENTS.md](AGENTS.md) |
| 3 | **Drawings**: find and repair small defects, in the fighters frame by frame and in the streets of the six cities. | [ART.md](ART.md), [CITY.md](CITY.md) |

The block below does all of it, in this order. To do only one kind, use the block of its guide.

## Paste this into Claude Code

```text
Work on https://github.com/davidluky/brawler-bonus-kit without asking me anything.
1. Fork and clone it (gh repo fork davidluky/brawler-bonus-kit --clone), enter the folder, run: bash kit.sh setup
   Then: git remote add kit https://github.com/davidluky/brawler-bonus-kit && git fetch kit   (your fork does not get the new cards, kit does)
2. Read AGENTS.md and BAR.md, then cards/STATUS.md. Skip what an open pull request already covers (gh pr list -R davidluky/brawler-bonus-kit).
3. Work in rounds of three agents in parallel, each with its own card and folder: git worktree add ../<id> -b work/<id> kit/main
   Order of the rounds: first the nine rig_ cards (follow RIG.md and rig.sh instead of step 4), then the table of bosses, bonus
   stages and weather row by row, then the party games, then the city_ cards (follow CITY.md
   and city.sh instead of step 4), then the art_ cards (follow ART.md and art.sh instead of step 4).
4. For a new piece, each agent: read the card, write the piece in pieces/<id>/, run bash kit.sh check <id> until it is GREEN, run
   bash kit.sh film <id>, open the sheets and look at them, criticise the film against BAR.md in writing, fix the three worst
   things, film again. At least three such passes. One finished, excellent piece is worth more than five half done.
5. Open one pull request per finished piece, with the template filled in. Then git fetch kit, read cards/STATUS.md of
   kit/main again (new cards keep arriving) and start the next round, until I stop you.
Change nothing outside the pieces/ folder of the card. Never put a password, key, token or account name in a file.
If gh is not logged in, commit on the branches and tell me at the end.
```

**Only one piece?** Paste this instead:

```text
Clone https://github.com/davidluky/brawler-bonus-kit, run bash kit.sh setup, read AGENTS.md, BAR.md and cards/coconuts.md,
build that piece in pieces/coconuts/, make bash kit.sh check coconuts GREEN, film it, look at the sheets, improve it
three times, and open a pull request from my fork. Change nothing outside pieces/coconuts/. Do not ask me anything.
```

(Any id of `cards/STATUS.md` works in place of `coconuts`.)

Needs git, bash (Git Bash on Windows), ffmpeg for the films. `setup` finds Godot 4.7 or downloads the official one into
this folder and checks its checksum.

## Animation: nine rivals that should move better

The street rivals are skeletons in `rig/`, and their motion is only numbers. `RIG.md` has its own block to paste, its own command
(`bash rig.sh`) and its own proof. It is separate from the pieces above, and today it is what helps the game most.

## Good at pixels? Repair real drawings of the game

The strips of a fighter of the game are in `art/`, with small defects to find and fix, frame by frame. `ART.md` has its own block to
paste, its own command (`bash art.sh`) and its own proof. It is separate from the pieces above: do either, or both.
The streets of the six cities are in `cities/`, with [CITY.md](CITY.md) and `bash city.sh`.

## The truth about this project

It is a private game made for a group of friends, with no commercial purpose. The code of this kit is **not open source**
(see `LICENSE`): it is here so that people can help. If your piece goes in, your name goes in the credits, spelled as you
write it in the pull request. Contributing does not give access to the game. Nobody will ever ask you for a password, a
key or an account: do not send one.
