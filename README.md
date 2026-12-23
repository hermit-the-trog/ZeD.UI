# ZeD-GUI

ZeD-GUI, the ZeroDay Graphical User Interface, is a mod for Project Zomboid Build 42. It replaces the inventory, the character and loot windows, the HUD and the menus. In the fiction it runs on ZNIX, a made-up platform: a custom kernel built by a paranoid do-it-yourself doomsday prepper. The look borrows from Macintosh System 6 and 7, DOS and the Texas Instruments TI-99/4A. It works with a controller and with a mouse and keyboard.

## Where to get it

The mod is on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3848838351). The Workshop is the only place it is published, and the pinned Bug reports discussion on its page is where problems go. The mod id is `ZeD_UI`; the Workshop page describes what the mod does and how to start with it.

The item linked above is the stable release, and the one to use. [ZeD-GUI [UNSTABLE]](https://steamcommunity.com/sharedfiles/filedetails/?id=3824968485) is public too: it gets the next version first, and things in it can break. Its code is on the branch `bridges-12`, the stable release's on `main`. Every change in 1.0 is listed in [CHANGELOG_1.0.md](CHANGELOG_1.0.md), and each update's changes are in its change note on the Workshop.

## What is in this repository

- `42/` is the mod as the game loads it: Lua, pixel art, fonts, item scripts.
- `ZeDUI/` is the workshop around it: the tools that make the art and fonts, the test scripts and their reports, the Workshop texts and gallery, and the work queue (`ZeDUI/PUNCH_LIST.md`).
- `docs/` is everything written about the mod: one specification per system in `docs/specs/`, the map of every place the mod hooks the game and the glossary in `docs/reference/`, and the plans, handoffs and retired notes beside them. [docs/README.md](docs/README.md) says what each folder holds. These are written for the people building the mod and use the project's own shorthand.
- The documents at the root are the front door: this page, the build and translation guides, the add-on guide, the license, and the two files every working session reads first, `STATE.md` (what is true now) and `NEXT_SESSION_HANDOFF.md` (what to do next).

## For maintainers

[DEVELOPING.md](DEVELOPING.md) says what the project needs, how a change is checked in the game and how a build goes to the Workshop. Start with [STATE.md](STATE.md) and [docs/reference/HOOK_MAP.md](docs/reference/HOOK_MAP.md).

## Translating

[TRANSLATING.md](TRANSLATING.md) says which two files to translate, the length limits, how to check the result in the game and how to publish it.

## Add-ons

Add-ons are separate mods that require ZeD-GUI. [docs/ADDON_API.md](docs/ADDON_API.md) lists the plug-in points ZeD-GUI keeps stable for them (an Equip tab section, a Journal page, a controller wheel slice, item card marks, right-click rows, options in ZeD setup and more), with ZeD-GUI: Loadouts ([its repository](https://github.com/hermit-the-trog/ZeD-Loadouts)) as the worked example. ZeD-GUI: Multi-Slot ([its repository](https://github.com/hermit-the-trog/ZeD-MultiSlot)) uses the inventory layout hooks. [ZeD-GUI: Quick Loot](https://steamcommunity.com/sharedfiles/filedetails/?id=3852772195) opens a small list of a container's things beside the character. [ZeD-GUI: Casualties Undead](https://steamcommunity.com/sharedfiles/filedetails/?id=3853741437) redraws the medical minigames of the Casualties Undead mod in ZeD-GUI's look and lets you play them on a controller. [WATCH_ADDON_GUIDE.md](WATCH_ADDON_GUIDE.md) shows how a mod adds watches on the same controls.

ZeD-GUI adds support for other mods in regular updates, one mod at a time. An add-on can do it too, if ZeD-GUI doesn't work well with a mod you play: [Supporting another mod](docs/ADDON_API.md#supporting-another-mod) shows how, with ZeD-GUI's own support files as examples.

## License

Source-available, not open source. Read the code, learn from it, build add-ons for it and send changes back; do not re-upload or repost the mod anywhere. The [LICENSE](LICENSE) file has the terms, and says what happens if the project is ever abandoned: a named successor takes over, or it passes to everyone under the GPL.

## Credits

Made by Hermit the Trog. The fonts are Fira Sans Condensed and Fira Mono, and Noto Sans SC for simplified Chinese, under the SIL Open Font License. The pixel art is the mod's own. Project Zomboid is made by The Indie Stone; ZeD-GUI is a fan-made mod and is not affiliated with The Indie Stone, Apple or Microsoft.
