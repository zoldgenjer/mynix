{pkgs, ...}: {
  imports = [
    ./config/dx/editor.nix
  ];
  
  home = {
    homeDirectory = "/home/zoldgenjer";
    stateVersion = "25.11";
    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
    };

    packages = with pkgs; [
      # NEOVIM require
      lazygit
      fd
      ripgrep
      fzf
      lua-language-server
      nil
      pyright
      stylua
      tree-sitter
      black

      wget
      curl
      eza
      gh
      gnutar
      zip
      unzip

      jq
      yq
      hurl
      httpie
      wrk
      vegeta
      alejandra
      cni-plugins

      bat

      # NIX
      nix-bash-completions
      nix-binary-cache
      nix-bisect
      nix-btm
      nix-build-uncached
      nix-bundle
      nix-check-deps
      nix-converter
      nix-deploy
      nix-derivation
      nix-diff
      nix-direnv
      nix-doc
      nix-du
      xdot
      dot-language-server
      zgrviewer
      nix-eval-jobs
      nix-fast-build
      nix-forecast
      nix-generate-from-cpan
      nix-health
      nix-heuristic-gc
      nix-index-unwrapped
      nix-info
      nix-info-tested
      nix-init
      nix-inspect
      nix-tree
      nurl
      nixd
      nixfmt
      nixfmt-rfc-style
      nixfmt-tree
      statix
      deadnix
      nh
      cachix
      devenv
      direnv
      deploy-rs

      ngrok

      # Reporting
      pandoc
      syft
      hyperfine
    ];
  };
  

  programs = {
    git.enable = true;
    obsidian.enable = true;
  };
}
