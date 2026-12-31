{
  pkgs,
  system ? pkgs.stdenv.hostPlatform.system,
}: let
  inherit (pkgs) lib;

  wrapZen = import ./wrap-zen.nix pkgs.wrapFirefox;

  mkZen = name: entry: let
    variant = (builtins.fromJSON (builtins.readFile ./sources.json)).variants.${entry}.${system};
  in
    pkgs.callPackage ./package.nix {
      inherit name variant;
    };

  mkWrapped = unwrapped: wrapperDefaults:
    lib.makeOverridable (
      {
        policies ? {},
        extraPolicies ? {},
        ...
      } @ args:
        wrapZen
        (unwrapped.override {inherit policies extraPolicies;})
        (wrapperDefaults // removeAttrs args ["policies" "extraPolicies"])
    ) {};
in rec {
  zen-browser-unwrapped = mkZen "beta" "beta";
  zen-twilight-unwrapped = mkZen "twilight" "twilight";

  zen-browser = mkWrapped zen-browser-unwrapped {
    icon = "zen-browser";
  };

  zen-twilight = mkWrapped zen-twilight-unwrapped {
    icon = "zen-twilight";
  };
}
