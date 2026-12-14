# History

Older release notes for [Dejunk](https://github.com/moody/Dejunk). See [CHANGELOG.md](CHANGELOG.md) for the current and most recent release.

## [3.6.0] - 2026-12-06

### Added

- Added a `Log` screen to the main window, opened with `/dejunk log`. It lists what Dejunk sold or destroyed this session, newest first, with the reason each item was junk, how long ago it happened, and its value. Items that failed to sell or destroy, or that may not have, are listed too, in grey. Tabs show all entries, only selling, or only destroying, and a line under the list totals the items sold, the profit, and the items destroyed. The log is cleared when the game reloads.
- Added an `Expendable Items` frame that lists the bag items you could destroy to make room, cheapest stack first, so you can free a slot in a few clicks. Only items in your regular bags are listed, not the reagent bag or specialty bags such as a quiver. Items Dejunk considers junk for destroying are always listed, with a black and white icon, and items excluded from destroying never are. Other items are listed only if their type (`Equipment`, `Trade Goods`, `Consumables`, or `Other`) and quality are selected in the frame's options. A `Free Slots` heading shows how many free slots your regular bags have, and each item has an Exclude and a Destroy button.
- Added an `Auto Show` choice for the Expendable Items frame: `Never`, `Loot: Bags Full`, `Loot: Always`, or `Error: Inventory Full`. `Loot: Bags Full` shows it when your bags are full while the loot window is open, and is the default. `Loot: Always` shows it whenever the loot window opens. `Error: Inventory Full` shows it when the game says your inventory is full. The two `Loot` choices hide it when the loot window closes, and `Never` and `Error: Inventory Full` leave it for you to close.
- Added `/dejunk expendable` and a `Toggle Expendable Items Frame` keybinding.

### Changed

- The Junk Items, Lootable Items, and Expendable Items frames show a stack's count on the item's icon, instead of after its link.
- Every Dejunk window/frame now shows the Dejunk icon beside its title, not just the main window.
- The footers of the `Keybindings`, `Log`, and `Profile Options` screens are now bars like the main window's footer.
- The `Lootable Items` frame can now be opened by hand when there are no lootable items, and shows a message that there are none. `Auto Lootable Frame` still opens it only when there are lootable items, and closes only a frame it opened.
- The `New Profile` popup now starts with your character's name and realm (only the name on WoW Forever) as the profile name.
- The tooltips of the minimap icon and the merchant button show a `Junk Items` line with the junk item counts and their total sell value, instead of the counts beside the title.

### Fixed

- Fixed bag item icons being missing or in the wrong bag with ElvUI on WoW Forever.
- Fixed caged battle pets being offered for destroying on Mists of Pandaria Classic.

## [3.5.1] - 2026-11-04

### Fixed

- Fixed a character's profile sometimes resetting to `Default` on WoW Forever. A character is now identified by its full name alone, and existing profile assignments are kept.

## [3.5.0] - 2026-11-04

### Added

- Added a `Profiles` screen to the main window for creating, duplicating, activating, renaming, resetting, and deleting profiles. Each profile shows whether `Auto Sell` is on and the size of its `Inclusions` and `Exclusions` lists, and its tooltip lists the characters that use it.
- Added the junk item counts and the lootable item count to the footer of the main window. Clicking either toggles its frame, and clicking the active profile opens the `Profiles` screen.
- Added the number of sellable and destroyable junk items to the minimap icon tooltip.
- Added a gear button to the title bar of the Junk Items frame that toggles the main window on `Profile Options`.
- Added a `Detail` choice to `Chat Messages` in `Global Options`. `Reduced` prints only the main messages, such as the number of items sold and the profit after selling, and `Verbose` also prints details, such as each item sold. New installs start on `Reduced`, and an existing setting is kept as `Verbose`.
- Added `Exclude Quest Items` to `Profile Options`, on by default. Items that the game classifies as quest items are never considered junk, unless they are on an Inclusions list.
- Added sell, destroy, and exclude buttons to each item in the Junk Items frame. Exclude adds the item to an Exclusions list, or the global one while holding Shift. Sell and destroy work on any listed item, even one that is junk only for the other action, and are dimmed while the item cannot be sold or destroyed. Their tooltips show whether the item is being sold or destroyed, and why.

### Changed

- `/dejunk profiles` and the profiles button in the game's Dejunk settings now toggle the `Profiles` screen: they open the main window on it, switch to it if the window is on another screen, and close the window if it is already on it.
- The Junk Items frame, the Lootable Items frame, and the lists now show items as cards with a strip in the item's quality color.
- An item that is locked, such as one on the cursor or in a trade, now stays in the Junk Items frame, dimmed, with `Item is locked` in place of its price, and keeps its bag icon and tooltip reason, instead of dropping out until it unlocks.
- Each list now has a single keybinding that adds or removes the item shown in the game tooltip, replacing its separate add and remove keybindings. Your saved key is kept: the `Add to` key if you set one, otherwise the `Remove from` key.
- The profit message after selling now also shows the number of items sold, on one line: `Items sold: 7 | Profit: 96g 98s 5c`.
- Poor-quality quest items are no longer junk by default, since `Exclude Quest Items` is on in every profile. Turn it off to treat them like other items.
- The search box on the `Lists` screen now has the search icon at its left, and a clear button that shows only while it has text.
- While Alt is held, the tooltips of the merchant button and the minimap icon now say when there is no junk item to destroy, and a left-click on the minimap icon no longer opens the main window.
- Clicking an item in the Junk Items frame no longer sells, excludes, or destroys it. Use the buttons on the item instead.
- The Junk Items frame title now shows how many junk items can be sold and destroyed, like the merchant button, in place of the total.
- An item you can still refund now shows as junk like any other. Selling skips it, since the game does not let an addon sell it; its tooltip says why. Destroying it works.

### Fixed

- Fixed Auto Sell and the sell buttons stopping after a small first batch when the bags had not finished loading. Selling now waits for the bags to settle and continues until no sellable junk is left.

### Removed

- Removed the Profiles Frame and the gear button in the main window's footer that opened it.

## [3.4.1] - 2026-10-13

### Changed

- Updated the Retail interface version for patch 12.1.5.

## [3.4.0] - 2026-10-11

### Added

- Added a `Keybindings` page to the main window. Click a button, then press a key, a mouse button, or the mouse wheel to bind it, or right-click a button to unbind it. A key set here takes priority over the game's own binding for it, and a note names the game binding it covers. Keybindings cannot be changed in combat.

### Changed

- `DejunkApi:IsJunk()` now reuses its results until the bags, the options, or the equipment sets change, and refreshes the equipment sets at most once per frame. This is an attempt to reduce the CPU spike when opening the bank or Warband bank with Baganator enabled ([#280](https://github.com/moody/Dejunk/issues/280)).

### Fixed

- Fixed the game freezing on WoW Forever with gamepad support enabled after opening and closing the game's Keybindings page with Dejunk enabled.

### Removed

- Removed Dejunk's section from the game's Keybindings page. Keys bound there are lost, so set them again on the new `Keybindings` page.
- Removed the keyboard button from the main window's title bar, which opened the game's Keybindings page.

## [3.3.1] - 2026-10-09

### Changed

- New profiles start `Include Below Price`, `Include Below Item Level`, and `Include By Equipment Type` with only `Poor` quality checked, instead of every quality. Existing profiles are not changed.

## [3.3.0] - 2026-10-08

### Added

- Added `Exclude Above Price` and `Include Below Price`, which compare the price of an item's whole stack with a set value. Each applies to selling, destroying, or both: `Include Below Price` starts on selling and `Exclude Above Price` on destroying. Items with no vendor price are never affected. Like `Exclude Above Item Level`, `Exclude Above Price` takes priority over Inclusions lists.
- Added `Include By Equipment Type` and `Exclude By Equipment Type`, which apply to equipment of the selected armor and weapon types and qualities, with the types shown as columns of checkboxes. Cloaks never match.
- Added an `Applies To` setting to all other `Include` and `Exclude` options, so each can apply to selling, destroying, or both. They start on both, which is how they worked before, and your saved settings are kept.
- Added a `Size` setting to `Bag Item Icons`: `Small` (the default) or `Large`, which covers the whole slot as it did before 3.2.0.

### Changed

- The main window now has a sidebar for switching between your lists, `Global Options`, and `Profile Options`. Each options page gets the whole window instead of sharing it with your lists.
- The options pages are split into groups: `General`, `Include`, and `Exclude` on `Profile Options`, and `Safety`, `Interface`, and `Bags` on `Global Options`.
- The lists search box now sits at the top of the lists, always visible, instead of opening in the title bar.
- Each option shows a short description under its name, and clicking anywhere on an option turns it on or off.
- Options with extra settings, such as an item level or item qualities, show them right under the option, faded while the option is off.
- Item quality checkboxes are labeled with each quality's name.
- Item tooltips show separate `Selling` or `Not Selling` and `Destroying` or `Not Destroying` verdicts, each with its reason, instead of one verdict. An item that cannot be sold or destroyed says so.
- Item levels are typed straight into the option and saved as you type, instead of right-clicking the option to open a popup.
- Options that don't apply to generic, cosmetic, or fishing pole items are marked with an asterisk, explained by a note at the bottom of the page.
- `Toggle Options Frame` is now `Toggle Main Window` in the key bindings, the minimap icon tooltip, the AddOns settings page, and `/dejunk help`. Existing key bindings are kept.
- Item quality names and the `Alt`, `Ctrl`, and `Shift` key names now come from the game, so they match its language.

### Fixed

- `Bag Item Icons` did not appear in the default bags on WoW Forever.
- Items in the reagent bag were not scanned on WoW Forever, so junk in a bag in the reagent slot was never found.
- On WoW Forever, characters with the same first name and different last names shared a profile assignment, because only the first name was used. Affected characters may need their profile selected again.
- Left-clicking an item in the junk frame tried to sell it even when it cannot be sold.
- Opening Dejunk from the addon compartment menu caused a forbidden action error and could freeze the game on WoW Forever with gamepad support enabled.

### Known Issues

- On WoW Forever with gamepad support enabled, Dejunk's key bindings taint the game's Key Bindings screen, which can crash the game.

### Removed

- Removed `Include Unsuitable Equipment` in favor of `Include By Equipment Type`.

## [3.2.0] - 2026-09-27

### Added

- Added `Auto Lootables Frame`, a global option that shows the Lootable Items frame automatically when you have items to loot, and closes it once you don't.
- Manually opening the Lootable Items frame with nothing to loot now prints a message instead of showing an empty frame.

### Changed

- `Bag Item Icons` now overlays a small icon in the item's top-left corner instead of covering the whole slot, with a lighter background behind it.
- `Auto Junk Frame` now reacts to whether you actually have junk while at a merchant, instead of just opening when the merchant window opens and closing when it closes. It opens as soon as you have junk, even if that's not until partway through the visit (a list or setting change can turn bag items into junk, buying an item back can too), and closes itself once you no longer have any. Closing it yourself keeps it closed for the rest of that visit; leaving the merchant always closes it.

## [3.1.0] - 2026-09-23

### Added

- A way to reset any profile to its default settings: Shift+Right-click it in the Profiles Frame.

### Changed

- The `Default` profile now behaves like any other profile: it saves your changes directly instead of always creating a new one, and it's used automatically by any character with no profile assigned, or whose assigned profile was deleted. It still cannot be renamed or deleted.

### Fixed

- The merchant button's label could get stuck showing "..." instead of its full text.

### Removed

- The one-time migration that converted lists from Dejunk 2.x's old SavedVariables shape. Updating directly from a 2.x version no longer carries your lists over automatically.

## [3.0.0] - 2026-09-22

### Breaking

- Updating from 2.x carries over your item lists but not your options. Every option starts at its default, so check options such as `Auto Sell`, `Auto Repair`, and `Safe Sell` after updating.
- Removed the `Character Specific Settings` option. The options it controlled are now always part of the active profile:
  1. `Auto Repair`
  2. `Auto Sell`
  3. `Exclude Equipment Sets`
  4. `Exclude Unbound Equipment`
  5. `Exclude Warband Equipment`
  6. `Include Artifact Relics`
  7. `Include Below Item Level`
  8. `Include By Quality`
  9. `Include Unsuitable Equipment`

  If you had `Character Specific Settings` disabled and relied on a shared global value for any of these, set that option again on each character.

- `Safe Mode` is renamed to `Safe Sell`.
- `Auto Junk Frame` and `Safe Sell` are now `Global` options instead of `Profile` options, so they apply to every character rather than only the active profile.
- On the `Minimap Icon`, Left-Click now toggles the options frame (previously the junk frame) and Right-Click now toggles the junk frame (previously the options frame). Shift+Left-Click no longer starts selling.
- On the `Merchant Button`, Right-Click now toggles the junk frame (previously the options frame). Shift+Left-Click no longer toggles the junk frame, since Right-Click already does.
- `/dejunk loot` and its keybind now open a `Lootable Items` frame instead of immediately attempting to open every lootable item. Click an item in the frame to attempt to open it; a loot window may prompt for confirmation depending on your own auto-loot setting. Each item also has a button to ignore every item sharing its ID for the remainder of the session.
- Removed the `/dejunk keybinds` and `/dejunk transport` chat commands. Key bindings are still reachable from the keybinds button in the main window's title bar, and each list frame still has its own button for opening the Import/Export frame.

### Added

- Profiles. Each character has a profile holding its `Inclusions (Profile)` list, its `Exclusions (Profile)` list, and its own copy of the `Profile` options. Every character starts on the `Default` profile. The first time you change a profile option or add an item to a profile list, Dejunk creates a profile for that character and switches to it. The active profile's name is printed to chat whenever it changes.
- A `Profiles` frame for managing profiles directly, opened via the gear icon in the main window's footer (which also shows the active profile's name). Profiles can be created, switched, renamed, and deleted from this frame. The `Default` profile cannot be renamed or deleted, and deleting the active profile switches back to `Default`.
- The `/dejunk profiles` chat command, for opening the `Profiles` frame directly.
- `Safe Destroy`, a `Global` option that shows a confirmation popup with the item's price before destroying it.
- `Exclude Above Item Level`, a `Profile` option that excludes equipment above a set item level, even if it's on an Inclusions list.

### Changed

- The `Inclusions (Character)` and `Exclusions (Character)` lists are now named `Inclusions (Profile)` and `Exclusions (Profile)`. Existing lists carry over automatically.
- The options window is split into `Options (Profile)` and `Options (Global)` sections.

### Fixed

- Fixed excessive memory usage at merchants when your bags contain refundable items.
- Fixed junk filter checks occasionally evaluating the wrong item for a moment after swapping items between bag slots.
- Fixed "added to list" sometimes printing for an item that was actually rejected (not sellable or destroyable), including during silent bulk imports.
- Fixed an item sometimes being removed from its opposite list even when adding it to the new list failed.

## [2.1.1] - 2026-07-10

- Version updates

## [2.1.0] - 2026-04-21

### Added

- Support for all locales

### Changed

- Minimized the Transport Frame's title

## [2.0.13] - 2026-03-01

- Version updates

## [2.0.12] - 2026-01-24

- Version updates

## [2.0.11] - 2026-01-17

- Add support for Burning Crusade Anniversary

## [2.0.10] - 2025-12-30

- Version updates

## [2.0.9] - 2025-11-05

### Fixed

- Junk icons not appearing with Bagnon ([#250](https://github.com/moody/Dejunk/issues/250))

## [2.0.8] - 2025-08-06

### Fixed

- Error when selling tradable items in Retail ([#248](https://github.com/moody/Dejunk/issues/248))

## [2.0.7] - 2025-08-05

### Fixed

- Resolved errors with popup code for 11.2.0

## [2.0.6] - 2025-08-02

- Updated suitable items table for MoP Classic

## [2.0.5] - 2025-07-08

- Version updates

## [2.0.4] - 2025-03-01

### Changed

- Updated the Merchant Button to be attached to the merchant frame ([#236](https://github.com/moody/Dejunk/issues/236))

## [2.0.3] - 2024-12-24

### Fixed

- Addon out of date errors

## [2.0.2] - 2024-10-03

### Fixed

- Minimap icon compatibility with HidingBar ([#232](https://github.com/moody/Dejunk/issues/232))

## [2.0.1] - 2024-10-01

### Changed

- Updated item buttons on the Junk Frame to destroy the item using `Alt + Right-Click`
- Updated the Merchant Button to perform the `Destroy Next Item` action using `Alt + Right-Click`
- Updated the Minimap Icon to perform the `Destroy Next Item` action using `Alt + Right-Click` (was `Shift + Left-Click`)
- Updated tooltips for the Merchant Button and Minimap Icon to display the next destroyable junk item while holding `Alt`

## [2.0.0] - 2024-09-28

### Added

- Addon compartment support for retail
- Option: `Exclude Warband Equipment` for retail
- Option: `Include By Quality` with check boxes for item qualities

### Removed

- Option: `Include Poor Items` in favor of `Include By Quality`

### Changed

- Merchant Button is now draggable
- Left-Click on Merchant Button initiates selling
- Right-Click on Merchant Button toggles the Options Frame
- Shift + Left-Click on Merchant Button toggles the Junk Frame
- Positions of draggable frames are now saved globally
- Shift + Right-Click on a draggable frame will reset its position
- Items listed in the Junk Frame no longer have a price displayed when they have no value
- Opening the Transport Frame now automatically exports the associated list
- Right-Clicking the `Include Below Item Level` option is now required to change the value
- Option: `Exclude Unbound Equipment` to have additional check boxes for item quality
- Option: `Include Below Item Level` to apply to equipment regardless of bound status, as well as to have additional check boxes for item quality
- Option: `Include Unsuitable Equipment` to apply to equipment regardless of bound status, as well as to have additional check boxes for item quality

### Fixed

- Resolved a bug which caused refundable junk items to not be ignored

## [1.10.8] - 2024-08-21

### Fixed

- Fixed a bug that would sometimes prevent the bag items cache from updating (hopefully)

## [1.10.7] - 2024-08-21

### Fixed

- Performance issues when loading large lists ([#222](https://github.com/moody/Dejunk/issues/222))
- Attempted to fix an unknown issue with the bag cache by periodically updating it

## [1.10.6] - 2024-07-27

### Fixed

- Item icons when using combined bags in retail ([#219](https://github.com/moody/Dejunk/issues/219))

## [1.10.5] - 2024-07-26

### Fixed

- TOC version for classic
- Item icons on retail ([#219](https://github.com/moody/Dejunk/issues/219))
- Increased looter interval ([#212](https://github.com/moody/Dejunk/issues/212))

## [1.10.4] - 2024-07-25

### Changed

- Command: `/dejunk` - Toggle the options frame
- Command: `/dejunk help` - Display a list of commands

## [1.10.3] - 2024-05-16

### Changed

- The following options are now applied globally:
  1. `Bag Item Icons`
  2. `Bag Item Tooltips`
  3. `Chat Messages`
  4. `Merchant Button`

- Added headings to group UI options together

## [1.10.2] - 2024-05-13

### Changed

- When the `Below Item Level` and `Unsuitable Equipment` options are enabled, certain "Cosmetic" items should now be properly ignored ([#209](https://github.com/moody/Dejunk/issues/209))

## [1.10.1] - 2024-05-12

### Changed

- Attempted bug fix for improperly placed item icons on Bagnon frames

## [1.10.0] - 2024-05-11

### Added

- Option: `Bag Item Icons` ([#167](https://github.com/moody/Dejunk/issues/167))

### Changed

- For Cataclysm, updated the handling of unsuitable armor when the player is below level 50

## [1.9.2] - 2024-05-07

### Changed

- Listeners registered using `DejunkApi:AddListener(listener)` now receive an `event` argument equal to one of the following values:
  1. `DejunkApi.Events.BagsUpdated` when Dejunk updates its internal bag cache
  2. `DejunkApi.Events.StateUpdated` when Dejunk's state has changed (e.g., the user changes an option, adds an item to a list, etc.)

- Modified the default value for `Exclude Equipment Sets` to be `true`, regardless of game version
- Modified the default value for `Exclude Unbound Equipment` to be `false`, regardless of game version

## [1.9.1] - 2024-05-06

### Added

- Global API Methods: `DejunkApi:AddListener(listener)` and `DejunkApi:IsJunk(bagId, slotId)` ([#189](https://github.com/moody/Dejunk/issues/189))

### Changed

- Refactored the `Keybinds` button to use an icon
- Removed outdated code (Container)

## [1.9.0] - 2024-05-04

### Added

- Added a `Search Lists` button to the options frame which enables searching lists by item name ([#198](https://github.com/moody/Dejunk/issues/198))

### Changed

- Modified some icons

## [1.8.1] - 2024-05-03

### Changed

- Refactored UI to display all lists together
- Updated dependencies

### Removed

- Switch view functionality for list frames

## [1.8.0] - 2024-04-30

### Changed

- Allow any delimiter when importing ([#197](https://github.com/moody/Dejunk/issues/197))
- Refactored SavedVariables code
- Updated for Cataclysm Classic

## [1.7.3] - 2024-02-09

- Bump TOC versions

## [1.7.2] - 2024-01-08

### Fixed

- Issue causing items to be permanently removed from lists if not parsed within 5 seconds of logging in ([#193](https://github.com/moody/Dejunk/issues/193))

## [1.7.1] - 2023-12-28

### Changed

- Refactored code to no longer use `C_Timer` functions

### Fixed

- Performance issues related to the new `Exclude Equipment Sets` option ([#190](https://github.com/moody/Dejunk/issues/190))

## [1.7.0] - 2023-12-25

### Added

- Option: `Exclude Equipment Sets` ([#181](https://github.com/moody/Dejunk/issues/181))
- Ability to sell/destroy heirloom quality items ([#187](https://github.com/moody/Dejunk/issues/187))
- New `itemId` param for global list functions ([#186](https://github.com/moody/Dejunk/issues/186))

### Fixed

- Typo in locale entry ([#180](https://github.com/moody/Dejunk/issues/180))
- Keybinds button error in Classic
- Loot command errors

## [1.6.1] - 2023-02-18

### Added

- Ability to add items to the Global Exclusions list via the Junk frame

### Changed

- Small visual changes to the tooltips for the Minimap and Merchant buttons

### Fixed

- Frequency of errors when opening a large amount of lootable items

## [1.6.0] - 2023-02-03

### Added

- Support for Global and Character lists (i.e. both are now active at all times)
- New keybindings to support Global and Character lists
- Added buttons to the list frames:
  - `Switch View` switches the view between Global and Character lists
  - `Transport` toggles the Transport frame for the displayed list

### Changed

- Active lists are no longer tied to `Options > Character Specific Settings`
- Command `/dejunk transport {inclusions|exclusions}` now requires an additional argument: `/dejunk transport {inclusions|exclusions} {global|character}`
- Holding `Shift` when dropping an item into the Junk frame will add it to `Inclusions (Global)`
- Mousing over the `Destroy Next Item` button on the Junk frame now displays the item's tooltip by default

## [1.5.1] - 2023-01-27

### Changed

- Split the dual-functionality of the Junk Frame button into two distinct buttons: `Start Selling` & `Destroy Next Item`
- Added tooltips to the Junk Frame's `Destroy Next Item` button: mousing over the button will display the name of the next item to be destroyed, and holding shift will display the item's tooltip

### Fixed

- Issue with frame levels
- Support for reagent bag in retail ([#165](https://github.com/moody/Dejunk/issues/165))

## [1.5.0] - 2023-01-27

### Added

- Option: `Exclude Unbound Equipment`
- Option: `Include Artifact Relics` ([#106](https://github.com/moody/Dejunk/issues/106))

### Changed

- Updated the merchant button to support ElvUI
- Reverted behavior of option `Auto Junk Frame` to no longer apply to bags

### Fixed

- Issues with minimap icon positioning ([#163](https://github.com/moody/Dejunk/issues/163))
- Issues with bag item caching
- Taint with keybinding UI ([#166](https://github.com/moody/Dejunk/issues/166))

## [1.4.1] - 2022-11-04

### Fixed

- Option: `Auto Junk Frame` support for AdiBags, ArkInventory, Bagnon, and ElvUI ([#158](https://github.com/moody/Dejunk/issues/158))
- Potential error related to accessing saved variables before they are ready ([#159](https://github.com/moody/Dejunk/issues/159))

## [1.4.0] - 2022-11-03

### Added

- Option: `Include Below Item Level`
- Additional tooltips and `OnClick` handling for List Frame and Junk Frame item buttons ([#144](https://github.com/moody/Dejunk/issues/144))

### Changed

- Updated option buttons to contain a checkbox visual
- Reverted change to Merchant Button point ([#155](https://github.com/moody/Dejunk/issues/155))

### Removed

- Option: `Include Below Average Equipment`
- UI sound effects

## [1.3.3] - 2022-10-30

### Fixed

- Protected function errors in Retail ([#153](https://github.com/moody/Dejunk/issues/153))

## [1.3.2] - 2022-10-29

### Changed

- Unified the functionality of the merchant and minimap buttons
- Updated option `Auto Junk Frame` to also apply when opening/closing bags
- Updated code for compatibility with Dragonflight beta

### Fixed

- Cloaks are no longer considered unsuitable equipment for non-cloth characters in Retail ([#143](https://github.com/moody/Dejunk/issues/143))
- The `/dejunk keybinds` command and UI button now navigate to the new Dragonflight keybinding UI ([#145](https://github.com/moody/Dejunk/issues/145))

## [1.3.1] - 2022-10-26

### Changed

- Updated code for Dragonflight pre-patch
- Modified the size and location of the Merchant Button (now appears at the bottom right corner)

### Fixed

- Static popup handling for tradeable items in Wrath

## [1.3.0] - 2022-10-09

### Added

- Profit message after items are sold and confirmed
- Transport frame, which allows importing and exporting item IDs for the Inclusions and Exclusions lists
  - The frame can be opened via command or by clicking a list's title within the options frame
- Command: `/dejunk transport {inclusions|exclusions}`

### Changed

- Added an `onUpdateTooltip` option to `Widgets:Frame()` to allow for dynamic tooltips
- Modified the tooltip for the `Include Below Average Equipment` option to include the player's equipped item level

## [1.2.0] - 2022-10-04

### Added

- Option: `Auto Junk Frame`

### Changed

- Updated the `/dejunk loot` command to close the loot frame when called

## [1.1.0] - 2022-10-02

### Added

- Option: `Include Below Average Equipment`
- Option: `Include Unsuitable Equipment`
- Command: `/dejunk keybinds`

### Changed

- SavedVariables now populate/depopulate default values on login/logout
- Made some minor UI modifications
- Junk frame now displays individual item stack prices
- Updated the options frame to have "Keybinds" button

### Fixed

- Fixed bug with initial slider values in the ItemsFrame

## [1.0.2] - 2022-09-26

### Fixed

- Fixed bug with the `/dejunk loot` command

## [1.0.1] - 2022-09-26

### Added

- Vanilla .toc file

### Changed

- Windows are now added to UISpecialFrames
- Option buttons now dynamically resize
- Certain UI interactions now play sounds

## [1.0.0] - 2022-09-25

### Changed

- Rebuilt addon from the ground up
