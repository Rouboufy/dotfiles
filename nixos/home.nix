{ config, pkgs, ... }:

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
  xdg.configFile = {
    "nvim".source = link "config/nvim";
    "alacritty/alacritty.toml".source = link "config/alacritty/alacritty.toml";
  };

  home.file = {
    ".emacs.d".source = link "config/emacs";
    "Walls".source = link "wallpapers";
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

    # Fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    nerd-fonts.iosevka-term
    noto-fonts
    noto-fonts-cjk-sans

    #Apps
    rofi
    alacritty
  ];

}
