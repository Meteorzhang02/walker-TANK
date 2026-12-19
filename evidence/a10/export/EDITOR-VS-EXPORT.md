# Editor run vs exported build (2026-12-17)

Build: `build/walker-TANK.exe` + `build/walker-TANK.pck`, exported with `--export-release "Windows Desktop"`
from source revision 67162a9 with the Godot 4.7.2 Windows x86_64 templates. SHA-256 in `07-build-sha256.txt`.
Played by me on my own machine (Windows 11, i7-12700H, RTX 3060 Laptop GPU). Not tested on a second machine.

| What | Editor run (`--path .`) | Exported build | Same? |
|---|---|---|---|
| Window title | `walker-TANK (DEBUG)` | `walker-TANK` | differs, as expected for a release build |
| Start menu, focus, keyboard | works | works | same |
| Save location | `%APPDATA%/Godot/app_userdata/walker-TANK/save.json` | the same file | same: the build read my editor best (57.72 s) and wrote a new best, 46.32 s, at 17:38, after the 17:36 export |
| Hit flash shader (A5) | shown | shown | same |
| Brick materials (A5) | not in the game: only on the 3D walls of `scenes/asset_room_3d.tscn` | not shipped (that scene is excluded) | **corrected 19 Dec:** on 17 Dec I recorded them as shown in both; what I saw was the 2D brick cover sprites. The film-1 agent's fact check found it |
| Hit burst and damage smoke particles (A6) | shown | shown | same |
| Tank animation (A7) | shown | shown | same |
| Fire sound, music | play | play | same |
| Enemy FSM, respawn, pause, VICTORY | work | work | same |

What ships: 121 files in the pack (`03b-pack-listing-final.txt`); the first listing (147 files) shipped 8
development scenes, now excluded. The editor run loads them from the project folder; the build cannot.

Not checked: a second machine, a machine without a GPU, other screen sizes.
