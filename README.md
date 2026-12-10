# SwiftWall

**Automatic wallpapers, with native controls in your Omarchy bar.** Choose local
image folders and SwiftWall rotates your wallpaper every five minutes. Pause,
resume, go back or skip ahead from the pop-out panel.

SwiftWall uses Omarchy's existing wallpaper renderer. It does not replace the
backend, modify original images, or require changes to SwiftView.

## Install SwiftWall 0.2.1

From a terminal in your Omarchy session, run the block below as your normal user.
It downloads the exact Linux x86_64 release, checks the archive, and starts guided
setup. You need Python 3.11+, the normal Omarchy/systemd tools, PyGObject/Gio and a
working XDG FileChooser portal. No Cargo, Rust compiler, repository clone or sudo.

```sh
(
  set -eu
  version=0.2.1
  expected_sha256=e72796a3bac37c64439c8d9e1dc06d307f27667883fe1b9bc597cd72816ee303
  archive="swiftwall-$version-linux-x86_64.tar.gz"
  base="https://github.com/Henniedebruin/swiftwall/releases/download/v$version"
  work=$(mktemp -d "$HOME/swiftwall-$version.XXXXXXXX")
  cd "$work"
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --output "$archive" "$base/$archive"
  printf '%s  %s\n' "$expected_sha256" "$archive" | sha256sum --check --strict
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --output SHA256SUMS "$base/SHA256SUMS"
  LC_ALL=C awk -v asset="$archive" '
    NR == 1 && length($1) == 64 && $1 ~ /^[0-9a-f]+$/ &&
      $0 == $1 "  " asset { valid = 1 }
    END { exit !(NR == 1 && valid) }
  ' SHA256SUMS
  sha256sum --check --strict SHA256SUMS
  umask 022
  tar --extract --gzip --file "$archive" --no-same-owner --no-same-permissions
  cd "swiftwall-$version"
  printf 'Keep this setup directory: %s\n' "$PWD"
  ./swiftwall-setup install
)
```

The wizard verifies the extracted inventory before installation. You can also
download both files from [GitHub Releases](https://github.com/Henniedebruin/swiftwall/releases).
Verify the archive against the pinned digest above before extracting or running
anything. The published SHA256SUMS is a supplementary check. A digest pin
identifies the approved bytes if you trust the source of the pin. It does not
authenticate the publisher or provide a signature.

**Already using v0.2.0?** Follow the [migration steps](docs/SETUP.md#migrate-from-v020)
before running the wizard. Marketplace users should read the
[ownership options](docs/SETUP.md#marketplace-managed-widget).

## Everyday use

Click the SwiftWall bar icon to open its controller:

- Previous, Pause/Resume and Next.
- Optional countdown in the bar.
- Add local folders using a native chooser; remove folders from settings without
  deleting images.
- Change the interval or choose Shuffle/Sequential.
- **Save** to apply a draft; **Revert** to discard it.

JPEG, PNG and WebP are supported. Folders are nonrecursive. Shuffle exhausts a bag
before reshuffling and avoids immediate repeats. Manual wallpaper changes reset
the countdown while preserving an explicit pause. Startup preserves the current
wallpaper and starts a full interval. One wallpaper is shared across monitors.
The panel currently omits a total-image-count label; status reports the count.

## Update or remove

From the retained setup folder:

```sh
./swiftwall-setup status
./swiftwall-setup uninstall
```

Uninstall retains your settings and carousel state by default. See
[setup and recovery](docs/SETUP.md) for updates, changed-widget migrations,
and data removal.

## Requirements and safety

- Omarchy/Hyprland on Linux x86_64 with its normal graphical-session environment.
- Python 3.11+, systemd user services, `busctl`, `ss`, `findmnt`.
- For the native folder chooser: PyGObject/Gio (`python-gobject` on Arch) and a
  working XDG Desktop Portal FileChooser backend.
- Existing local wallpaper folders. New network/GVFS/FUSE roots are not supported.

The setup tool installs nothing system-wide, uses no `curl | bash`, checks exact
release checksums and payload inventories, refuses modified/unowned files, creates
verified backups, and uses bounded service/activation readiness checks. Ordinary
failures attempt one recovery. It never silently adopts another installer's plugin
files. Cross-process rollback is manual: there is no automatic cross-process
`rollback` CLI. Whole-process interruption and power loss require inspecting retained
private backups before recovery; never overwrite the current wallpaper with an old
snapshot.

Checksums provide integrity, not an independent publisher signature. Build provenance
and release approval are described in [RELEASES.md](docs/RELEASES.md). The daemon
remains a small native Rust utility; Python setup/picker helpers run only on demand.

## Omarchy Marketplace

[SwiftWall is listed on the Omarchy Plugin Marketplace](https://plugins.omarchy.org/plugin.html?id=io.github.henniedebruin.swiftwall).
Its **Manual setup** label remains appropriate: the marketplace installs a plugin,
not the mandatory Rust daemon and user service. The published prebuilt release helper
simplifies that separate step without Cargo; it does not change official eligibility
or adopt marketplace-owned plugin files. Do not install the same plugin directory
through both Omarchy's Git manager and SwiftWall setup. See the
[marketplace contract review](docs/MARKETPLACE_INSTALLATION.md).

## Development and troubleshooting

- [Setup, updates, uninstall and recovery](docs/SETUP.md)
- [Advanced installation, Cargo and CLI/IPC](docs/ADVANCED_INSTALL.md)
- [v0.2 architecture and limitations](docs/V02.md)
- [Engine file ownership and rollback](packaging/INSTALL.md)
- [Plugin file ownership and rollback](packaging/PLUGIN_INSTALL.md)
- [Historical validation](docs/VALIDATION.md) and [benchmarks](BENCHMARKS.md)

No thumbnails, recursive discovery, per-monitor configuration or replacement
renderer are included. Machine-specific configuration, state, deployment reports,
wallpapers, backups and screenshots are excluded from version control.
