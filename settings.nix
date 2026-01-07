{pkgs, ...}:
{

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    system-features = ["nixos-test" "benchmark" "big-parallel" "kvm"];
    trusted-users = ["root" "zoldgenjer" "hydra-queue-runner"];
    substituters = [
      "https://zoldgenjer-cache-nix.cachix.org"
    ];
    trusted-public-keys = [
      "hydra.nixos.org-1:CNHJZBh9K4tP3EKF6FkkgeVYsS3ohTl+oS0Qa8bezVs="
      "zoldgenjer-cache-nix.cachix.org-1:sqjn6oz73AMyTB+A5nf01ObuIMLxo89hN3slGRGHMh4="
    ];
  };


  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (pkgs.lib.getName pkg) [
      "obsidian"
      "ngrok"
    ];
}
