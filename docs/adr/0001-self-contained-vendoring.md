# Vendor all packages instead of referencing source flakes

All eight packages—including `zen-browser` and `t3-code`—are vendored directly into this repository with no flake inputs pointing to `Rishabh5321/custom-packages-flake`, `rezwanahmedratul/t3-flake`, or `0xc000022070/zen-browser-flake`. The repository must continue to evaluate, build, and update even if all three source repositories are deleted; only `nixpkgs`, `home-manager`, `flake-parts`, and `treefmt-nix` remain as flake inputs.

## Considered Options

- **Hybrid (vendor repo1 + `t3-code`, flake input for `zen-browser-flake`)**: Rejected because deleting `0xc000022070/zen-browser-flake` would break evaluation and updates.
- **Re-export all three as flake inputs**: Rejected for the same deletion-resilience requirement and because repo1 bundles many unwanted packages.

## Consequences

- Maintenance of `zen-browser`'s `package.nix`, `hm-module/`, `sources.json`, and update workflow moves into this repository.
- Any release artifact hosted on one of the three source repositories (notably Zen Browser `twilight` mirrors) must be handled locally rather than referenced from the original repo.
