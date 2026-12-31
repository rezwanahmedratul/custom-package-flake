# custom-package-flake

Self-contained personal Nix flake for `x86_64-linux` (`flake-parts` + `treefmt-nix`, `config.allowUnfree = true`).

All packages are vendored directly inside this repository so builds and updates do not depend on any external custom-package flake. See [GLOSSARY.md](./GLOSSARY.md) and [docs/adr/](./docs/adr/).

## Packages

| Package | Description |
| --- | --- |
| `ab-download-manager` | AB Download Manager |
| `altersend` | AlterSend |
| `brave-origin` | Brave Origin |
| `fladder` | Fladder |
| `opencode` | OpenCode |
| `teledrive` | TeleDrive |
| `t3code` / `t3code-nightly` | T3 Code desktop (`stable` / `nightly`) |
| `t3code-appimage` / `t3code-appimage-nightly` | T3 Code AppImage fallback |
| `t3` / `t3-nightly` | T3 Code standalone headless CLI |
| `zen-browser` / `zen-browser-unwrapped` | Zen Browser `beta` |
| `zen-twilight` / `zen-twilight-unwrapped` | Zen Browser `twilight` (mirrored to this repo's releases) |

## Modules

- **NixOS**: `nixosModules.t3code` (also `nixosModules.default`)
- **Home Manager**: `homeModules.zen-browser` (also `homeModules.default`) and `homeModules.zen-twilight`

## Usage

```nix
{
  inputs = {
    custom-packages.url = "github:<you>/custom-package-flake";
  };

  outputs = { custom-packages, ... }: {
    # Packages:
    # custom-packages.packages.x86_64-linux.zen-browser
    # custom-packages.packages.x86_64-linux.t3code
    # Modules:
    # custom-packages.nixosModules.t3code
    # custom-packages.homeModules.zen-browser
  };
}
```

## Automation Setup

1. Create a fine-grained GitHub Personal Access Token with **Contents: Read and write** and **Pull requests: Read and write** access to this repository.
2. Add it as repository secret **`GH_PAT`**.
3. Enable **Allow auto-merge** in repository Settings → General.
4. Run **Update Zen Browser** once via `workflow_dispatch` to publish the initial **Twilight Mirror** release directly into this repository.

## Development

```bash
nix flake check --no-build
nix fmt
nix eval --json .#packages.x86_64-linux --apply builtins.attrNames
```
