# stormchat

[fluffychat](https://github.com/krille-chan/fluffychat) for android and the mac with the look of [design.stormblessed.fr](https://design.stormblessed.fr), set to sign in to my matrix server. in f-droid from `https://stormblessed.fr/fdroid`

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

`./mac.sh` builds it, signs it with `stormtools-sign` and puts it in `/Applications`. it needs xcode, cocoapods and my chezmoi's `stormtools-sign`, and gets the flutter version upstream pins into `~/.local/share/flutter` by itself

- its notifications go to stormstate and not macOS, which my focus mode hides (`docs/stormstate.md` in stormtools). `overlay/lib/utils/stormipc.dart` raises one for each room, clears it when the room's read on any device, and answers when stormstate asks for a room to be opened or read. if stormstate isn't there, macOS gets it as upstream does
- `patches/mac.patch` is the rest:
  - no sandbox, as it couldn't reach stormipc's sockets from in one
  - closing the window doesn't quit it, and app nap's off, or there'd be no notifications. chezmoi's `com.jujhaarb.stormchat` starts it at login, hidden
  - no title bar, as the space is how it's opened and closed
  - its database key is in the login keychain. the newer one is only for apps signed by an apple team
  - its database is in `~/Library/Application Support`, not loose in `~/Library`
- it's built here and not by ci, as only this mac can sign it
- it opens over whatever workspace i'm on, blurred behind it: one of stormd's spaces (`docs/stormd.md` in stormtools), and stormrift leaves it alone. right ⌘ `o c`, again hides it

## updating

- put the new version in `UPSTREAM`, run `./prepare.sh`, push
- if a patch no longer fits, `prepare.sh` stops with the conflict in `build/`. fix it there, then `git -C build diff HEAD -- <files> > patches/<name>.patch`
- only what's in `UPSTREAM` gets built, nothing updates by itself

## releases

- a push to main tests, signs and publishes it (`.github/workflows/build.yml`), the version code is the run number
- `jsbaasi/fdroid` is shared with stormreader, `fdroid/publish.sh` adds to what's there. its `config.yml` is a copy of stormreader's
- github takes 100 MB a file, so it's 64 bit arm only and its native libraries are compressed. the build stops if it's over
- signing key: `Stormchat release key` in rbw, the notes are the `.p12` in base64. without it the app on my phone can't be updated, only reinstalled
- this repo is public as the licence (agpl) asks for the source of a published build

## decisions

- app id is `fr.stormblessed.chat`, so it can be installed next to fluffychat
- signing in goes back to `fr.stormblessed.chat.auth:/login`. it has to start with the site's name backwards, matrix asks for that. every address it gives, the logo's too, has to be on `chat.stormblessed.fr` or the server refuses to sign in
- push is unifiedpush only, there's no google in the build
