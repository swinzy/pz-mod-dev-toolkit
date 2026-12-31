# TeamBanana Mod Dev Toolkit

<p align="center">
  <a href="README.zh-CN.md">简体中文</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="TeamBanana Mod Dev Toolkit" width="240">
</p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3866962024"><img src="https://img.shields.io/badge/Steam_Workshop-Subscribe-2a475e?style=for-the-badge" alt="Steam Workshop: Subscribe"></a>
</p>

## One click from the main menu into a new test world. For people who make mods.

Click **Solo**, and the game goes through every screen by itself: no logos, no rules to pick, no character to make, no opening text. A window in the game moves the time forward.

**Only want to play?** Then you don't need it: it takes away the choices that make a new game yours.

## What it can do

- **Start faster:** skips the logos, the opening text with its click, and the survival guide.
- **New games by themselves:** Apocalypse, a random place and a random character, unless you set something else.
- **The same start every time:** set the rules, seed, place or exact coordinates, occupation, traits and looks.
- **Tidy saves:** `MyMod-1`, `MyMod-2`, `MyMod-3`, or always the same save, replaced each time.
- **Move the time:** 10 minutes, an hour, a day, or to a certain time. Jump there at once, or let the game run there very fast.

Every part can be turned off.

## Quick start

1. Turn the mod on under **Mods** in the main menu.
2. Click **Solo**. That's it.
3. In the game, press **Home** for the time window.

The settings are under **Options > Mods**. A save has its own list of mods: to use the time window in an older save, turn the mod on there too.

## New games

| Setting | What you can choose |
|---|---|
| Rules | Apocalypse, Outbreak, Extinction, Rising or Custom Sandbox |
| Sandbox preset | the name of a preset that you saved in the game |
| Save name | empty: date and time |
| Number saves | on: a new number for each save; off: **replaces the save with the same name** |
| Next number | empty: counts on from the highest; a number you type is used once and **replaces the save that has it** |
| Seed | empty: random |
| Place to start | random, a town from the list, or typed in: a name or `x,y,z` |
| Occupation and traits | random, or a build that you saved in the game |
| Looks | random, or an outfit that you saved in the game |

- Below the number you see the full name of the next save. The game turns spaces into `_`.
- A replaced save is deleted for good, but only when the new world is made. Going back before that loses nothing.
- **Do not skip** leaves a screen to you. So does a setting that cannot be used, such as a name that does not exist: the game stops at that screen.
- Going back to a screen never skips it again.
- Some towns are only offered by the game in Custom Sandbox. They are marked in the list.

## The time window

| | Jump | Speed up |
|---|---|---|
| How | the clock moves at once | the game runs very fast until then |
| What happens in between | nothing is simulated | everything is simulated |
| Good for | dates, times of day, days survived | hunger, crops, rotting food, anything that takes time |
| Where | single player and servers | single player only |

- Speeding up stops when you walk, drive or die, or with **Stop**. Zombies can ignore you meanwhile.
- The time only goes forward: a time that has passed today means tomorrow.
- On a server you need the same right as for `/setTimeSpeed`, which admins have.

## Facts

- For Build 42 (42.23.0 or newer). Lua only.
- Made for single player. On a server, the server and every player need the mod. Only the time window has been tried there.
- In the game: English and Simplified Chinese. Some Chinese characters are missing in the game's own font.
- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866962024)
- Workshop ID: `3866962024`
- Mod ID: `TeamBananaDevToolkit`

## See also

[`pz-dev`](https://github.com/swinzy/pzdev-cli) runs several clients and test servers side by side on Linux, and tests mods automatically. Neither needs the other.

## Licence

The code: [MIT](LICENSE). The logo, poster and icon are not: see [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md).

Not affiliated with The Indie Stone, the makers of Project Zomboid.
