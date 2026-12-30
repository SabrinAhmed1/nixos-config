{ self, inputs, config, ... }:
let
    palette = config.palette;
    d = palette.dark;
    t = palette.terminal.dark;

    # Laid out like kitty-themes' everforest_dark_hard.
    colors = {
        foreground = t.foreground;
        background = t.background;
        selection_foreground = t.selectionFg;
        selection_background = t.selectionBg;
        cursor = t.cursor;
        cursor_text_color = t.cursorText;
        url_color = d.blue;

        active_border_color = d.${palette.accent};
        inactive_border_color = d.hard.bg5;
        bell_border_color = d.orange;

        active_tab_background = d.hard.bg0;
        active_tab_foreground = d.fg;
        inactive_tab_background = d.hard.bg2;
        inactive_tab_foreground = d.grey2;
        tab_bar_background = d.hard.bg1;

        mark1_foreground = d.hard.bg0;
        mark1_background = d.blue;
        mark2_foreground = d.hard.bg0;
        mark2_background = d.fg;
        mark3_foreground = d.hard.bg0;
        mark3_background = d.purple;
    }
    // builtins.listToAttrs (inputs.nixpkgs.lib.imap0 (i: name: {
        name = "color${toString i}";
        value = (if i < 8 then t.normal else t.bright).${name};
    }) (ansi ++ ansi));
    ansi = [ "black" "red" "green" "yellow" "blue" "magenta" "cyan" "white" ];
in {
    flake.nixosModules.kitty = {pkgs, lib, config, ...}: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myKitty
        ];
        
    };

    perSystem = { pkgs, lib, self', ... }: {
        packages.myKitty = inputs.wrapper-modules.wrappers.kitty.wrap {
            inherit pkgs;
            font.name = "Monocraft";
            font.size = 10;
            settings = colors // {
                scrollback_lines = 10000;
                enable_audio_bell = false;
                update_check_interval = 0;
            };
            keybindings = { 
                "ctrl+c" = "copy_or_interrupt";
                "ctrl+f>2" = "set_font_size 20";
            };

            mouseBindings = {
                "ctrl+left click" = "ungrabbed mouse_handle_click selection link prompt";
                "left click" = "ungrabbed no-op";
            };
        };
    };
    
}
