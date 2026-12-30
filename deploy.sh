#!/bin/sh
# Re-package the build and sync it plus the bundled GTK libs to the device.
set -e
FX="${FX:-../firefox}"
cd "$(dirname "$0")"
export MOZCONFIG=$PWD/mozconfig-sfos
(cd $FX && ./mach package >/dev/null)
rm -rf stage && mkdir stage && tar -C stage -xf ${SFOS_OBJDIR:-obj-sfos}/dist/firefox-*.tar.xz
# The graphics driver overwrites the first TLS variables of the program (see nsBrowserApp.cpp): the app crashes
# at the start when the placeholder is missing or not the first one. Only visible with the GPU, not headless.
~/.mozbuild/clang/bin/llvm-readelf -sW ${SFOS_OBJDIR:-obj-sfos}/dist/bin/firefox |
  grep -Eq '^ *[0-9]+: 0+ +48 TLS .* gHybrisTlsGuard$' ||
  { echo "error: gHybrisTlsGuard is not the first TLS variable of the firefox binary" >&2; exit 1; }
mkdir stage/firefox/sfoslib
T=sysroot/target/usr/lib64
for l in libgtk-3 libgdk-3 libepoxy libatk-1.0 libatk-bridge-2.0 libatspi libgdk_pixbuf-2.0; do cp -a $T/$l.so* stage/firefox/sfoslib/; done
cp -a $T/gtk-3.0 stage/firefox/sfoslib/
(cd maliit-im && ./build.sh >/dev/null)
I=stage/firefox/sfoslib/gtk-3.0/3.0.0/immodules
mkdir -p $I && cp maliit-im/out/im-maliit.so $I/
# Cache for the RPM layout; the device dev layout gets its own below.
maliit-im/make-cache.sh /opt/firefox-sfos-gpu > stage/firefox/sfoslib/immodules.cache
mkdir -p stage/firefox/browser/defaults/preferences
cp rpm/sfos.js stage/firefox/browser/defaults/preferences/sfos.js
cp rpm/open-file stage/firefox/open-file
FXMAJOR=$(cut -d. -f1 "$FX"/browser/config/version.txt)
echo "pref(\"general.useragent.override\", \"Mozilla/5.0 (Android 14; Mobile; rv:$FXMAJOR.0) Gecko/$FXMAJOR.0 Firefox/$FXMAJOR.0\");" >> stage/firefox/browser/defaults/preferences/sfos.js
[ "$1" = --no-device ] && exit 0
tar -C stage -cf - firefox | ssh sailfish.usb "rm -rf ~/ffsfos/firefox && tar -C ~/ffsfos -xf -"
maliit-im/make-cache.sh /home/defaultuser/ffsfos/firefox | ssh sailfish.usb "cat > ~/ffsfos/firefox/sfoslib/immodules.cache"
# Start with ~/ffsfos/dev-run.sh: it passes -purgecaches when omni.ja changed. Drop the old cache now as well.
scp -q tools-ft/dev-run.sh sailfish.usb:ffsfos/dev-run.sh
ssh sailfish.usb "chmod +x ~/ffsfos/dev-run.sh; rm -rf ~/ffsfos/profile/startupCache"
