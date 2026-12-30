#!/usr/bin/env bash
# builds stormchat for this mac, signs it with stormtools-sign and puts it in /Applications
set -euo pipefail
cd "$(dirname "$0")"

./prepare.sh
flutter="$HOME/.local/share/flutter"
want=$(jq -r .flutter build/.fvmrc)
if [ "$(git -C "$flutter" describe --tags --exact-match 2>/dev/null)" != "$want" ]; then
  rm -rf "$flutter"
  git clone -q --depth 1 --branch "$want" https://github.com/flutter/flutter.git "$flutter"
fi
export PATH="$flutter/bin:$PATH"

cd build
flutter pub get
# signed below: xcode's own signing wants fluffychat's apple team
export FLUTTER_XCODE_CODE_SIGNING_ALLOWED=NO
flutter build macos --release --build-name "$(sed 's/^v//' ../UPSTREAM)" --build-number "$(git -C .. rev-list --count HEAD)"

app=build/macos/Build/Products/Release/Stormchat.app
# inside out, only the app itself gets the entitlements
find "$app/Contents/Frameworks" -maxdepth 1 \( -name '*.framework' -o -name '*.dylib' \) -print0 | xargs -0 stormtools-sign
stormtools-sign --entitlements macos/Runner/Release.entitlements "$app"
codesign --verify --deep --strict "$app"

rm -rf /Applications/Stormchat.app
ditto "$app" /Applications/Stormchat.app
if pgrep -qf /Applications/Stormchat.app/; then
  stormrift-state restart fr.stormblessed.chat
else
  open -g /Applications/Stormchat.app
fi
