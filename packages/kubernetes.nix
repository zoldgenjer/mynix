# modules/kubernetes.nix
{
  config,
  lib,
  pkgs,
  ...
}: {
  environment.systemPackages = [
    # Kubernetes CLI & Tools
  ];

  # Minikube for local development
  virtualisation = {
    docker = {
      enable = true;
      autoPrune = {
        enable = true;
      };
      daemon.settings = {
        features = {"buildkit" = true;};
      };
    };

    # Option 1: Minikube
    # minikube.enable = true;

    # Option 2: Kind
    # packages = [ kind ];

    # Option 3: K3s for lightweight cluster
    # k3s.enable = true;
  };
}
