#!/bin/sh
# Package stage/firefox (see deploy.sh) into an aarch64 RPM using the SDK container.
set -e
FX="${FX:-../firefox}"
cd "$(dirname "$0")"
PE="${PE:-distrobox-host-exec podman}"
FXVER=$(cat "$FX"/browser/config/version.txt)
FXFULL=$(git -C $FX rev-parse HEAD 2>/dev/null || cat patches/firefox/BASE)
FXREV=$(echo "$FXFULL" | cut -c1-12)
SFOSREV=$(git rev-list --count HEAD)
PATCHSUM=$(cat patches/firefox/*.patch | sha256sum | cut -c1-12)
RPMFILE=firefox-sfos-gpu-$FXVER-1.sfos$SFOSREV.g$FXREV.aarch64.rpm
{
  echo "upstream-version: $FXVER"
  echo "upstream-commit: $FXFULL"
  echo "sfos-repo-commit: $(git rev-parse HEAD)$(git diff --quiet HEAD -- . || echo -dirty)"
  echo "patches-sha256: $PATCHSUM"
  echo "build-key: $(./build-key.sh "$FXFULL")"
} > stage/firefox/UPSTREAM
rm -rf rpmwork && mkdir rpmwork
tar -C stage -cf rpmwork/payload.tar firefox
./build-launcher.sh
cp rpm/90-firefox-sfos-gpu-rotation.txt rpm/launcher rpm/openurl rpm/raise rpm/io.github.dadosdude.FirefoxSfosGpu.service rpm/firefox-sfos-gpu-set-default rpm/FirefoxSfosGpu.permission rpm/firefox-sfos-gpu.desktop rpm/firefox-sfos-gpu.png rpm/firefox-sfos-gpu.spec rpmwork/
cp -r rpm/icons rpmwork/
$PE exec sfos-fx rm -rf /home/mersdk/rpmwork /home/mersdk/rpmbuild
$PE cp rpmwork sfos-fx:/home/mersdk/rpmwork
$PE exec -u root sfos-fx chown -R mersdk: /home/mersdk/rpmwork
$PE exec -u root sfos-fx chmod -R u+rwX /home/mersdk/rpmwork
$PE exec -u mersdk -e HOME=/home/mersdk -e FXVER="$FXVER" -e FXREV="$FXREV" -e SFOSREV="$SFOSREV" sfos-fx bash -ec 'cd ~/rpmwork; mkdir -p ~/rpmbuild/SOURCES ~/rpmbuild/BUILD; cp payload.tar ~/rpmbuild/SOURCES/firefox-sfos-gpu-payload.tar; cp 90-firefox-sfos-gpu-rotation.txt launcher openurl raise io.github.dadosdude.FirefoxSfosGpu.service firefox-sfos-gpu-set-default FirefoxSfosGpu.permission firefox-sfos-gpu.desktop firefox-sfos-gpu.png ~/rpmbuild/SOURCES/; rm -rf ~/rpmbuild/SOURCES/icons; cp -r icons ~/rpmbuild/SOURCES/; sed -i "s|^%setup .*|%setup -q -c -T\ncp %{_sourcedir}/90-firefox-sfos-gpu-rotation.txt %{_sourcedir}/launcher %{_sourcedir}/openurl %{_sourcedir}/raise %{_sourcedir}/io.github.dadosdude.FirefoxSfosGpu.service %{_sourcedir}/firefox-sfos-gpu-set-default %{_sourcedir}/FirefoxSfosGpu.permission %{_sourcedir}/firefox-sfos-gpu.desktop %{_sourcedir}/firefox-sfos-gpu.png .|" firefox-sfos-gpu.spec; rpmbuild -bb --target aarch64 --define "fxver $FXVER" --define "fxrev $FXREV" --define "sfosrev $SFOSREV" --define "_topdir $HOME/rpmbuild" firefox-sfos-gpu.spec >/dev/null'
mkdir -p out; rm -f out/*.rpm
$PE cp sfos-fx:/home/mersdk/rpmbuild/RPMS/aarch64/$RPMFILE out/
ls -la out
