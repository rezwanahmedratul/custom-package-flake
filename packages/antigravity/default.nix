{pkgs}: {
  google-antigravity = pkgs.callPackage ./google-antigravity2.nix {};
  google-antigravity-no-fhs = pkgs.callPackage ./google-antigravity2.nix {useFHS = false;};
  google-antigravity-ide = pkgs.callPackage ./google-antigravity-ide.nix {};
  google-antigravity-ide-no-fhs = pkgs.callPackage ./google-antigravity-ide.nix {useFHS = false;};
  google-antigravity-cli = pkgs.callPackage ./cli.nix {};
}
