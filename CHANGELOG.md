# Changelog

## 0.2.1

- Accept empty Omarchy plugin lists during setup and status while still refusing
  actual unowned SwiftWall references.
- Allow a bounded discovery check to settle after the Omarchy rescan before the
  single optional widget enable request.
- Allow a fresh install with newly selected folders to reconcile retained
  carousel state. Keep the exact original state for rollback and continue to
  verify strict preservation when reusing an existing configuration.
- Report the original setup failure and its phase alongside the recovery result
  and backup path.
- Recover from accidental leading spaces or tabs on pasted folder paths in the
  interactive installer.
- Preserve the remaining countdown through Pause and Resume in the same daemon
  session when the wallpaper and schedule are unchanged.
- Show the daemon’s frozen countdown and a pause icon in the bar and panel
  without running the countdown timer while paused.
- Label the picker’s directory confirmation **Use this folder**, show the full
  returned path and counts, and keep folders with no directly eligible images
  out of the panel draft.

- Document the verified prebuilt terminal install and the v0.2.0 cold-shell migration.

## 0.2.0

- Added the Omarchy widget, protocol-1 IPC settings, and verified prebuilt local
  installation and maintenance bundles. [Publication record](docs/PUBLICATION_0.2.0.md)
