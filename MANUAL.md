[Deutsch](ANLEITUNG.md)

# Nethermost: Manual

## Starting on the Steam Deck
1. Switch to **Desktop Mode** and download `Nethermost-SteamDeck.tar.gz` from the [download page](https://github.com/roteweste-cloud/Nethermost/releases/latest).
2. Put the archive where the game should stay, for example in your own games folder. Right-click → **Extract here**. This creates a folder called `Nethermost`.
3. In Steam, choose **Games → Add a Non-Steam Game to My Library → Browse** and pick `Nethermost/Nethermost.x86_64`. If Steam doesn't see the file, set the file filter to **All Files**.
4. Go back to Gaming Mode. Choose **Gamepad** as the controller template. The touchscreen works like a mouse.

## Starting on Windows
1. Download the right package: `Nethermost-Windows-ARM64.zip` for computers with a Snapdragon processor, `Nethermost-Windows-x64.zip` for computers with Intel or AMD. You can check yours under **Settings → System → About → System type**.
2. Right-click the ZIP file → **Extract All**. `Nethermost.exe` and `Nethermost.pck` must sit next to each other.
3. Start `Nethermost.exe`. The game is not signed, so Windows may warn you the first time: **More info → Run anyway**.

The game starts in fullscreen. You can turn that off in the settings.

## Language
The game starts in the language of your device, or in English if it doesn't know it. To change it, click the flag on the title screen or go to the settings. You can choose between German, English, Simplified Chinese, Russian, Spanish and Brazilian Portuguese.

## Updating
At startup, the game asks GitHub for the latest version. If there is one, the title screen says **“Update to …”**. Choose **Update now**: The game downloads the package, checks it, restarts and shows you what has changed. Your save is kept.

You can turn off the check under **What's New → Check at startup**. Only the request to GitHub is sent, no game data.

## Controls
| Steam Deck | Keyboard | Mouse and finger | Effect |
|---|---|---|---|
| D-pad, left stick | Arrow keys, WASD | point | Select |
| A | Enter, Space | click or drag | Pick up a card, play it, confirm |
| B | Esc | right-click | Put back, go back |
| X | X | right-click the card | Put the card in your Breast Pocket |
| | 1 to 0 | | Pick up the first to tenth card |
| Hold R2 | E | “End Turn” button | End your turn |
| Y | F | sign next to the lamp | Your character's own power: raise or lower Marthe's Stone Arm, take or put down Jost's poker, prove the mountain wrong with Hedwig's plumb bob, catch someone in Pirmin's cage |
| Y | F | magnifying glass on the card | Outside of fights and wherever you pick cards: see the card up close |
| L2 | T | click the potion | Drink or throw a potion in combat |
| Up | Up | point | Look around in combat: enemies, relics, your character |
| L1 / R1 | Q / R | click the pile | Draw pile and discard pile, on the way your deck and pack. While moving Pirmin's birds: switch between birds |
| L3 | V | wing next to the lamp | Move Pirmin's birds directly (X or Shift+click sends multiple birds at once) |
| ☰ | F1 | button at the top right | Pause and settings |

## How it works
- **Combat:** Cards cost Light. The sign above each enemy shows what it does next. Block lasts until your next turn.
- **The characters:** Marthe and Jost are meant for starting out. Hedwig and Pirmin ask more of you and can do more in return. All of them play very differently. Jost joins once you've defeated the first guardian, Hedwig from level 3 on or after three defeated guardians in all, Pirmin from level 4 on or after six. In the Trial Shift you can take any of them right away. Everyone shares the ore, the relics and the lamp room.
- **Who's going down?** Before every descent, all four take a break on the hoist platform. At first, nobody is chosen. Point at someone and they step into the light, and next to them you can read how they play and what their three abilities do. One press selects, the second confirms. L1 and R1 take you through all four. For locked characters you see what's still missing, and you can try them in the Trial Shift.
- **Marthe's Stone Arm:** Once per combat it stops an enemy's next hit, no matter how heavy. You can change your mind until the end of your turn. After that there's one more *Stone* in the arm, five at most, and it stays for the whole descent: for each Stone, every attack deals 1 more damage and healing is reduced by 10%. With five Stones, the arm can't stop anything anymore. At camp you can chip one off.
- **Jost is patient:** He doesn't discard his hand at the end of his turn and draws only 3 cards instead. Whatever he leaves waiting gets hotter: it's *smoldering*, then *glowing*, then *white-hot*. Each stage makes the card 30% stronger. Leave a white-hot card waiting for one more turn and it burns for this combat. The card warns you first.
- **Kiln:** Three places on the stage. Whatever Jost puts in comes back after two turns, white-hot and free.
- **Smoke:** What burns turns into Smoke, and each Smoke takes 1 damage off every hit. After the enemies' turn, only half of it is left. From 8 Smoke on, you can no longer see what the enemies are up to.
- **Into the Fire:** Once per combat, Jost throws a card from his hand into the fire. It takes effect at once, free, white-hot and twice, and is then gone for the whole descent. Each *Brand* means that one card in your first hand is already glowing, and costs 3 maximum health, five Brands at most. At camp you can let one heal.
- **Hedwig does the math:** She has no Light. Her cards carry numbers, and every turn has a *Quota* between 10 and 14. The next one is already shown. She can play as long as the sum fits. If it comes out exactly, that's *Spot On*, and the last card takes effect twice. Cards that would land right now have a golden number. Hovering a card shows the remaining Quota right above the dial and highlights matching follow-up cards (bright gold for direct partners, soft blue for longer combinations). For cards that belong to everyone, 1 Light equals 4 Measure.
- **Sighting:** Hedwig looks at the next cards and puts them in order herself. They then hang face up on the line at the top left.
- **Markers:** A hit on a marked enemy strikes every marked enemy once more, for 20% per Marker, five at most.
- **The Mountain Is Wrong:** Once per combat, the Quota becomes exactly what has already been played, so you're Spot On right away. Each *Deviation* makes the Quota vary by 1 more, but in return every Spot On deals 2 damage to all enemies, five Deviations at most. At camp you can measure one again.
- **Pirmin's birds:** He comes with three small ones. Each has *Strength*, 1 at first, and its place decides what it does with it: On an *enemy*, it pecks at the end of the turn and makes each of this enemy's hits 1 weaker. On *Pirmin*, it gives Block at the end of the turn. On a *card in hand*, it makes sure the card stays there and gets stronger by twice its Strength. In the *cage* it does nothing but grows by 1 every turn, and when you take one out, they all come along.
- **Flights:** You may move one bird each turn. The number is on the wing next to the lamp. *Birdcall* gives you more. Press V, L3, or click the wing to jump straight to target selection with your strongest bird (L1/R1 or Q/R cycles birds, A/click moves one and chains on the same target while flights remain, X or Shift+click sends as many birds at once to the same spot as flights allow). You can toggle *Birds direct* and *Chain flight* in Settings, or drag individual birds with the mouse as before.
- **Shut the Cage:** Once per combat, an enemy with 25% health or less fits into the cage, though guardians don't. Prisoners stay for the whole descent, three at most, and strike at the end of every turn. But they take up the birds' room, and each one eats 2 health at the start of every combat.
- **Light:** The glow of your character is your Light. The less is left, the darker the stage. Numbers and cards stay bright, and you can turn it off under Settings → *Stage light*.
- **Trial Shift:** A short descent over two levels, found at the shaft and with every locked character. You're sure to meet all six enemies with their own rule there.
- **Veins:** Every character has three. Marthe's *Cracks* build up on an enemy and are released when it shatters, her *Props* absorb damage and slowly splinter, her *Dust* is in the way until you ignite it. Jost's veins are called *Embers*, *Kiln* and *Smoke*, Hedwig's *Measure*, *Sighting* and *Markers*, Pirmin's *Flock*, *Birdcall* and *Cage*. Many cards combine two of them.
- **Rarity:** Cards are common (no cracks), uncommon (light silver cracks), rare (branching gold cracks), or legendary (shattered frame). You find *legendary* cards after every guardian and sometimes after a Bruiser, nowhere else.
- **Choosing:** Some cards let you choose in the middle of combat. L1 (keyboard: Q) lets you look at the stage while you do. What you've played in a turn comes back next turn at the earliest.
- **Curses** stay in your deck until you get rid of them at the peddler's, at camp or at the shrine.
- **Potions** hang from your belt, with three slots to begin with. They cost no Light and take effect at once, each only once. If your belt is full, you may swap. In your pack you can pour a potion out.
- **At the shaft** you choose an aspect before every descent, which is your starting deck. Once you reach level 3, *Deep Pressure* opens up bit by bit: harder, but with more ore. The *Daily Descent* is the same for everyone and leaves out your upgrades. The same *seed* gives you the same mountain.
- **The Household:** After every guardian, one of the mountain's servants comes and tells a story, one chapter further each time. Continue takes you to the next sentence, Skip straight to the choice. Chapters you've heard are in the Shift Log.
- **Heartpieces:** After every guardian you see three of them. Taking one means going deeper. Each gives a lot and takes something, and you can also go on without one.
- **Bruisers** are the heavy enemies on the map, far more dangerous than a normal combat. Don't go in wounded. Below half their health they become enraged and do new things. Each gives a relic. If you already have them all, you get double ore and a sharpened card instead.
- **The peddler** has 14 things: five cards for your character, two cards for everyone, three relics and three potions, and you can also get rid of a card. One card is half price.
- **Ride up or go deeper:** After every guardian you ride up and keep all your ore, or you go deeper. If you fall, you keep 60%.
- **The Shift Log** is in the lamp room. Turn the pages with L1/R1, the arrow keys, the mouse wheel or a click on the edge of the page. On the right there are bookmarks for every area. If the handwriting is too much trouble, switch to print in the menu.
- **Lamp room:** Ore opens up the Lode. Cards you play often get an imprint, relics you carry often a patina. Both help, but gently. You can also extend the lamp room itself for ore.
- **End of shift:** After every descent, the accounts are settled. Combats, Bruisers, guardians, records and trails give *experience* to the character you were down there with. When the vein is full, their *rank* goes up, and a chest opens with new cards, relics or potions. Every character has their own rank. Turn the cards over one by one or all at once. One press speeds things up, the next jumps ahead, and holding it down skips everything.
- **Trails** are small goals. They give experience and unlock special things: characters, aspects, finds and keystones. That happens right away. You collect completed ones at the cabinet in the lamp room, and once you have enough, a *keepsake* moves into the lamp room. Each compartment has a small and a large one, 14 in all. L1/R1 or a click takes you to another compartment.
- **The collection** tells you, for everything still missing, which rank brings it.
- **Explain cards:** Next to every selected card you can read what its terms mean. You can turn that off in the settings.
- **Saving** happens by itself after every step, even in the middle of combat.

## Save file
On the Steam Deck it's in `~/.local/share/godot/app_userdata/Nethermost`, on Windows in `%APPDATA%\Godot\app_userdata\Nethermost`. The file is called `stand.dat`, and the previous version is always next to it as `stand.dat.alt`. To start over completely, go to the settings and choose **Reset progress**.
