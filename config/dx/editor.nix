{pkgs, ...}:
{

  home.packages = [
    pkgs.opencode
    pkgs.zed-editor
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      ls = "eza -l";
      op = "opencode";
      nix-template = "cp -r ~/.templates/nix-basic/* . ";
    };
  };

  programs.direnv.enable = true;
   programs.wezterm = {
      enable = true;
      extraConfig = ''
        local wezterm = require 'wezterm'
        return {
          font = wezterm.font("JetBrainsMono Nerd Font"),
          color_scheme = "Tokyo Night",
          window_padding = {
            left = 0,
            right = 0,
            top = 0,
            bottom = 0
          },
          default_prog = { "${pkgs.zellij}/bin/zellij" },
        }
      '';
    };

   programs.helix = {
      enable = true;
      defaultEditor = true;
      settings = {
        theme = "tokyonight";
        editor = {
          line-number = "relative";
          cursorline = true;
          color-modes = true;
          cursor-shape = {
            insert = "bar";
            normal = "block";
            select = "underline";
          };
          indent-guides.render = true;
        };
        keys.normal = {
          "C-h" = "no_op";
          "C-j" = "no_op";
          "C-k" = "no_op";
          "C-l" = "no_op";
        };
      };
      languages = {
        language = [
          {
            name = "nix";
            scope = "source.nix";
            file-types = ["nix"];
            language-servers = ["nixd"];
            formatter = {
              command = "${pkgs.alejandra}/bin/alejandra";
            };
            auto-format = true;
          }
        ];
      };
    };

    # Zellij
    programs.zellij = {
      enable = true;
      enableBashIntegration = true;
      settings = {
        theme = "catppuccin-macchiato";
        default_layout = "compact";
        pane_frames = false;

    # Pindahkan keybinds ke dalam blok keybinds
    keybinds = {
      # Unbind bisa dilakukan di sini (jika didukung HM) 
      # atau kita definisikan per mode
      normal = {
        "bind \"Ctrl g\"" = { SwitchToMode = "Locked"; };
        "bind \"Ctrl p\"" = { SwitchToMode = "Pane"; };
        "bind \"Alt n\"" = { NewPane = {}; };
        "bind \"Alt h\"" = { MoveFocusOrTab = "Left"; };
        "bind \"Alt Left\"" = { MoveFocusOrTab = "Left"; };
      };

      pane = {
        "bind \"h\"" = { MoveFocus = "Left"; };
        "bind \"l\"" = { MoveFocus = "Right"; };
        "bind \"j\"" = { MoveFocus = "Down"; };
        "bind \"k\"" = { MoveFocus = "Up"; };
        "bind \"n\"" = { NewPane = {}; };
        "bind \"x\"" = { CloseFocus = {}; };
        "bind \"f\"" = { ToggleFocusFullscreen = {}; };
        "bind \"z\"" = { TogglePaneFrames = {}; };
        "bind \"p\"" = { SwitchToMode = "Normal"; };
      };

      locked = {
        "bind \"Ctrl g\"" = { SwitchToMode = "Normal"; }; # Gunakan N besar (Normal)
      };
    };

    # Plugins (Zellij 0.40.0+ menggunakan struktur ini)
    plugins = {
      filepicker = { location = "zellij:filepicker"; };
      zellij-pane-tracker = { location = "file:/home/zoldgenjer/.config/zellij/plugins/zellij-pane-tracker.wasm"; };
      monocle = { location = "file:/home/zoldgenjer/.config/zellij/plugins/monocle.wasm"; };
    };
  };
  };

# Layout tetap di xdg.configFile karena HM belum punya abstraksi khusus untuk layout
xdg.configFile."zellij/layouts/work.kdl".text = ''
  layout {
      pane size=1 borderless=true {
          plugin location="zellij:tab-bar"
      }
      pane edit="." 
      pane size=10
      pane size=2 borderless=true {
          plugin location="zellij:status-bar"
      }
  }
'';
    
}
