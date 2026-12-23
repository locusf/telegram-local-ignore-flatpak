#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

if [[ ! ${QUIETCHAT_OWNER_ID:-} =~ ^[1-9][0-9]{0,14}$ ]] || (( QUIETCHAT_OWNER_ID > 281474976710655 )); then
    echo "Set QUIETCHAT_OWNER_ID to your numeric Telegram user ID, not your API ID." >&2
    exit 1
fi
owner_hash=$(printf '%s' "$QUIETCHAT_OWNER_ID" | sha256sum | cut -d' ' -f1)
unset QUIETCHAT_OWNER_ID

if [[ ! ${TDESKTOP_API_ID:-} =~ ^[1-9][0-9]{0,9}$ ||
      ! ${TDESKTOP_API_HASH:-} =~ ^[0-9a-fA-F]{32}$ ]]; then
    echo "Set TDESKTOP_API_ID and TDESKTOP_API_HASH from https://my.telegram.org/apps" >&2
    exit 1
fi

umask 077
set -C
printf 'set(TDESKTOP_API_ID "%s" CACHE STRING "")\nset(TDESKTOP_API_HASH "%s" CACHE STRING "")\nset(QUIETCHAT_OWNER_SHA256 "%s" CACHE STRING "")\n' \
    "$TDESKTOP_API_ID" "$TDESKTOP_API_HASH" "$owner_hash" > api.cmake
trap 'rm -f -- api.cmake' EXIT
unset TDESKTOP_API_ID TDESKTOP_API_HASH

id=io.github.locusf.QuietChat
flatpak-builder --user --install-deps-from=flathub --force-clean \
    --repo=repo build "$id.yml"
flatpak build-bundle repo QuietChat.flatpak "$id" stable
