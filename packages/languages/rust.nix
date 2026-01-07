{config, lib, pkgs, ...}:
{
  environment.systemPackages = [
    pkgs.rustc
    pkgs.rust-analyzer
    pkgs.cargo
    pkgs.rustup
    pkgs.rust-motd
  ];
}
