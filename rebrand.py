#!/usr/bin/env python3
"""Turns a fluffychat checkout into stormchat. Only broad changes that hold
from one release to the next go here, the rest are in patches/."""
import json
import re
import sys
from pathlib import Path

root = Path(sys.argv[1])


def edit(path, *changes):
    file = root / path
    text = file.read_text()
    for old, new in changes:
        if old not in text:
            sys.exit(f"{path}: upstream no longer has {old!r}")
        text = text.replace(old, new)
    file.write_text(text)


SITE = "https://chat.stormblessed.fr"
SOURCE = "https://github.com/jsbaasi/stormchat"
SCHEME = "fr.stormblessed.chat"

edit(
    "lib/config/app_config.dart",
    ("'im.fluffychat://chat/'", f"'{SCHEME}://chat/'"),
    ("'im.fluffychat.app'", f"'{SCHEME}'"),
    ("'im.fluffychat.auth'", f"'{SCHEME}.auth'"),
    ("'im.fluffychat'", f"'{SCHEME}'"),
    ("'chat.fluffy.fluffychat'", f"'{SCHEME}'"),
    ("https://github.com/krille-chan/fluffychat", SOURCE),
    ("/krille-chan/fluffychat/issues/new", "/jsbaasi/stormchat/issues/new"),
    ("https://fluffychat.im/changelog/", f"{SOURCE}/commits"),
    ("double borderRadius = 18.0", "double borderRadius = 0"),
    ("double spaceBorderRadius = 11.0", "double spaceBorderRadius = 0"),
    ("double messageFontSize = 16.0", "double messageFontSize = 14.0"),
)
edit(
    "lib/config/setting_keys.dart",
    ("'FluffyChat'", "'Stormchat'"),
    ("'matrix.org'", "'matrix.stormblessed.fr'"),
    ("'chat.fluffy.preset_homeserver', ''", "'chat.fluffy.preset_homeserver', 'matrix.stormblessed.fr'"),
    ("'https://fluffychat.im'", f"'{SITE}'"),
    ("https://fluffychat.im/assets/favicon.png", f"{SITE}/stormblessed/static/chat.png"),
    ("https://fluffychat.im/privacy", SITE),
    ("https://fluffychat.im/tos", SITE),
)
edit(
    "android/app/src/main/AndroidManifest.xml",
    ('android:label="FluffyChat"', 'android:label="Stormchat"'),
    ('"im.fluffychat.auth"', f'"{SCHEME}.auth"'),
    ('"im.fluffychat"', f'"{SCHEME}"'),
)
edit(
    "android/app/build.gradle.kts",
    ('applicationId = "chat.fluffy.fluffychat"', f'applicationId = "{SCHEME}"'),
    ('listOf("armeabi-v7a", "arm64-v8a", "x86_64", "x86")', 'listOf("arm64-v8a")'),
    # compresses the native libraries, the apk is over github's 100 MB a file without it
    ("    buildTypes {\n", "    packaging { jniLibs { useLegacyPackaging = true } }\n\n    buildTypes {\n"),
)
edit(
    "macos/Runner/Configs/AppInfo.xcconfig",
    ("PRODUCT_NAME = FluffyChat", "PRODUCT_NAME = Stormchat"),
    ("im.fluffychat.app", SCHEME),
)
edit("macos/Runner/Info.plist", ("FluffyChat", "Stormchat"))
edit("macos/Runner.xcodeproj/project.pbxproj", ("PRODUCT_BUNDLE_IDENTIFIER = im.fluffychat.app;", f"PRODUCT_BUNDLE_IDENTIFIER = {SCHEME};"))
edit("lib/utils/start_push_foreground_service.dart", ("'FluffyChat'", "'Stormchat'"))
edit("lib/pages/bootstrap/view_model/bootstrap_view_model.dart", ("FluffyChat-Recovery-Key", "Stormchat-Recovery-Key"))
edit(
    "pubspec.yaml",
    (
        "  uses-material-design: true\n",
        "  uses-material-design: true\n"
        "  fonts:\n"
        "    - family: JetBrains Mono\n"
        "      fonts:\n"
        "        - asset: assets/fonts/JetBrainsMono-Regular.ttf\n"
        "        - asset: assets/fonts/JetBrainsMono-Bold.ttf\n"
        "          weight: 700\n",
    ),
)

for arb in (root / "lib/l10n").glob("intl_*.arb"):
    words = json.loads(arb.read_text())
    for key, value in words.items():
        if isinstance(value, str) and not key.startswith("@"):
            value = value.replace("fluffychat.im", "chat.stormblessed.fr")
            words[key] = re.sub("fluffychat", "Stormchat", value, flags=re.I)
    arb.write_text(json.dumps(words, ensure_ascii=False, indent=2) + "\n")

ROUND = re.compile(r"\b(BorderRadius|Radius)\.circular\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)")
COLOURS = [
    (re.compile(r"Colors\.(red|redAccent)\b(\.shade\d+)?"), "Sb.danger"),
    (re.compile(r"Colors\.(orange|orangeAccent)\b(\.shade\d+)?"), "Sb.warn"),
    (re.compile(r"Colors\.(green|greenAccent|blueAccent)\b(\.shade\d+)?"), "Sb.accent"),
]
IMPORT = "import 'package:fluffychat/config/sb.dart';\n"
# the drawing tool's pens, and the log viewer
KEEP_COLOURS = {"send_file_dialog.dart", "log_view.dart", "sb.dart"}

for dart in (root / "lib").rglob("*.dart"):
    if "l10n" in dart.parts:
        continue
    before = text = dart.read_text()
    text = ROUND.sub(r"\1.zero", text)
    text = text.replace("BoxShape.circle", "BoxShape.rectangle")
    text = text.replace("CircleBorder()", "RoundedRectangleBorder()")
    text = text.replace("'RobotoMono'", "'JetBrains Mono'")
    if dart.name not in KEEP_COLOURS:
        coloured = text
        for pattern, token in COLOURS:
            coloured = pattern.sub(token, coloured)
        if coloured != text and IMPORT not in coloured:
            coloured = coloured.replace("import 'package:", IMPORT + "import 'package:", 1)
        text = coloured
    if text != before:
        dart.write_text(text)

# upstream's drawings. the build has no other use for them
for art in [
    "android/app/src/main/res/drawable/ic_launcher_foreground.xml",
    "android/app/src/main/res/drawable/ic_launcher_monochrome.xml",
    "assets/logo/mini/banner.png",
    "assets/logo/mini/logo_font_mini.png",
    "assets/logo/mini/mascot.png",
]:
    (root / art).unlink()
