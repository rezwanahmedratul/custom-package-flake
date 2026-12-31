# Mirror Zen Browser Twilight releases in this repository

Zen Browser's upstream `twilight-1` release tag is overwritten in place, and `0xc000022070/zen-browser-flake` solves that by mirroring each snapshot to its own GitHub Releases. To keep `twilight` working if `0xc000022070/zen-browser-flake` is deleted, this repository mirrors the `x86_64-linux` Twilight tarball into its own GitHub Releases using an immutable `<version>-<timestamp>-<hash12>` tag before updating `packages/zen-browser/sources.json` to point to that release URL.

## Considered Options

- **Keep pointing at `0xc000022070/zen-browser-flake` releases**: Rejected because deleting that repository breaks `twilight`.
- **Point directly at upstream `twilight-1`**: Rejected because the moving URL causes hash mismatches whenever upstream rebuilds before the updater runs.
- **Drop `twilight` and keep only `beta`**: Rejected because `twilight` is explicitly required.

## Consequences

- The Zen update workflow needs `GH_PAT` (fine-grained PAT with `Contents: Read and write` and `Pull requests: Read and write`) to publish GitHub Releases, upload release assets, open Update PRs, and enable squash auto-merge.
- Older flake revisions stay reproducible because mirrored release tags are immutable.
- On initial setup, `packages/zen-browser/sources.json` carries no reference to `0xc000022070/zen-browser-flake`; the first `workflow_dispatch` run of `update-zen.yml` publishes the initial **Twilight Mirror** directly into this repository.
