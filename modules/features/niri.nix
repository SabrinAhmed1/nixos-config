{ self, inputs, config, ... }: {
  flake.nixosModules.niri = { pkgs, lib, config, ... }: {
    programs.niri = {
      enable = true;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.myNiri;
    };
  };

  perSystem = { pkgs, lib, self', ... }: let
    # With external monitors connected, closing the lid makes niri turn off the laptop
    # screen and move its workspaces to another monitor, but that monitor keeps showing
    # its own workspace. Focus the window you were last using so it comes into view.
    focusLastWindow = pkgs.writeShellApplication {
      name = "niri-focus-last-window";
      runtimeInputs = [ pkgs.niri pkgs.jq ];
      text = ''
        id=$(niri msg -j windows | jq -r '
          map(select(.focus_timestamp != null))
          | max_by([.focus_timestamp.secs, .focus_timestamp.nanos])
          | select(. != null and (.is_focused | not))
          | .id')
        if [ -n "$id" ]; then
          niri msg action focus-window --id "$id"
        fi
      '';
    };
  in {
    packages.myNiri = inputs.wrapper-modules.wrappers.niri.wrap {
      inherit pkgs; 
      settings = {
        xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

        # Square corners: ask apps to drop their own rounded title bars, and
        # keep niri's window corners (and so the focus ring) at 0.
        prefer-no-csd = true;
        window-rules = [
          { geometry-corner-radius = 0; }
        ];
        spawn-at-startup = [
          [ (lib.getExe pkgs.kanshi) "-c" "${./kanshi.conf}" ]
          [ (lib.getExe self'.packages.myNoctalia) ]
        ];

        outputs = {
          "eDP-1" = {
            scale = 1.5;
          };
        };
        
        switch-events = {
          tablet-mode-on.spawn = ["sh" "-c" "wvkbd-mobintl --hidden --auto & iio-niri listen"];
          tablet-mode-off.spawn = ["pkill" "wvkbd|iio-niri"];
          lid-close.spawn = [ (lib.getExe focusLastWindow) ];
        };

        input = {
          focus-follows-mouse = {};

          keyboard = {
            xkb = {
              layout = "us";
            };
            repeat-rate = 40;
            repeat-delay = 250;
          };

          touchpad = {
            natural-scroll = {};
            tap = {};
            click-method = "clickfinger";
          };

          mouse = {
            accel-profile = "flat";
          };
        };

        layout = {
          gaps = 5;

          focus-ring = {
            width = 2;
            active-color = config.palette.dark.${config.palette.accent};
          };

          # Sizes that Mod+Ctrl+H/J/K/L step through
          preset-column-widths = [
            { proportion = 1.0 / 8.0; }
            { proportion = 1.0 / 4.0; }
            { proportion = 1.0 / 2.0; }
            { proportion = 3.0 / 4.0; }
            { proportion = 1.0; }
          ];
          preset-window-heights = [
            { proportion = 1.0 / 4.0; }
            { proportion = 1.0 / 2.0; }
            { proportion = 3.0 / 4.0; }
            { proportion = 1.0; }
          ];
        };

        binds = {
          "Mod+Return".spawn-sh = (lib.getExe self'.packages.myKitty);
          "Mod+Q".close-window = {};
          "Mod+S".spawn-sh = "${lib.getExe self'.packages.myNoctalia} msg panel-toggle launcher";
          "Mod+F".maximize-column = {};
          "Mod+G".fullscreen-window = {};
          "Mod+Shift+F".toggle-window-floating = {};
          "Mod+Shift+Slash".show-hotkey-overlay = {};
          "Mod+Shift+P".power-off-monitors = {};

          "Mod+C".center-column = {};
          "Mod+H".focus-column-left = {};
          "Mod+L".focus-column-right = {};
          "Mod+K".focus-window-up = {};
          "Mod+J".focus-window-down = {};

          "Mod+Left".focus-column-left = {};
          "Mod+Right".focus-column-right = {};
          "Mod+Up".focus-window-up = {};
          "Mod+Down".focus-window-down = {};

          "Mod+Shift+H".move-column-left = {};
          "Mod+Shift+L".move-column-right = {};
          "Mod+Shift+K".move-window-up = {};
          "Mod+Shift+J".move-window-down = {};

          "Mod+1".focus-workspace = "w0";
          "Mod+2".focus-workspace = "w1";
          "Mod+3".focus-workspace = "w2";
          "Mod+4".focus-workspace = "w3";
          "Mod+5".focus-workspace = "w4";
          "Mod+6".focus-workspace = "w5";

          "Mod+Shift+1".move-column-to-workspace = "w0";
          "Mod+Shift+2".move-column-to-workspace = "w1";
          "Mod+Shift+3".move-column-to-workspace = "w2";
          "Mod+Shift+4".move-column-to-workspace = "w3";
          "Mod+Shift+5".move-column-to-workspace = "w4";
          "Mod+Shift+6".move-column-to-workspace = "w5";

          "Mod+Ctrl+H".switch-preset-column-width-back = {};
          "Mod+Ctrl+L".switch-preset-column-width = {};
          "Mod+Ctrl+J".switch-preset-window-height-back = {};
          "Mod+Ctrl+K".switch-preset-window-height = {};
          "Mod+Ctrl+Left".switch-preset-column-width-back = {};
          "Mod+Ctrl+Right".switch-preset-column-width = {};
          "Mod+Ctrl+Down".switch-preset-window-height-back = {};
          "Mod+Ctrl+Up".switch-preset-window-height = {};

          "Mod+WheelScrollDown".focus-column-left = {};
          "Mod+WheelScrollUp".focus-column-right = {};
          "Mod+Ctrl+WheelScrollDown".focus-workspace-down = {};
          "Mod+Ctrl+WheelScrollUp".focus-workspace-up = {};
          "XF86AudioRaiseVolume".spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+";
          "XF86AudioLowerVolume".spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-";
          "XF86AudioMute".spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

          "XF86MonBrightnessUp".spawn-sh = "${lib.getExe self'.packages.myNoctalia} msg brightness-up";
          "XF86MonBrightnessDown".spawn-sh = "${lib.getExe self'.packages.myNoctalia} msg brightness-down";
          
          "Print".screenshot = {};
          "Ctrl+Print".screenshot-screen = {};
          "Alt+Print".screenshot-window = {};

        };
        workspaces = let
          settings = {layout.gaps = 5;};
        in {
          "w0" = settings;
          "w1" = settings;
          "w2" = settings;
          "w3" = settings;
          "w4" = settings;
          "w5" = settings;
        };
        
      };
    };
  };
}
