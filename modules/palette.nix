# To change themes: replace the colors under `dark` and `light`, pick an
# `accent`, and point `themes` at matching named themes for the apps that
# take a theme by name instead of by color.
{ lib, config, ... }:
let
  inherit (lib) mkOption types;

  color = types.strMatching "#[0-9A-Fa-f]{6}";
  colors = names: lib.genAttrs names (_: mkOption { type = color; });
  accents = [ "red" "orange" "yellow" "green" "aqua" "blue" "purple" ];

  # A background ramp, darkest to lightest in dark mode (the reverse in light).
  ramp = types.submodule {
    options = colors [ "bg_dim" "bg0" "bg1" "bg2" "bg3" "bg4" "bg5" "bg_visual" ];
  };
  variant = types.submodule {
    options = colors ([ "fg" "grey0" "grey1" "grey2" ] ++ accents) // {
      hard = mkOption { type = ramp; };
      medium = mkOption { type = ramp; };
    };
  };
  terminal = types.submodule {
    options = colors [ "foreground" "background" "cursor" "cursorText" "selectionFg" "selectionBg" ] // {
      normal = mkOption { type = types.submodule { options = colors ansi; }; };
      bright = mkOption { type = types.submodule { options = colors ansi; }; };
    };
  };
  ansi = [ "black" "red" "green" "yellow" "blue" "magenta" "cyan" "white" ];

  p = config.palette;
in
{
  options.palette = {
    name = mkOption { type = types.str; };
    accent = mkOption {
      type = types.enum accents;
      description = "Accent color: focus borders and highlights.";
    };
    dark = mkOption { type = variant; };
    light = mkOption { type = variant; };
    paper = mkOption { type = color; description = "Note-taking page color (Xournal++)."; };
    terminal = {
      dark = mkOption { type = terminal; };
      light = mkOption { type = terminal; };
    };
    themes = mkOption {
      type = types.lazyAttrsOf types.raw;
      description = "Named themes for apps that take a theme rather than colors.";
    };
  };

  config.palette = {
    name = "Everforest";
    accent = "green";

    # sainnhe/everforest
    dark = {
      fg = "#D3C6AA";
      red = "#E67E80";
      orange = "#E69875";
      yellow = "#DBBC7F";
      green = "#A7C080";
      aqua = "#83C092";
      blue = "#7FBBB3";
      purple = "#D699B6";
      grey0 = "#7A8478";
      grey1 = "#859289";
      grey2 = "#9DA9A0";
      hard = {
        bg_dim = "#1E2326"; bg0 = "#272E33"; bg1 = "#2E383C"; bg2 = "#374145";
        bg3 = "#414B50"; bg4 = "#495156"; bg5 = "#4F5B58"; bg_visual = "#4C3743";
      };
      medium = {
        bg_dim = "#232A2E"; bg0 = "#2D353B"; bg1 = "#343F44"; bg2 = "#3D484D";
        bg3 = "#475258"; bg4 = "#4F585E"; bg5 = "#56635F"; bg_visual = "#543A48";
      };
    };
    light = {
      fg = "#5C6A72";
      red = "#F85552";
      orange = "#F57D26";
      yellow = "#DFA000";
      green = "#8DA101";
      aqua = "#35A77C";
      blue = "#3A94C5";
      purple = "#DF69BA";
      grey0 = "#A6B0A0";
      grey1 = "#939F91";
      grey2 = "#829181";
      hard = {
        bg_dim = "#F2EFDF"; bg0 = "#FFFBEF"; bg1 = "#F8F5E4"; bg2 = "#F2EFDF";
        bg3 = "#EDEADA"; bg4 = "#E8E5D5"; bg5 = "#BEC5B2"; bg_visual = "#F0F2D4";
      };
      medium = {
        bg_dim = "#EFEBD4"; bg0 = "#FDF6E3"; bg1 = "#F4F0D9"; bg2 = "#EFEBD4";
        bg3 = "#E6E2CC"; bg4 = "#E0DCC7"; bg5 = "#BDC3AF"; bg_visual = "#EAEDC8";
      };
    };

    # Not an Everforest color: the cream your Xournal++ pages use.
    paper = "#F6E3CF";

    terminal = {
      dark = with p.dark; {
        foreground = fg;
        background = hard.bg0;
        cursor = fg;
        cursorText = hard.bg1;
        selectionFg = grey2;
        selectionBg = hard.bg4;
        normal = {
          black = medium.bg1; red = red; green = green; yellow = yellow;
          blue = blue; magenta = purple; cyan = aqua; white = grey1;
        };
        bright = p.terminal.dark.normal // { black = grey1; white = grey2; };
      };
      light = with p.light; {
        foreground = fg;
        background = hard.bg0;
        cursor = fg;
        cursorText = hard.bg1;
        selectionFg = fg;
        selectionBg = hard.bg_visual;
        normal = {
          black = fg; red = red; green = green; yellow = yellow;
          blue = blue; magenta = purple; cyan = aqua; white = hard.bg3;
        };
        bright = p.terminal.light.normal // { black = grey2; white = hard.bg5; };
      };
    };

    themes = {
      # An addons.mozilla.org theme: release Firefox only loads signed ones.
      firefox = {
        id = "{85d627f6-d0bd-4bf7-892b-705aeb81c86c}";
        slug = "everforest-dark-hard-theme";
      };
      # From the marketplace extension jarith.everforest-night-vscode.
      vscode = "Everforest Night Hard";
      # everforest-gtk-theme has no blue variant, so blue uses Teal. Unused
      # until the GTK theme is set from Nix instead of nwg-look.
      gtk = {
        name = "Everforest-${{
          red = "Red"; orange = "Orange"; yellow = "Yellow"; green = "Green";
          aqua = "Teal"; blue = "Teal"; purple = "Purple";
        }.${p.accent}}-Dark";
        package = pkgs: pkgs.everforest-gtk-theme;
      };
    };
  };
}
