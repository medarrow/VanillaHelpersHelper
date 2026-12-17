# VanillaHelpersHelper

A window and slash commands for [VanillaHelpers](https://github.com/isfir/VanillaHelpers) in the WoW 1.12 client. With it you can morph your character into any race, change the look of your mount and gear, and use VanillaHelpers' remap, minimap blip and file functions without writing Lua. It also adds a **true Orb of Deception**: the real Orb shows you as a member of the other faction in your own gear, instead of as a preset NPC.

Open it with `/vhh`.

## Requirements

| Need | Provided by |
|---|---|
| Morphs, remaps, blips, files (required) | [VanillaHelpers](https://github.com/isfir/VanillaHelpers) `VanillaHelpers.dll` |
| Correct skin, hair and heads after a race morph, and `/vhh look` (optional) | [TrueMorph](https://github.com/medarrow/TrueMorph) `TrueMorph.dll` |
| True Orb noticing the Orb wearing off when another morph is saved (optional) | [SuperWoW](https://github.com/balakethelock/SuperWoW) (spell IDs from `UnitBuff`) |

Without [TrueMorph](https://github.com/medarrow/TrueMorph), a race morph keeps your real race's skin, face and hair numbers. The new race may not have those, so the morph can come out with wrong skin, no hair, or no head on goblins.

The addon is plain Lua 5.0 and runs on the stock 1.12 API apart from the DLL functions above. It doesn't need ClassicAPI.

## Installation

1. Install VanillaHelpers (and [TrueMorph](https://github.com/medarrow/TrueMorph/releases/latest) if you want it): put the DLL next to `WoW.exe`, add it to `dlls.txt`, and restart the game.
2. Copy the `VanillaHelpersHelper` folder into `Interface\AddOns\`. The result should be `Interface\AddOns\VanillaHelpersHelper\VanillaHelpersHelper.toc`.
3. Restart the game, or log out to the character screen, so the client sees the new addon folder.

## The window

- **Morph:** Player or Target. Target morphs only work on friendly players and aren't saved.
- **Race:** ten buttons, Alliance on the left and Horde on the right, including Turtle WoW's High Elf and Goblin. **Male** and **Female** pick the sex the race buttons use; click again to go back to the character's own.
- **Own form:** your real race and look, with illusions, transformations and shapeshift forms removed.
- **Fake Orb:** a random race of the other faction, in your own gear, until you reset it.
- **Reset look:** back to what the server sends.
- **Display ID / Mount ID:** any creature or mount display ID.
- **Item:** pick a slot, then show any item ID in it (**Apply**), show nothing (**Hide**), or show what you really wear (**Real**). Shift-click an item in your bags while the item box has focus to fill in its ID.
- **True Orb of Deception:** see below.
- **Keep my morph after a relog or /reload:** VanillaHelpers forgets its morphs when the UI reloads. With this on, the addon puts your race, mount and item morphs back.
- **Reset all:** look, mount and every item slot.

The line under the title shows the unit's current display ID, native display ID and mount display ID.

## True Orb of Deception

The real [Orb of Deception](https://database.ravencraft.io/item/1973) (spell 16739) turns you into one of 16 preset NPCs of the other faction, in their clothes. With **True Orb** on, the addon reads which race and sex the Orb picked and shows you as a real character of that race, in your own gear. When the Orb wears off, you go back to your normal look, or to your saved morph.

## Slash commands

An optional unit token at the end picks who to morph; the default is `player`.

| Command | What it does |
|---|---|
| `/vhh` | Opens the window. |
| `/vhh race <race> [male\|female] [unit]` | Human, Dwarf, NightElf, Gnome, HighElf, Orc, Undead, Tauren, Troll, Goblin. Short forms such as `ne`, `he`, `ud` work. |
| `/vhh orb [unit]` | Fake Orb: a random race of the other faction. |
| `/vhh trueorb on\|off` | The real Orb shows a real character of its race. |
| `/vhh display <id\|native\|reset> [unit]` | `native` is your own form, with no illusion or transformation. |
| `/vhh mount <id\|reset> [unit]` | Mount display ID. |
| `/vhh item <slot> <itemID\|link\|hide\|reset> [unit]` | Slot is 1-19 or a name: head, shoulder, chest, mainhand, and so on. |
| `/vhh look [skin face hairstyle haircolor facialhair] [unit]` | With [TrueMorph](https://github.com/medarrow/TrueMorph): an exact look after a race morph. `-` keeps that value, no numbers clears the look, `?` lists how many of each the race has. |
| `/vhh reset [unit]` | Display, mount, items and look. |
| `/vhh info [unit]` | Display, native and mount display IDs. |
| `/vhh keep on\|off` | Put your morph back after a relog or `/reload`. |
| `/vhh remap display <old[,old2...]> <new\|reset>` | Show every player using one display as another. |
| `/vhh remap mount <old[,old2...]> <new\|reset>` | The same for mounts. |
| `/vhh remap item <slot> <old[,old2...]> <new\|reset>` | The same for an item in a slot. |
| `/vhh itemdisplay <itemID\|link>` | The item's display ID. |
| `/vhh blip <unit> <texture\|reset> [scale]` | A custom minimap icon for a unit. |
| `/vhh typeblip <type> <texture\|reset> [scale]` | A custom minimap icon for a kind of NPC or object: auctioneer, banker, flightmaster, innkeeper, repair, trainer, vendor, summoningunit, summoningobject, brainwashing, mailbox. |
| `/vhh write <file> <text>`, `/vhh append <file> <text>`, `/vhh read <file>` | Files in the game's `VanillaHelpersData` folder. |
| `/vhh help` | The command list in game. |

## Limitations

- Morphs only change what your own client shows. Everyone else still sees your real character, or the Orb's NPC.
- VanillaHelpers can only morph friendly players, not NPCs.
- Without TrueMorph, your appearance choices may not exist for the race you morph into (see Requirements).
- True Orb hasn't been tested with the real Orb yet. The race morphs it relies on have been.

## License

[MIT](LICENSE).
