# SwiftWall v0.2.1

SwiftWall rotates local wallpapers on Omarchy with native controls for Previous,
Next, Pause, Resume and folder settings.

- The verified Linux x86_64 prebuilt archive provides guided terminal setup
  without Cargo, a Rust compiler, a repository clone or sudo.
- Setup handles empty Omarchy plugin arrays, waits briefly for widget discovery,
  and reports the original failure alongside the rollback result.
- Pause freezes the displayed countdown and Resume continues from that value
  within the same daemon session.
- The native picker shows the returned folder and its shallow scan counts before
  Save. Empty folders selected through the picker leave the draft unchanged.

## Installation and upgrade

Use the [versioned terminal procedure](https://github.com/Henniedebruin/swiftwall/blob/main/README.md#install-swiftwall-021) with
`swiftwall-0.2.1-linux-x86_64.tar.gz` and `SHA256SUMS`. Existing v0.2.0
users should follow the [cold-shell migration](https://github.com/Henniedebruin/swiftwall/blob/main/docs/SETUP.md#migrate-from-v020).
It retains config and history and restarts Quickshell between widget generations.
Marketplace-managed files remain under their existing owner until an explicit
migration.

Use the pinned archive digest in the current upstream README before extraction
or execution. The published SHA256SUMS is supplementary.

## Measured footprint

Native 30-second samples on a single Omarchy desktop recorded zero daemon CPU
runtime and zero scheduled slices while idle, both running and paused. Short
fixture measurements reported roughly 0.7–1.9 MiB daemon RSS using
`/proc/<pid>/smaps_rollup`. Scheduler counters are a proxy for wakeups.
These observations exclude Quickshell and transient chooser/installer processes.
Collection size and activity can increase memory and CPU usage.

The Omarchy Marketplace listing retains **Manual setup**. The widget depends on
a separate user daemon and systemd user unit.
