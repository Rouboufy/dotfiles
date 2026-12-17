{config, pkgs, ...}:

{
  home.username = "roubs";
  home.homeDirectory = "/home/roubs";
  home.stateVerion = "26.11";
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
    noto-fonts
    noto-fonts-cjk-sans

    #Apps
    rofi
    alacritty
  ];

}
