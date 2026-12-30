# Building Firefish

You need a Linux computer (x86-64) with docker or podman, about 100 GB of free disk space and 32 GB of memory for a
release build. The first build takes an hour or more.

## Steps

1. **Get the sources.** Firefox goes next to this repository, at the commit in `patches/firefox/BASE`:

       git clone https://github.com/DaDosDude/firefish
       git clone https://github.com/mozilla-firefox/firefox
       git -C firefox checkout "$(cat firefish/patches/firefox/BASE)"
       cd firefish && ./apply-patches.sh

2. **Set up the Sailfish SDK.** This creates the container `sfos-fx`, fills `sysroot/` and builds GTK 3 and the keyboard
   module. Once is enough:

       ./ci-sysroot.sh

3. **Compile** (in the Firefox folder):

       MOZCONFIG=$PWD/../firefish/mozconfig-sfos ./mach build

4. **Package** (in this folder):

       ./deploy.sh --no-device
       PE=docker ./build-rpm.sh

   The package is in `out/`. Without `PE`, podman through distrobox is used.

After changes to CSS or JavaScript only, `./mach build faster` is enough.

### Release builds

Releases use Mozilla's own profile data, so that the compiler knows which code matters most. This takes longer and starts
clearly faster. Set the same variables for `deploy.sh`:

    ./fetch-pgo.sh ../pgo
    cd ../firefox
    SFOS_OBJDIR=obj-pgo SFOS_PGO=$PWD/../pgo MOZCONFIG=$PWD/../firefish/mozconfig-sfos ./mach build

`VERSION` holds the version of the package: the Firefox version in three parts and a build number. Raise the number for
every release, and tag the release `v<version>`. Harpoon compares both.

**Always start a release build on a real phone, more than once, before publishing it.** Problems with the graphics driver
do not show in headless tests. `deploy.sh` checks one of them: the driver overwrites the first thread-local variables of
the program, which `gHybrisTlsGuard` in `nsBrowserApp.cpp` catches.

## Layout of the repository

| Path | Purpose |
|---|---|
| `patches/firefox/`, `patches/series.map` | The patches, the commit they are made on (`BASE`), and which file belongs to which patch |
| `apply-patches.sh`, `export-patches.sh`, `rebase-patches.sh` | Apply the patches, write them again from the checkout, move them to a newer Firefox |
| `mozconfig-sfos` | Build configuration |
| `ci-sysroot.sh`, `build-gtk3-sysroot.sh`, `maliit-im/` | SDK container, GTK 3 and the keyboard module |
| `rpm/` | Package, launcher, sandbox permissions, desktop file and default settings (`sfos.js`) |
| `deploy.sh`, `build-rpm.sh` | Collect the build and make the package |
| `tests/`, `tools-ft/` | Tests that run on a phone reachable as `sailfish.usb` |
| `docs/`, `notes/` | How things work, and findings about Sailfish OS |

## Changing the patches

Edit the Firefox checkout, then run `./export-patches.sh`. Every changed file must match a line in `patches/series.map`
(first match wins). `./export-patches.sh --check` tests that `BASE` plus the patches gives exactly your checkout.

## Settings of this port

These are off in the patches and turned on in `rpm/sfos.js`:

| Setting | Effect |
|---|---|
| `browser.window.phone-layout` | The phone interface |
| `browser.window.phone-layout.cover` | The app cover |
| `gfx.egl.swap-buffers-with-damage.enabled` | Must be off with libhybris: the Android driver's function never shows the picture |
| `widget.wayland.redirect-touch-to-popup` | Sends touches on an open menu to that menu |
| `widget.wayland.keep-popups-on-focus-transfer` | Keeps menus open when the keyboard focus moves between them |
| `widget.wayland.emulate-refused-fullscreen` | Finishes the change to full screen when the home screen ignores it |
| `widget.wayland.constrain-popups-to-window` | Keeps menus inside the window |
| `apz.longtap_contextmenu.enabled` | Long press opens the context menu |
| `dom.meta-viewport.ignore-in-internal-pages` | Shows internal pages at the width of the window |
| `network.dns.index-large-hosts-file` | Looks up addresses fast with a large `/etc/hosts` (ad blocking) |

## For home screen patches

While a page shows something full screen, the window has the property `FULLSCREEN_CONTENT` (true). A patch that draws a
status bar over apps can hide it by that:

    window.surface.windowProperties.FULLSCREEN_CONTENT === true

## How links and files reach other apps

The sandboxed browser cannot raise its own window or open files in other apps. The D-Bus service
`io.github.dadosdude.Firefish` (`rpm/openurl.c`) does that: `Raise` brings the window to the front through
`firefish-raise`, and `OpenFile` opens a downloaded file. It refuses hidden files, programs and files outside the home
folder.
