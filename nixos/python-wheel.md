# TO add in configuration.nix

(Note: Make sure options is included in the top line of configuration.nix, like { config, pkgs, options, ... }:. If not, you can omit options.programs.nix-ld.libraries.default ++ and just use libraries = with pkgs; [ ... ];.)

programs.nix-ld = {
  enable = true;
  libraries = options.programs.nix-ld.libraries.default ++ (with pkgs; [
    stdenv.cc.cc.lib # Fixes libstdc++.so.6 (needed by numpy, scipy, etc.)
    zlib             # Needed by many compiled Python wheels
    # Add graphics/audio libs only if you use GUI/game wheels like pygame:
    # SDL2 libGL fontconfig freetype
  ]);
};
