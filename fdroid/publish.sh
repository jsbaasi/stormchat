#!/usr/bin/env bash
# adds the apk to what the f-droid repo already has, other apps included. runs in ci
set -euo pipefail

work="$RUNNER_TEMP/fdroid"
site="$RUNNER_TEMP/site"
mkdir -p ~/.ssh "$work"
echo "$FDROID_DEPLOY_KEY" > ~/.ssh/fdroid_deploy
chmod 600 ~/.ssh/fdroid_deploy
ssh-keyscan github.com >> ~/.ssh/known_hosts
export GIT_SSH_COMMAND="ssh -i ~/.ssh/fdroid_deploy -o IdentitiesOnly=yes"
git clone --depth 1 "git@github.com:$SITE_REPO.git" "$site"

cp -r "$site/repo" "$site/metadata" "$work/"
cp -r fdroid/config.yml fdroid/config "$work/"
cp fdroid/metadata/*.yml "$work/metadata/"
chmod 600 "$work/config.yml"
echo "$FDROID_KEYSTORE_B64" | base64 -d > "$work/fdroid.p12"
cp build/build/app/outputs/flutter-apk/app-release.apk "$work/repo/${APP_ID}_$GITHUB_RUN_NUMBER.apk"
# the one before stays, to roll back to
ls "$work/repo/${APP_ID}"_*.apk | sort -V | head -n -2 | xargs -r rm

python -m pip install --quiet fdroidserver==2.4.5
(cd "$work" && fdroid update --pretty)

cd "$site"
git checkout --orphan publish
git rm -rq --cached .
rm -rf repo metadata
cp -r "$work/repo" "$work/metadata" .
git add -A
git -c user.name="github-actions[bot]" \
    -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
    commit -qm "Publish $APP_ID $GITHUB_RUN_NUMBER"
# one commit, or the apks pile up. fails if stormreader published in the meantime, run it again then
git push --force-with-lease=main:origin/main origin publish:main
