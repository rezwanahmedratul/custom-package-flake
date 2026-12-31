# Custom Package Flake

Personal Nix flake combining selected packages and modules into a single self-contained `x86_64-linux` repository.

## Language

**Vendored Package**:
A package whose Nix definition, source manifest, and update script live directly inside this repository rather than being pulled from another package flake.
_Avoid_: External package, wrapped flake, subflake

**Supported Platform**:
`x86_64-linux`, the sole Nix system architecture built and exported by this flake.
_Avoid_: All systems, multi-arch

**Release Channel**:
A tracked upstream stream for a multi-channel package (for example, T3 Code `stable` and `nightly`, or Zen Browser `beta` and `twilight`).
_Avoid_: Branch, track

**Source Manifest**:
A committed `sources.json` file recording pinned versions, download URLs, and SRI `sha256` hashes for a **Vendored Package** that tracks multiple **Release Channels** or addons.
_Avoid_: Lockfile, metadata JSON

**Twilight Mirror**:
An immutable GitHub Release asset hosted directly in this repository for a Zen Browser `twilight` snapshot, tagged `<version>-<timestamp>-<hash12>`, insulating builds from upstream's overwritten `twilight-1` tag.
_Avoid_: Upstream twilight tag, external mirror

**Update PR**:
An automated pull request opened by a scheduled GitHub Actions workflow using `GH_PAT` with squash auto-merge enabled.
_Avoid_: Direct push, bot commit
