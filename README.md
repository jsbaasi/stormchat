# stormchat

[fluffychat](https://github.com/krille-chan/fluffychat) for android with the look of [design.stormblessed.fr](https://design.stormblessed.fr), set to sign in to my matrix server. in f-droid from `https://fdroid.stormblessed.fr`

## why

- reading something on my desktop left its notification on my phone. the server now sends a push when a room is read (`apps/continuwuity` in services-monorepo), but the app has to act on it. element classic and element x don't, fluffychat does
- fluffychat has no themes, so its look can only change in a build of our own

## how it's made

it isn't a fork. `UPSTREAM` is the fluffychat version, and `prepare.sh` makes `build/` out of it:

- `patches/`: small changes to upstream's code
  - `theme`: our colours, always dark, and no settings for what no longer changes
  - `no-colour-per-name`: upstream gives every person a colour, here colour is for state
  - `not-upstreams-support`: no donate button or crash reports, they'd go to fluffychat for an app that isn't theirs
- `overlay/`: files copied over. `lib/config/sb.dart` is the design's tokens by hand, the rest is the font and icons
- `rebrand.py`: what's the same change in a hundred places, like the name, square corners and stray reds and greens. it stops if something it needs to replace is gone

`icons/make.sh` draws the icons again, only needed if the logo changes

## on the mac

it was this too for a day (2026-12-30). now it's `stormchat` in my stormtools, which is chat.stormblessed.fr in a window: fluffychat has no video rooms

## updating

- put the new version in `UPSTREAM`, run `./prepare.sh`, push
- if a patch no longer fits, `prepare.sh` stops with the conflict in `build/`. fix it there, then `git -C build diff HEAD -- <files> > patches/<name>.patch`
- only what's in `UPSTREAM` gets built, nothing updates by itself

## releases

- a push to main that changes what the app's made of tests, signs and publishes it (`paths` in `.github/workflows/build.yml`), the version code is the run number. a new file the app needs has to be added there
- run by hand on a branch, it builds and publishes nothing
- gradle's work is kept between runs, which halved the build (11 minutes to 6, 2026-12-30)
- `stormrepos/fdroid` is shared with stormreader, `fdroid/publish.sh` adds to what's there. its `config.yml` is a copy of stormreader's
- github takes 100 MB a file, so it's 64 bit arm only and its native libraries are compressed. the build stops if it's over
- signing key: `Stormchat release key` in rbw, the notes are the `.p12` in base64. without it the app on my phone can't be updated, only reinstalled
- this repo is public as the licence (agpl) asks for the source of a published build

## decisions

- app id is `fr.stormblessed.chat`, so it can be installed next to fluffychat
- signing in goes back to `fr.stormblessed.chat.auth:/login`. it has to start with the site's name backwards, matrix asks for that. every address it gives, the logo's too, has to be on `chat.stormblessed.fr` or the server refuses to sign in
- push is unifiedpush only, there's no google in the build
