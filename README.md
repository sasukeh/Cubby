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

On first launch, Cubby asks for two permissions. See [Permissions](#permissions) for what each one does.

## Permissions

**Accessibility — required.** Cubby reads the position of every menu bar item and moves items
between sections. There is no way to manage the menu bar without it.

**Screen Recording — optional.** Cubby works without it: hiding, showing, auto-rehide, and hotkeys
all function. What you lose is anything that needs to *see* an item:

- Icons in the Cubby Bar, the search panel, and the layout editor. Without the permission these
  surfaces have no images to show.
- Menu bar restyling (tint, border, custom shapes), which samples the menu bar and the wallpaper
  behind it to blend correctly.

### Why Screen Recording, and is there an alternative?

There isn't one, and it's worth being precise about why. macOS exposes no API that returns another
application's menu bar icon. The Accessibility API can tell you an item's position and sometimes its
title, but never its rendered image. Reading those pixels means capturing the window, and every
capture API on macOS — the older `CGWindowList` calls and the modern ScreenCaptureKit alike — sits
behind the same Screen Recording permission. Switching APIs would change nothing about what the
system asks you to approve.

What Cubby does with it is narrower than the permission's name suggests. Every capture targets
specific window IDs — the menu bar item windows and the menu bar strip of the wallpaper — never the
full screen and never another app's windows. Images stay in memory to draw Cubby's own interface.
Nothing is written to disk and nothing leaves your Mac.

If that trade isn't worth it to you, skip the permission. Cubby will fall back to listing items by
name, and the appearance settings will be unavailable.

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
- [x] Enable/disable auto rehide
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
