{ self, inputs, ... }: {
  perSystem = { pkgs, ... }: {
    # Noctalia v5. Written to $NOCTALIA_CONFIG_HOME/noctalia/settings.toml.
    # Changes made in the Settings app are saved separately in
    # ~/.local/state/noctalia/settings.toml and override these values.
    packages.myNoctalia = inputs.wrapper-modules.wrappers.noctalia.wrap {
      inherit pkgs;
      env = {
        QT_QPA_PLATFORMTHEME = "gtk3";
      };

      settings = {
        accessibility = {
          ui_scale = 0.9;
          font_scale = 0.9;
        };

        shell = {
          font_family = "Minecraft";
          corner_radius_scale = 0.0; # square corners on panels, launcher, notifications, OSD
          circular_avatar = false; # square avatar too
          avatar_path = "/home/sabrin/.face";
          clipboard_enabled = false; # clipboard history was off in v4
          animation.enabled = false;
          shadow.direction = "down_right";
        };

        theme = {
          mode = "dark";
          source = "custom";
          custom_palette = "custom"; # the Everforest palette in `colors` below
          templates.builtin_ids = [ "kitty" "niri" "gtk3" "gtk4" ];
        };

        wallpaper = {
          enabled = true;
          directory = "/home/sabrin/Pictures/Wallpapers";
          fill_mode = "crop";
          transition = [ "fade" "disc" "stripes" "wipe" "pixel" "honeycomb" ];
          transition_duration = 1500;
          edge_smoothness = 0.05;
          transition_on_startup = true;
          automation.enabled = false;
          # v5 doesn't read v4's remembered wallpaper, so name it here
          default.path = "/home/sabrin/Pictures/Wallpapers/studio_ghibli_by_albertov_dbxgvqf.png";
        };

        weather = {
          enabled = true;
          unit = "celsius";
          effects = true;
        };

        notification.background_opacity = 1.0;

        osd = {
          position = "top_right";
          hide_delay_ms = 2000;
          background_opacity = 1.0;
        };

        dock = {
          enabled = true;
          position = "bottom";
          auto_hide = true;
          reserve_space = false; # overlay windows instead of leaving a gap at the bottom
          background_opacity = 1.0;
          # the dock has its own corner settings, not covered by corner_radius_scale
          radius = 0;
          radius_top_left = 0;
          radius_top_right = 0;
          radius_bottom_left = 0;
          radius_bottom_right = 0;
        };

        control_center.shortcuts = [
          { type = "wifi"; }
          { type = "bluetooth"; }
          { type = "notification"; }
          { type = "power_profile"; }
          { type = "caffeine"; }
          { type = "nightlight"; }
        ];

        bar.main = {
          position = "top";
          thickness = 28; # v4 "compact" density
          background_opacity = 0.93;
          margin_ends = 0;
          margin_edge = 0;
          widget_spacing = 6;
          capsule = false;
          # the bar has its own corner settings, not covered by corner_radius_scale
          radius = 0;
          radius_top_left = 0;
          radius_top_right = 0;
          radius_bottom_left = 0;
          radius_bottom_right = 0;
          capsule_radius = 0; # also squares the workspace pills
          dead_zone.actions.right = "panel-toggle control-center";

          start = [ "launcher" "clock" "cpu" "cpu_temp" "ram" "active_window" "media" ];
          center = [ "workspaces" ];
          end = [ "tray" "notifications" "battery" "volume" "brightness" "network" "control-center" ];
        };

        widget = {
          launcher.glyph = "rocket";
          clock = {
            format = "{:%-I:%M %p %a, %b %d}";
            tooltip_format = "{:%-I:%M %p %a, %b %d}";
          };
          # v4's single SystemMonitor widget is one widget per stat in v5
          cpu = { type = "sysmon"; stat = "cpu_usage"; };
          cpu_temp = { type = "sysmon"; stat = "cpu_temp"; };
          ram = { type = "sysmon"; stat = "ram_used"; };
          active_window = {
            max_length = 145;
            title_scroll = "on_hover";
          };
          media = {
            max_length = 145;
            title_scroll = "on_hover";
            artist_first = true;
            hide_when_no_media = true;
          };
          workspaces = {
            label_source = "id";
            max_label_chars = 2;
            hide_when_empty = true;
            labels_only_when_occupied = true;
            focused_color = "primary";
            occupied_color = "secondary";
            empty_color = "tertiary";
          };
          tray = {
            drawer = true;
            hide_passive = false;
          };
          battery.display_mode = "graphic";
          # v4 showed these values on hover only
          volume.peek = true;
          brightness.peek = true;
          network.peek = true; # replaces the v4 VPN widget; shows VPN status too
        };
      };

      # Everforest, as v4 downloaded it (v4 color scheme format, which v5 accepts).
      colors = builtins.fromJSON ''
        {
          "dark": {
            "mPrimary": "#A7C080",
            "mOnPrimary": "#232A2E",
            "mSecondary": "#D3C6AA",
            "mOnSecondary": "#232A2E",
            "mTertiary": "#9DA9A0",
            "mOnTertiary": "#232A2E",
            "mError": "#E67E80",
            "mOnError": "#232A2E",
            "mSurface": "#232A2E",
            "mOnSurface": "#859289",
            "mSurfaceVariant": "#2D353B",
            "mOnSurfaceVariant": "#D3C6AA",
            "mOutline": "#7A8478",
            "mShadow": "#475258",
            "mHover": "#A7C080",
            "mOnHover": "#232A2E",
            "terminal": {
              "foreground": "#d3c6aa",
              "background": "#1e2326",
              "selectionFg": "#d3c6aa",
              "selectionBg": "#4c3743",
              "cursorText": "#4c3743",
              "cursor": "#e69875",
              "normal": {
                "black": "#7a8478", "red": "#e67e80", "green": "#a7c080", "yellow": "#dbbc7f",
                "blue": "#7fbbb3", "magenta": "#d699b6", "cyan": "#83c092", "white": "#f2efdf"
              },
              "bright": {
                "black": "#a6b0a0", "red": "#f85552", "green": "#8da101", "yellow": "#dfa000",
                "blue": "#3a94c5", "magenta": "#df69ba", "cyan": "#35a77c", "white": "#fffbef"
              }
            }
          },
          "light": {
            "mPrimary": "#434F55",
            "mOnPrimary": "#D3C6AA",
            "mSecondary": "#232a2e",
            "mOnSecondary": "#D3C6AA",
            "mTertiary": "#333c43",
            "mOnTertiary": "#9DA9A0",
            "mError": "#E66868",
            "mOnError": "#9DA9A0",
            "mSurface": "#9DA9A0",
            "mOnSurface": "#232A2E",
            "mSurfaceVariant": "#BEC5B2",
            "mOnSurfaceVariant": "#333C43",
            "mOutline": "#232A2E",
            "mShadow": "#ECF5ED",
            "mHover": "#333c43",
            "mOnHover": "#9DA9A0",
            "terminal": {
              "foreground": "#5c6a72",
              "background": "#efebd4",
              "selectionFg": "#5c6a72",
              "selectionBg": "#eaedc8",
              "cursorText": "#eaedc8",
              "cursor": "#f57d26",
              "normal": {
                "black": "#7a8478", "red": "#e67e80", "green": "#9ab373", "yellow": "#c1a266",
                "blue": "#7fbbb3", "magenta": "#d699b6", "cyan": "#83c092", "white": "#b2af9f"
              },
              "bright": {
                "black": "#a6b0a0", "red": "#f85552", "green": "#8da101", "yellow": "#dfa000",
                "blue": "#3a94c5", "magenta": "#df69ba", "cyan": "#35a77c", "white": "#fffbef"
              }
            }
          }
        }
      '';
    };
  };
}
