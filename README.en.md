[Deutsch](README.md)

# Nethermost

A dark deck-building roguelike for the Steam Deck and Windows. The hewer Marthe Kolk, the charcoal burner Jost Aschenbrenner, the mine surveyor Hedwig Lot and the bird keeper Pirmin Zeisig go down into the Hollern mine. Below the last level there's one more, and below that another.

![Title screen of Nethermost](docs/titel.jpg)

## Download
The finished packages are under **[Releases](../../releases/latest)**:

| Device | Package |
|---|---|
| Steam Deck | `Nethermost-SteamDeck.tar.gz` |
| Windows with Snapdragon (ARM64) | `Nethermost-Windows-ARM64.zip` |
| Windows with Intel or AMD | `Nethermost-Windows-x64.zip` |

Unpack and start. After that, the game updates itself at the press of a button. The [manual](MANUAL.md) covers setup and controls, the [changelog](CHANGELOG.en.md) tells you what's new.

## What's in it
- A descent without end that gets harder with every level. After every guardian you decide: ride up or go deeper.
- Four areas with 70 enemies and guardians
- Four characters who play very differently, each with three veins that work together and four aspects with their own starting deck: Marthe (Cracks, Props, Dust), Jost (Embers, Kiln, Smoke), Hedwig (Measure, Sighting, Markers) and Pirmin (Flock, Birdcall, Cage)
- 398 cards, 154 relics, 56 potions and 61 finds
- A mine map with combats, chests, shrines, camps and a peddler
- Deep Pressure in 20 stages, a Daily Descent and seeds to share
- Experience, ranks and chests after every descent: 20 ranks per character unlock cards, relics and potions
- Lasting, gentle progress: the Lode, imprints, patina and trails
- A lamp room that is alive and grows with you: 14 keepsakes and the traces of your characters
- A painting of its own for each of the 16 aspects
- Separate music for each of the twelve guardians, and the deeper the level, the more out of tune the mountain sounds
- 16 legendary cards on which the character steps out of the frame
- Cards that explain their own terms, which you can turn off
- The Household of the mountain: four painted beings who tell you a piece of their story after every guardian
- A scribbled Shift Log to leaf through, with 60 drawings and many different hands
- Controller, keyboard, mouse and touch
- Six languages: German, English, Simplified Chinese, Russian, Spanish and Brazilian Portuguese

![Marthe, Jost, Hedwig and Pirmin in combat](docs/figuren.jpg)

![The 16 legendary cards](docs/legendaer.jpg)

The pictures show the German version.

## Building it yourself
Nethermost is written in GDScript with Godot 4.8. To play, just open the project in Godot and start it. `tools/export.sh` builds all packages, `tools/tests.sh` checks rules and controls. Adjust the paths to Godot in `tools/godot.sh` and to the export templates in `export_presets.cfg` to your own computer.

## Licenses
See [LIZENZEN.md](LIZENZEN.md) (in German).
