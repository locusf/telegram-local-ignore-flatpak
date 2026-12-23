# QuietChat Flatpak

QuietChat is an **unofficial** fork of [Telegram Desktop 7.5.4](https://github.com/telegramdesktop/tdesktop/releases/tag/v7.5.4).
It installs as `io.github.locusf.QuietChat`, separate from the official
Flatpak. Sign in separately; do not copy a running client's session files.

Only the configured production Telegram account can sign in or reopen a
saved session. Set `QUIETCHAT_OWNER_ID` to your numeric Telegram **user ID**,
not your phone number, username, GitHub ID or Telegram API ID. Use the same
value for Android. To find the ID, export your account information as JSON
in Telegram Desktop and read `personal_information.user_id` in `result.json`.
Keep the export private. Changing the owner requires rebuilding. This controls
account access in the unmodified client, not downloads. A public binary can
be inspected or modified and contains a hash of the owner ID.

## Install from the signed Flatpak repository

After the first successful [publication](#publish-a-release), install the
x86-64 stable build and configure its update source in one command:

```bash
flatpak --user install --from https://locusf.github.io/telegram-local-ignore-flatpak/QuietChat.flatpakref
flatpak run io.github.locusf.QuietChat
```

The remote descriptor is `https://locusf.github.io/telegram-local-ignore-flatpak/QuietChat.flatpakrepo`.
The GitHub source repository itself is not a Flatpak remote.

## Ignore a user

Open a user's profile menu and choose **Ignore locally**. Choose **Stop
ignoring locally** to undo it. Alternatively, open **Settings > Privacy and
Security > Locally ignored users**. Enter positive numeric user IDs separated
by commas, spaces or newlines, then save. Remove an ID to restore messages
and replies, or clear the field to restore everyone.

The list is local to this account and device. It hides incoming messages from
ignored users and direct replies to them, including previews and new message
notifications. Replies are filtered once Telegram identifies the original
sender. Your own messages and replies to other participants stay visible,
even in the same thread. Forwards match the sender, not the original author.
Chat and topic rows subtract identified ignored messages and direct replies
from unread counts and @ badges. Unloaded messages can still count until
Telegram provides the sender information.

This does not delete messages, block people, change unread counts on Telegram
or filter calls, service events, pasted quotes or exports. It is not a
privacy boundary.

## Build and install

Use a Linux host with Bash, Flatpak, flatpak-builder, internet access and
enough space to compile Qt, WebRTC, Rust dependencies and Telegram Desktop.
Register your own application at [my.telegram.org/apps](https://my.telegram.org/apps).
Run these commands from this directory in Bash:

```bash
flatpak --user remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
(
  read -rp 'Telegram API ID: ' TDESKTOP_API_ID
  read -rsp 'Telegram API hash: ' TDESKTOP_API_HASH
  echo
  read -rp 'Your numeric Telegram user ID: ' QUIETCHAT_OWNER_ID
  export TDESKTOP_API_ID TDESKTOP_API_HASH QUIETCHAT_OWNER_ID
  ./build.sh
)
flatpak --user install ./QuietChat.flatpak
flatpak run io.github.locusf.QuietChat
```

The builder installs the SDK and runtime from Flathub, replaces the scratch
directory `build/`, and exports both `QuietChat.flatpak` and a local Flatpak
repository in `repo/`. The script removes the temporary `api.cmake` on exit.
Keep build caches and outputs private: the client binary embeds the API
credentials. Never commit them or publish your personal build.

For local updates, **instead of installing the bundle**, use the repository
you built yourself. It is unsigned; only use these commands with a trusted
local directory. Keep the directory at the same path.

```bash
flatpak --user remote-add --no-gpg-verify quietchat-local "file://$PWD/repo"
flatpak --user install quietchat-local io.github.locusf.QuietChat//stable
# After rebuilding:
flatpak --user update io.github.locusf.QuietChat
```

## Publish a release

Maintainers only: this publishes the app **publicly**, including the Telegram
API credentials embedded in the binary. Use an application registered for
distribution, not personal test credentials.

1. Set [Pages > Build and deployment > Source](https://github.com/locusf/telegram-local-ignore-flatpak/settings/pages)
   to **GitHub Actions**.
2. Add `QUIETCHAT_OWNER_ID`, `TDESKTOP_API_ID` and `TDESKTOP_API_HASH` as [Actions secrets](https://github.com/locusf/telegram-local-ignore-flatpak/settings/secrets/actions).
3. Add `FLATPAK_SIGNING_KEY`, an ASCII-armored, dedicated, passphrase-free
   GPG signing key. Keep a secure backup and reuse it for every release so
   installed clients can verify updates. Never use a personal signing key.
4. Run [Publish QuietChat Flatpak](https://github.com/locusf/telegram-local-ignore-flatpak/actions/workflows/publish.yml)
   from `main` using **Run workflow**. It does not run on pushes or pull
   requests. For more build capacity, set the `FLATPAK_RUNNER` Actions
   variable to a larger disposable Ubuntu x86-64 runner label with sudo
   and Flathub access. The default is `ubuntu-24.04`.

For step 3, run this **once** on a trusted Linux machine with GnuPG and the
GitHub CLI signed in as the repository owner. It sends the dedicated key to
GitHub Actions without printing it or adding it to the repository:

```bash
(
  set -euo pipefail
  export GNUPGHOME="$HOME/.quietchat-signing"
  mkdir -m 700 "$GNUPGHOME"
  gpg --batch --passphrase '' --quick-generate-key 'QuietChat Flatpak' rsa3072 sign 0
  gpg --armor --export-secret-keys 'QuietChat Flatpak' |
    gh secret set FLATPAK_SIGNING_KEY --repo locusf/telegram-local-ignore-flatpak
)
```

## Source

The manifest is based on [Flathub's packaging](https://github.com/flathub/org.telegram.desktop/tree/409659032b4c93da36d4f058f4228faf7543b111).
It fetches the official source at `be80088b699f1e9e3f1a1c1f9cc7302d97978441`
and applies `local-ignore.patch`, matching the [QuietChat client fork](https://github.com/locusf/tdesktop/tree/e5d0d4dac9f69aba03e70201580a603f0791cf65).
No checkout of a separate fork is required.
For a client checkout, apply the patch with `git apply` at that commit.
With `DESKTOP_APP_TEST_APPS=ON`, build and run `test_local_ignore` to check
owner-only access, ID parsing, direct replies, badge counts and user/channel ID separation.

The client changes follow Telegram Desktop's [GPLv3 license](https://github.com/telegramdesktop/tdesktop/blob/v7.5.4/LICENSE)
and [OpenSSL exception](https://github.com/telegramdesktop/tdesktop/blob/v7.5.4/LEGAL).
