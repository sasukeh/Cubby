<div align="center">
    <img src="Ice/Resources/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width=200 height=200>
    <h1>Cubby</h1>
</div>

Cubby is a menu bar management tool for macOS. Its primary function is hiding and showing menu bar items, alongside a range of features for arranging, searching, and restyling the menu bar.

**Cubby is a fork of [Ice](https://github.com/jordanbaird/Ice) by Jordan Baird**, created to ship a build that works on macOS 26 (Tahoe). See [Relationship to Ice](#relationship-to-ice) below.

![Platform](https://img.shields.io/badge/platform-macOS-blue?style=flat-square)
![Requirements](https://img.shields.io/badge/requirements-macOS%2014%2B-fa4e49?style=flat-square)
[![License](https://img.shields.io/badge/license-GPL--3.0-green?style=flat-square)](LICENSE)

> [!NOTE]
> Cubby inherits Ice's in-development status. Some features listed below are not yet implemented.

## Relationship to Ice

Ice's last stable release (0.11.12, October 2024) predates macOS 26 and is substantially broken on it: Tahoe moved every menu bar item window under Control Center's ownership, which breaks item enumeration, so the search panel, the item bar, and the layout editor all come up empty.

Jordan Baird wrote the fix himself on Ice's `macos-26` branch, published it as the pre-release `0.11.13-dev.2` in September 2025, and has not pushed to the repository since. That work never reached the stable update feed, so Ice's built-in updater still reports 0.11.12 as current and can never deliver the fix.

Cubby exists to close that gap: it is Ice's `macos-26` branch, rebranded so it can be signed and distributed independently, and released as a normal build.

**Cubby is not affiliated with or endorsed by Jordan Baird.** If upstream Ice resumes stable releases, use Ice.

## Changes from upstream

Based on Ice `macos-26` at commit `6d74d25` (2025-09-20, version 0.11.13-dev.2).

Modified by Kyohei Moriyama on 2026-07-28:

- Rebranded from "Ice" to "Cubby": bundle identifiers (`com.jordanbaird.Ice` → `io.github.sasukeh.Cubby`), product name, and user-facing strings.
- Replaced the application icon.
- Replaced the Sparkle update feed URL and EdDSA public key with independently controlled ones, so updates are signed by this project rather than upstream.
- Renamed the "Ice Cube" control item icon option to "Cube". The icon artwork itself is unchanged.
- Version reset to 1.0.0 with a fresh build number.

No changes have been made to the menu bar management logic. All of the macOS 26 compatibility work is Jordan Baird's.

## Install

Download the latest release from the [releases page](https://github.com/sasukeh/Cubby/releases/latest),
unzip it, and move `Cubby.app` into your `Applications` folder.

On first launch, grant the Accessibility and Screen Recording permissions that the app requests — Cubby cannot enumerate or move menu bar items without them.

## Known issues

- Menu bar items that sit in the hidden strip (off-screen) cannot always be matched to their owning application, producing a recurring `Missing sourcePID` warning in the log. Functionality continues; the affected item may show without its app name. This is inherited from upstream's pre-release.

## Features/Roadmap

### Menu bar item management

- [x] Hide menu bar items
- [x] "Always-hidden" menu bar section
- [x] Show hidden menu bar items when hovering over the menu bar
- [x] Show hidden menu bar items when an empty area in the menu bar is clicked
- [x] Show hidden menu bar items by scrolling or swiping in the menu bar
- [x] Automatically rehide menu bar items
- [x] Hide application menus when they overlap with shown menu bar items
- [x] Drag and drop interface to arrange individual menu bar items
- [x] Display hidden menu bar items in a separate bar (e.g. for MacBooks with the notch)
- [x] Search menu bar items
- [x] Menu bar item spacing (BETA)
- [ ] Profiles for menu bar layout
- [ ] Individual spacer items
- [ ] Menu bar item groups
- [ ] Show menu bar items when trigger conditions are met

### Menu bar appearance

- [x] Menu bar tint (solid and gradient)
- [x] Menu bar shadow
- [x] Menu bar border
- [x] Custom menu bar shapes (rounded and/or split)
- [ ] Remove background behind menu bar
- [ ] Rounded screen corners
- [ ] Different settings for light/dark mode

### Hotkeys

- [x] Toggle individual menu bar sections
- [x] Show the search panel
- [x] Enable/disable the Cubby Bar
- [x] Show/hide section divider icons
- [x] Toggle application menus
- [ ] Enable/disable auto rehide
- [ ] Temporarily show individual menu bar items

### Other

- [x] Launch at login
- [x] Automatic updates
- [ ] Menu bar widgets

## Why does Cubby only support macOS 14 and later?

Cubby uses a number of system APIs that are available starting in macOS 14. As such, there are no plans to support earlier versions of macOS.

## Building and releasing

See [RELEASING.md](RELEASING.md).

## License

Cubby is available under the [GPL-3.0 license](LICENSE), the same license as Ice.

Copyright for the original work remains with Jordan Baird and Ice's contributors. See [NOTICE](NOTICE) for attribution details.
