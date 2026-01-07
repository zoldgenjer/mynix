{config, pkgs, lib,...}:
{
  environment.systemPackages = [
    pkgs.nodejs_22
  ];
}
