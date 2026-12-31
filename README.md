<div align="center">

# custom-package-flake

Personal Nix flake providing ready-to-use desktop apps, dev tools, and modules for **`x86_64-linux`**.

[![CI](https://github.com/rezwanahmedratul/custom-package-flake/actions/workflows/ci.yml/badge.svg)](https://github.com/rezwanahmedratul/custom-package-flake/actions/workflows/ci.yml)
![Platform](https://img.shields.io/badge/platform-x86__64--linux-blue)
![Nixpkgs](https://img.shields.io/badge/nixpkgs-unstable-7ebae4?logo=nixos&logoColor=white)

</div>

---

## Quick Start

Run any package directly:

```bash
nix run github:rezwanahmedratul/custom-package-flake#zen-browser
```

Or install it into your profile:

```bash
nix profile install github:rezwanahmedratul/custom-package-flake#opencode
```

---

## Packages

### Applications

| Package | Description |
| --- | --- |
| `ab-download-manager` | Fast, modern download manager |
| `altersend` | Cross-platform file transfer app |
| `brave-origin` | Brave Origin browser |
| `fladder` | Jellyfin media client |
| `opencode` | Terminal AI coding agent |
| `teledrive` | Unlimited cloud storage powered by Telegram |

### Antigravity

| Package | Description |
| --- | --- |
| `google-antigravity` | Antigravity 2.0 (FHS) |
| `google-antigravity-no-fhs` | Antigravity 2.0 (no FHS) |
| `google-antigravity-ide` | Antigravity IDE (FHS) |
| `google-antigravity-ide-no-fhs` | Antigravity IDE (no FHS) |
| `google-antigravity-cli` | Antigravity CLI (`agy`) |

### T3 Code

| Package | Description |
| --- | --- |
| `t3code` | Desktop app (`stable`) |
| `t3code-appimage` | AppImage fallback (`stable`) |
| `t3` | Standalone headless CLI (`stable`) |
| `t3code-nightly` | Desktop app (`nightly`) |
| `t3code-appimage-nightly` | AppImage fallback (`nightly`) |
| `t3-nightly` | Standalone headless CLI (`nightly`) |

### Zen Browser

| Package | Description |
| --- | --- |
| `zen-browser` | Zen Browser `beta` (wrapped) |
| `zen-browser-unwrapped` | Zen Browser `beta` (unwrapped) |
| `zen-twilight` | Zen Browser `twilight` (wrapped) |
| `zen-twilight-unwrapped` | Zen Browser `twilight` (unwrapped) |

---

## Usage with Flakes

### 1. Add the input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    custom-packages.url = "github:rezwanahmedratul/custom-package-flake";
  };
}
```

### 2. Install packages (NixOS)

```nix
{ custom-packages, ... }:
let
  customPkgs = custom-packages.packages.x86_64-linux;
in
{
  environment.systemPackages = [
    customPkgs.zen-browser
    customPkgs.t3code
    customPkgs.opencode
    customPkgs.ab-download-manager
  ];
}
```

### 3. Use the modules

| Module | Flake Output |
| --- | --- |
| **NixOS — T3 Code** | `custom-packages.nixosModules.t3code` *(alias: `default`)* |
| **Home Manager — Zen Beta** | `custom-packages.homeModules.zen-browser` *(alias: `default`)* |
| **Home Manager — Zen Twilight** | `custom-packages.homeModules.zen-twilight` |

<details>
<summary><b>Home Manager example (Zen Browser)</b></summary>

```nix
{ custom-packages, ... }:
{
  imports = [
    custom-packages.homeModules.zen-browser
  ];

  programs.zen-browser.enable = true;
}
```

</details>

<details>
<summary><b>NixOS example (T3 Code module)</b></summary>

```nix
{ custom-packages, ... }:
{
  imports = [
    custom-packages.nixosModules.t3code
  ];
}
```

</details>

---

<div align="center">
<sub>Note: <code>nixpkgs</code> is evaluated with <code>config.allowUnfree = true</code>.</sub>
</div>
