#!/usr/bin/sh
set -eu

SRC="$HOME/camera/"
DEST="r5ne@shmix:~/camera/"

# Safety check: abort if source directory is missing or empty
# so an unmounted drive can't trigger --delete-delay against shmix.
if [ ! -d "$SRC" ]; then
    printf 'Source directory missing: %s — aborting\n' "$SRC" >&2
    exit 1
fi

if [ -z "$(find "$SRC" -mindepth 1 -maxdepth 1 -print -quit)" ]; then
    printf 'Source directory empty: %s — aborting\n' "$SRC" >&2
    exit 1
fi

rsync -avh --info=progress2 \
    --delete-delay \
    --exclude='*.db' \
    --exclude='*.db-*' \
    --exclude='.dtrash/' \
    --exclude='.stfolder' \
    --exclude='.stignore' \
    --exclude='.stversions/' \
    "$@" \
    -- "$SRC" "$DEST"

