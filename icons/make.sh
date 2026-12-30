#!/usr/bin/env bash
# draws every icon from the speech bubble on design.stormblessed.fr (static/chat.svg).
# macos only and needs imagemagick, which rounds the corners if it draws the svg itself
set -euo pipefail
cd "$(dirname "$0")/.."

bg='#1b1c1b'
accent='#6fd36f'
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

cat > "$tmp/bubble.svg" <<'SVG'
<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 24 24"><path d="M0 0h24v24H0z"/><path fill="none" stroke="#fff" stroke-width="2.5" stroke-linecap="square" d="M3.500 4h17v12h-9L7 20v-4h-3.500zM8.500 10h7"/></svg>
SVG
qlmanage -t -s 1024 -o "$tmp" "$tmp/bubble.svg" > /dev/null 2>&1
mask="$tmp/bubble.svg.png"

# draw <size> <share of it the bubble's grid fills> <colour> <background> <file>
draw() {
  mkdir -p "$(dirname "$5")"
  local inner
  inner=$(echo "$1 * $2 / 1" | bc)
  magick -size "$1x$1" "xc:$4" \
    \( -size "${inner}x${inner}" "xc:$3" \( "$mask" -colorspace gray -resize "${inner}x${inner}" \) \
       -alpha off -compose CopyOpacity -composite \) \
    -gravity center -compose over -composite -strip "PNG32:$5"
}

res=overlay/android/app/src/main/res
while read -r density scale; do
  px() { echo "$1 * $scale / 1" | bc; }
  draw "$(px 48)" 1 "$accent" "$bg" "$res/mipmap-$density/ic_launcher.png"
  draw "$(px 108)" 0.62 "$accent" none "$res/drawable-$density/ic_launcher_foreground.png"
  draw "$(px 108)" 0.62 white none "$res/drawable-$density/ic_launcher_monochrome.png"
  draw "$(px 24)" 1 white none "$res/drawable-$density/notifications_icon.png"
  draw "$(px 177)" 0.5 "$accent" none "$res/drawable-$density/splash.png"
  magick -size "$(px 108)x$(px 108)" "xc:$bg" -strip "$res/drawable-$density/ic_launcher_background.png"
done <<< 'mdpi 1
hdpi 1.5
xhdpi 2
xxhdpi 3
xxxhdpi 4'
for d in drawable drawable-v21 drawable-night drawable-night-v21; do
  mkdir -p "$res/$d"
  magick -size 1x1 "xc:$bg" -strip "$res/$d/background.png"
done
draw 500 1 "$accent" "$bg" overlay/assets/logo/mini/logo_mini.png
draw 500 1 white none overlay/assets/logo/mini/logo_mono_mini.png
# macos wants room round the icon
mac=overlay/macos/Runner/Assets.xcassets/AppIcon.appiconset
for size in 16 32 64 128 256 512 1024; do
  draw "$(echo "$size * 0.8 / 1" | bc)" 1 "$accent" "$bg" "$mac/app_icon_$size.png"
  magick "$mac/app_icon_$size.png" -background none -gravity center -extent "${size}x${size}" -strip "PNG32:$mac/app_icon_$size.png"
done
