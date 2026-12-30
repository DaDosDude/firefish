#!/bin/sh
# Download the profile data that Mozilla's own Linux release build was optimized with:
#   ./fetch-pgo.sh <folder> [revision of mozilla-release]
# Writes merged.profdata and en-US.log; pass the folder to mozconfig-sfos as SFOS_PGO.
# It should come from the same Firefox version, otherwise the compiler ignores much of it.
set -e
[ -n "$1" ] || { sed -n '2,5p' "$0"; exit 1; }
mkdir -p "$1"
exec python3 -I - "$1" "$2" <<'PY'
import json, os, sys, tarfile, urllib.request

out, rev = sys.argv[1:3]
root = 'https://firefox-ci-tc.services.mozilla.com/api/'


def get(path):
    request = urllib.request.Request(root + path, headers={'User-Agent': 'fetch-pgo'})
    return urllib.request.urlopen(request, timeout=120)


where = f'revision.{rev}' if rev else 'latest'
task = json.load(get(f'index/v1/task/gecko.v2.mozilla-release.{where}.firefox.linux64-profile'))['taskId']
archive = os.path.join(out, 'profdata.tar.xz')
with get(f'queue/v1/task/{task}/artifacts/public/build/profdata.tar.xz') as source, open(archive, 'wb') as target:
    while chunk := source.read(1 << 20):
        target.write(chunk)
with tarfile.open(archive) as tar:
    for name in ('merged.profdata', 'en-US.log'):
        with open(os.path.join(out, name), 'wb') as target:
            target.write(tar.extractfile(name).read())
os.remove(archive)
print('profile data from task', task)
PY
