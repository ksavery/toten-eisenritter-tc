# Project: Toten Eisenritter TC

**Project: Toten Eisenritter** (LY203 Productions, 2005 / Wolf4SDL Edition), a 60-level fan expansion inspired by Wolf Skevos-Jones's *Project: Eisenritter* and *Weapons of Vengeance*, playable in UZDoom on AFADoomer's [Wolf3D TC 3.0](https://github.com/AFADoomer/Wolf3D-TC-3.0).

**Quick links:** [Story & Features](#story--features) · [How it fits together](#how-it-fits-together) · [Setup on Windows](#setup-on-windows) · [Setup on Linux](#setup-on-linux) · [Screenshots](#screenshots) · [Options & Controls](#options-controls--cheats)

<table>
<tr>
<td width="50%"><img src="docs/images/ter-title.png" alt="Project: Toten Eisenritter title screen"></td>
<td width="50%"><img src="docs/images/ter-credits.png" alt="Project: Toten Eisenritter credits screen"></td>
</tr>
<tr>
<td align="center"><sub>Title screen (LY203 Productions, 2005)</sub></td>
<td align="center"><sub>Credits screen</sub></td>
</tr>
<tr>
<td><img src="docs/images/tc-ter1.png" alt="Floor 1: Arctic Mountain"></td>
<td><img src="docs/images/tc-ter9.png" alt="Floor 9: Genetic Labs"></td>
</tr>
<tr>
<td align="center"><sub>Floor 1 — <i>Arctic Mountain</i></sub></td>
<td align="center"><sub>Floor 9 — <i>Genetic Labs</i></sub></td>
</tr>
</table>

---

## Story & Features

Built on top of AFADoomer's Wolf3D TC `GameExtension` API:

- **All 60 levels** — Spanning *Arctic Mountain*, *Snow Cliffs*, *Ice Cave*, *Genetic Labs*, secret Nazi bases, and Egyptian tombs, with TER's per-floor ceiling and floor colours (`vgaCeiling[]`, `vgaFloor[]`, `wl_draw.cpp`), its extra wall set (map codes 144–189, `wl_game.cpp`), floor numbers 1–60, each level's own IMF AdLib track from TER's `songs[]` table (`wl_play.cpp`), and the story texts shown entering floors 8, 16, 18, 21, 23, 31, 35, 41, 45, 48, 51 and 57 (`INTART*.TER`).
- **Custom statics & pickups from TER's source** — Every custom static (tiles 1–18, 71–89, 224–227, 380–386; `statinfo[]` + `ScanInfoPlane`) with its own `VSWAP.TER` sprite, solidity and pickup: Bronze & Iron Keys, gold and master-crown treasure, the God Mode Artifact (invulnerable until you die), the Death Artifact and landmines (which also kill enemies that chase onto them), needles and 25-round clips. 200 health from the start, 300 bullets.
- **TER's weapons and enemies** — The Mauser and StG44 rifles, silenced Sten, missile launcher, flamethrower and lightning gun with their own ammo and TER's attack frames; Space Marines, Waffen SS, SS 2/3, Guard 2, scientists, the Mecha Storm, Karl Grosse, the Cyborg, the Mummy and the bosses with their own sprites, hit points, sounds, score and drops; TER's digitized and AdLib sounds.
- **Authentic presentation** — Original `VGAGRAPH.TER` title, credits, menu graphics, and *Read This!* articles.
- **Optional modern enhancements** — Dynamic lights on by default (TER's lamps are the TC's own, which cast their light pools), plus live **Distance Shading** (`0.0`–`2.0`) and **Field of View** (`75`–`120`) sliders in TC Options.

---

## How it fits together

| Piece | Where it comes from | Built into |
|---|---|---|
| **The Wolf3D TC** | AFADoomer's repo (`areyep-dev`), cloned next to this one | `run/Wolf3D-TC.ipk3`, loaded as IWAD |
| **The Toten Eisenritter mod** | this repo | `run/TotenEisenritter.pk3` |
| **The game data** | your own free copy of `Prjtoteisen_SDL_0.zip` (Wolf3D.net) | `VSWAP.TER`, `GAMEMAPS.TER`, `MAPHEAD.TER`, plus `run/TotenEisenritter-data.pk3` |

No copyrighted game data is stored in this repository.

---

## Setup on Windows

```powershell
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/toten-eisenritter-tc.git
cd toten-eisenritter-tc
py tools\stage.py --source $HOME\Downloads
py tools\build.py
uzdoom -iwad run\Wolf3D-TC.ipk3 -file run\TotenEisenritter.pk3 run\TotenEisenritter-data.pk3 run\VSWAP.TER run\GAMEMAPS.TER run\MAPHEAD.TER
```

---

## Setup on Linux

```bash
git clone -b areyep-dev https://github.com/ksavery/Wolf3D-TC-3.0.git
git clone https://github.com/ksavery/toten-eisenritter-tc.git
cd toten-eisenritter-tc
python3 -I tools/stage.py --source ~/Downloads
python3 -I tools/build.py
tools/play.sh
```

Headless smoke test (jump to any floor 0–59 with `+toten_eisenritter_startmap`):

```bash
tools/headless.sh 15 +toten_eisenritter_startmap 0 +map Level +wolfmod_test smoke
```

---

## Screenshots

### Dynamic Lights & Distance Shading, before and after

<table>
<tr><th width="50%">Dynamic Lights On (default)</th><th width="50%">Dynamic Lights Off (classic)</th></tr>
<tr>
<td><img src="docs/images/set-lights-on.png" alt="Dynamic Lights On"></td>
<td><img src="docs/images/set-lights-off.png" alt="Dynamic Lights Off"></td>
</tr>
</table>

<sub>Floor 11 — Lab Dungeons. With dynamic lights on, the lamps light the floor and walls around them and the rest of the room is shaded a little darker; off is the classic look, with the light pools painted into the lamp art.</sub>

---

## Options, Controls & Cheats

- **TC Options** (*Options → Wolf3D TC Options*): **Use Dynamic Lights**, **Distance Shading** (`toten_eisenritter_shadestrength`, `0.0`–`2.0`), **Field of View** (`fov`, `75`–`120`), plus full HUD & compatibility options.
- **Useful keys**: `F1` (*Read This!*), `E` / `Space` (open doors & pushwalls), classic Wolf3D cheats when enabled in TC Options.

---

## License

The mod and its tools (everything in this repo) are licensed under the [GNU General Public License v3.0](LICENSE). Original *Project: Toten Eisenritter* game data belongs to LY203 Productions / Wolf4SDL port authors and is not included in this repo.

## Credits

- **Project: Toten Eisenritter** (2005) — LY203 Productions (Wolf4SDL port by Officer-Michael John / OMJ), inspired by Wolf Skevos-Jones.
- **Wolf3D TC 3.0** — AFADoomer.
- **UZDoom** — the UZDoom team ([github.com/UZDoom/UZDoom](https://github.com/UZDoom/UZDoom)).
- **Wolfenstein 3D** — id Software.
