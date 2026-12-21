#!/bin/sh -e

VERSION=5.4.16

# Only seed the default config on a fresh install. If a previous version
# directory exists, leave it to ctbrec to copy and migrate it; seeding here
# makes the app see the current version directory and skip the migration.
if ! [ -f "${HOME}/.config/ctbrec/$VERSION/server.json" ]; then
    previous=$(find "${HOME}/.config/ctbrec" -mindepth 1 -maxdepth 1 -type d \
        -name '[0-9]*' ! -name '*_backup_*' ! -name "$VERSION" \
        -print -quit 2>/dev/null || true)
    if [ -z "$previous" ]; then
        mkdir -p "${HOME}/.config/ctbrec/$VERSION"
        cp "${HOME}/server/server.json" "${HOME}/.config/ctbrec/$VERSION"
    fi
fi

if ! [ -f "${HOME}/server/ffmpeg/ffmpeg" ]; then
    ln -s "$(which ffmpeg)" "${HOME}/server/ffmpeg/ffmpeg"
fi

cd "${HOME}/server"
exec java -Xmx1024m \
     -cp "ctbrec-server-$VERSION-final.jar" \
     -Dctbrec.config=server.json \
     ctbrec.recorder.server.HttpServer

