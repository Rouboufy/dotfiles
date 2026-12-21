{ config, pkgs, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  home.username = "roubs";
  home.homeDirectory = "/home/roubs";
  home.stateVersion = "26.11";

  # Symlink mutable configs directly from ~/dotfiles (outside the Nix store
  # so edits apply immediately without rebuilding).
  # programs.neovim may generate a stub init.lua; disable it so our dotfiles
  # init.lua (inside the symlinked nvim dir) is the only one.
  xdg.configFile = {
    "nvim".source = link "config/nvim";
    "nvim/init.lua".enable = lib.mkForce false;
    "alacritty/alacritty.toml".source = link "config/alacritty/alacritty.toml";
  };

  home.file = {
    ".emacs.d".source = link "config/emacs";
    "Walls".source = link "wallpapers";
  };
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.kdePackages.breeze;
    name = "breeze_cursors";
    size = 24;
  };

  fonts.fontconfig.enable = true;
  programs.fish.enable = true;
  programs.neovim.enable = true;
  programs.vscodium.enable = true;
  programs.emacs.enable = true;
  programs.librewolf.enable = true;

  # Git settings
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Rouboufy";
        email = "213021409+Rouboufy@users.noreply.github.com";
      };
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
    };
    ignores = [
      ".DS_Store"
      "*.swp"
      "__pycache__"
    ];
  };
  
  home.packages = with pkgs; [
    # CLI
    gcc
    ripgrep
    fd
    curl
    wget
    uv
    python3
    opencode
    btop
    antigravity-cli
    quickshell

    # Fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.iosevka-term
    noto-fonts
    noto-fonts-cjk-sans

    #Apps
    rofi
    alacritty
    discord
  ];
}
