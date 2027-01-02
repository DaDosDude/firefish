<img src="rpm/icons/256.png" alt="" width="96">

# Firefish

Firefox for Sailfish OS, with GPU rendering and a layout like Firefox for Android. It's the current stable Firefox,
running natively, with its own profile next to your other browsers.

Based on [firefox-sfos](https://github.com/readefries/firefox-sfos) by readefries, who got Firefox running on Sailfish OS.

## Install

A 64-bit phone (aarch64). Built for Sailfish OS 5.2 and tested on a Jolla Phone 2026. Not tried on other phones or
versions yet: please report how it goes.

**With [Harpoon](https://github.com/JuhaniLehtimaeki/Harpoon)** (installs it and keeps it up to date): add
`https://github.com/DaDosDude/firefish`, or scan this code with **Scan QR code**:

<img src="docs/add-to-harpoon.png" alt="QR code that adds Firefish to Harpoon" width="180">

**By hand:** download `firefish-<version>-1.aarch64.rpm` from the
[latest release](https://github.com/DaDosDude/firefish/releases/latest) and open it.

The version is the Firefox version plus a build number: `162.0.2.1` is the first Firefish build of Firefox 162.0.2.

## What it does

**Browsing**
- Pages and videos drawn by the GPU
- Address bar at the top or at the bottom; swipe it to go to the next tab
- The address bar makes room while you scroll down, and shows how far a page is with loading
- Swipe to go back and forward, pull down to refresh
- Long press on links and pictures for their menu
- Select text with a long press or a double tap and adjust it, with a small menu to copy, paste and search
- Extensions (add-ons) from addons.mozilla.org, like uBlock Origin
- Dark mode for the app and for websites, on by default
- Fast with a big ad blocking hosts file

**Tabs**
- Tab overview with a picture of every tab, and a speaker on the tab that plays sound: tap it to mute
- A new tab opens the home page, your bookmarks or a blank page
- Your tabs come back when you open the app again, with the last page in view right away
- Swiping back in a tab opened from a link closes it and returns to where you were

**Pages of its own**
- Menu, bookmarks, downloads, passwords and settings laid out like on Android
- Search in the settings
- Own display size and text size, or the ones of Sailfish OS
- Downloaded files open in the app for their type

**Sailfish OS**
- Cover with the number of open tabs, their icons and a new tab button
- Works with the Sailfish keyboard, and rotates with the phone
- Rests while you use another app or the screen is off; sound keeps playing
- Uses the certificates you add to Sailfish OS
- Runs in the Sailfish sandbox

## Good to know

- Sailfish OS has no setting for the default browser. To open links from other apps in Firefish, run
  `firefish-set-default` in the terminal and restart the phone (`firefish-set-default --undo` to go back).
- An update closes Firefish if it is open. Your tabs are back when you open it again.
- Installing Firefish switches on rotation for all Linux apps. Sailfish OS has that setting but doesn't show it.
  Restart the phone once after the first installation, or Firefish stays in portrait.
- The place of the address bar, and whether it hides while you scroll, are in Settings > Customize.
  So are the display size, the text size and a button for extensions.
- To pause all videos when you go to another tab or app, switch on Settings > Tabs > Pause videos you don't see.
- Black window or a crash at the start: add `user_pref("gfx.webrender.software", true);` to `user.js` in the `profile`
  folder (see Privacy) to switch the GPU off, and please report it.

## Privacy

- Firefish adds no tracking or services of its own. What Firefox itself sends to Mozilla can be changed in Settings, under
  More privacy settings.
- Your profile, with tabs, history and passwords, is in `~/.config/io.github.dadosdude/firefish`. It stays there when you
  uninstall the app.
- The log is `~/.cache/io.github.dadosdude/firefish/firefish.log`. It can contain addresses of pages you opened, so check
  it before you add it to an [issue](https://github.com/DaDosDude/firefish/issues).

## Build

See [BUILDING.md](BUILDING.md).

| | |
|---|---|
| `patches/firefox/` | All changes to Firefox, as patches on an unmodified release |
| `rpm/` | The package, launcher, sandbox permissions and default settings |
| `maliit-im/` | The Sailfish keyboard for GTK |

## Licence

Firefish is under the [Mozilla Public License 2.0](LICENSE), like Firefox and firefox-sfos.

Firefish is an unofficial build, not made or endorsed by Mozilla. Firefox is a trademark of the Mozilla Foundation.
