#!/usr/bin/env bash
# upstream at the version in UPSTREAM, plus everything that makes it stormchat, in build/
set -euo pipefail
cd "$(dirname "$0")"

rm -rf build
git clone -q --depth 1 --branch "$(cat UPSTREAM)" https://github.com/krille-chan/fluffychat.git build
for patch in patches/*.patch; do
  git -C build apply --3way "../$patch"
done
cp -R overlay/. build/
python3 rebrand.py build
