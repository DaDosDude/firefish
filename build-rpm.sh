#!/bin/sh
# Package stage/firefox (see deploy.sh) into an aarch64 RPM using the SDK container.
set -e
FX="${FX:-../firefox}"
cd "$(dirname "$0")"
PE="${PE:-distrobox-host-exec podman}"
FXVER=$(cat "$FX"/browser/config/version.txt)
FXFULL=$(git -C $FX rev-parse HEAD 2>/dev/null || cat patches/firefox/BASE)
PATCHSUM=$(cat patches/firefox/*.patch | sha256sum | cut -c1-12)
VERSION=$(cat VERSION)
# Firefox version in three parts, then our build number
case "$VERSION" in
  "$(echo "$FXVER.0.0" | cut -d. -f1-3)".[1-9]*) ;;
  *) echo "error: VERSION ($VERSION) does not fit Firefox $FXVER" >&2; exit 1 ;;
esac
RPMFILE=firefish-$VERSION-1.aarch64.rpm
{
  echo "firefish-version: $VERSION"
  echo "upstream-version: $FXVER"
  echo "upstream-commit: $FXFULL"
  echo "sfos-repo-commit: $(git rev-parse HEAD)$(git diff --quiet HEAD -- . || echo -dirty)"
  echo "patches-sha256: $PATCHSUM"
  echo "build-key: $(./build-key.sh "$FXFULL")"
} > stage/firefox/UPSTREAM
rm -rf rpmwork && mkdir rpmwork
tar -C stage -cf rpmwork/payload.tar firefox
./build-launcher.sh
cp rpm/90-firefish-rotation.txt rpm/launcher rpm/openurl rpm/raise rpm/io.github.dadosdude.Firefish.service rpm/firefish-set-default rpm/Firefish.permission rpm/firefish.desktop rpm/firefish.png rpm/firefish.spec rpmwork/
cp -r rpm/icons rpmwork/
$PE exec sfos-fx rm -rf /home/mersdk/rpmwork /home/mersdk/rpmbuild
$PE cp rpmwork sfos-fx:/home/mersdk/rpmwork
$PE exec -u root sfos-fx chown -R mersdk: /home/mersdk/rpmwork
$PE exec -u root sfos-fx chmod -R u+rwX /home/mersdk/rpmwork
$PE exec -u mersdk -e HOME=/home/mersdk -e VERSION="$VERSION" sfos-fx bash -ec 'cd ~/rpmwork; mkdir -p ~/rpmbuild/SOURCES ~/rpmbuild/BUILD; cp payload.tar ~/rpmbuild/SOURCES/firefish-payload.tar; cp 90-firefish-rotation.txt launcher openurl raise io.github.dadosdude.Firefish.service firefish-set-default Firefish.permission firefish.desktop firefish.png ~/rpmbuild/SOURCES/; rm -rf ~/rpmbuild/SOURCES/icons; cp -r icons ~/rpmbuild/SOURCES/; sed -i "s|^%setup .*|%setup -q -c -T\ncp %{_sourcedir}/90-firefish-rotation.txt %{_sourcedir}/launcher %{_sourcedir}/openurl %{_sourcedir}/raise %{_sourcedir}/io.github.dadosdude.Firefish.service %{_sourcedir}/firefish-set-default %{_sourcedir}/Firefish.permission %{_sourcedir}/firefish.desktop %{_sourcedir}/firefish.png .|" firefish.spec; rpmbuild -bb --target aarch64 --define "pkgver $VERSION" --define "_topdir $HOME/rpmbuild" firefish.spec >/dev/null'
mkdir -p out; rm -f out/*.rpm
$PE cp sfos-fx:/home/mersdk/rpmbuild/RPMS/aarch64/$RPMFILE out/
ls -la out
