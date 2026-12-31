{inputs, ...}: {
  imports = [inputs.treefmt-nix.flakeModule];

  perSystem = {pkgs, ...}: {
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        alejandra.enable = true;
        shfmt.enable = true;
      };
      settings.formatter.shfmt.options = ["-i" "2"];
    };
  };
}
