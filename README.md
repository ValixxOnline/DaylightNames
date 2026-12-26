# Daylight Names

Abbreviated names, and names cut to 4, 10 or 15 characters.

![Daylight Names](Screenshots/banner.png)

The styles are added to Daylight UI's own Name style menus, and they are on the Names page. Nothing changes until a style is picked. A secret name stays whole. An NPC title stays on its own line.

![Names](Screenshots/settings.png)

## Requirements

- [Daylight UI](https://www.curseforge.com/wow/addons/daylightui)
- Optional: Daylight UI Unit Frames, Nameplates, Tooltip, and Info Panel, for the frames those addons draw

WoW: Forever, interface `16001`.

## Install

1. Install Daylight UI.
2. Copy the `DaylightNames` folder into `Interface/AddOns`.
3. Enable **Daylight Names** at the character select screen.
4. `/reload`.

`/dui` opens Daylight UI's options. From API 1.30, open **Names** in that addon's own section under Plugins. On API 1.29 it sits under **Valixx's**.

## Styles

| Style | What it does |
| --- | --- |
| Abbreviated | The last word stays. The words before it become initials. Illidan Stormrage becomes I. Stormrage. A one-word name stays whole. |
| 10 Characters | Keeps the first 10 characters of the full name. |
| 15 Characters | Keeps the first 15 characters of the full name. |
| 4 Characters | Keeps the first 4 characters of the full name. |

These sit next to Daylight's own styles. A pick on a unit frame, a tooltip, or the other rows below writes that frame's Name style.

## Nameplates

| Setting | What it does |
| --- | --- |
| Friendly | Friendly players. Until you pick one, this follows Nameplates > Name style. |
| NPC | Friendly NPCs. The title stays on its own line. Until you pick one, this follows Nameplates > Name style. |
| Enemy | Anyone you can attack, players and NPCs. Until you pick one, this follows Nameplates > Name style. |
| Shorten long names | Names longer than 16 letters keep their last word and turn the words before it into initials (V. Verwüstet), on every plate. This is Daylight UI's own switch: turning it off here turns it off there too. |

The reset arrow on Friendly, NPC, or Enemy clears that pick, and the row follows Nameplates > Name style again.

## Elsewhere

Tooltips, the threat meter, the character window, inspect, and loot rolls. Each row is that frame's Name style.

## Damage meter

**Damage meter names** covers the damage, healing, and death rows. Full name is the default and leaves them as they are. The threat meter uses the Elsewhere row, not this one.

## Slash

`/valixx` opens the welcome window: which of these plugins are installed, their versions, settings, and links. `/valixx news` opens What's new. The rest is in Daylight UI's options.

## Deutsch

Daylight Names ergänzt Daylight UIs Namensstil um Abbreviated und um Schnitte auf 4, 10 oder 15 Zeichen. Ein geheimer Name bleibt ganz. Der Titel eines NSC bleibt in seiner eigenen Zeile.

Ab API 1.30 liegen die Optionen in den Daylight-UI-Einstellungen unter **Names**, in der eigenen Sektion unter Plugins. Auf API 1.29 liegen sie unter **Valixx's**, Seite **Names**. Dieselben Stile stehen auch in den vorhandenen Name-style-Menüs. **Shorten long names** ist Daylights eigener Schalter: aus hier ist aus dort.

## License

All rights reserved.

Daylight UI is a separate addon and keeps its own license. This plugin does not ship its code or its media.
