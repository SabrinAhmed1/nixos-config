{ self, inputs, config, ... }:
let
  palette = config.palette;

  scheme = v: terminal: { onSurface }: {
    mPrimary = v.${palette.accent};
    mOnPrimary = v.medium.bg_dim;
    mSecondary = v.fg;
    mOnSecondary = v.medium.bg_dim;
    mTertiary = v.grey2;
    mOnTertiary = v.medium.bg_dim;
    mError = v.red;
    mOnError = v.medium.bg_dim;
    mSurface = v.medium.bg_dim;
    mOnSurface = onSurface;
    mSurfaceVariant = v.medium.bg0;
    mOnSurfaceVariant = v.fg;
    mOutline = v.grey0;
    mShadow = v.medium.bg3;
    mHover = v.${palette.accent};
    mOnHover = v.medium.bg_dim;
    inherit terminal;
  };
in {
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

      # Noctalia's v4 scheme format, which v5 accepts.
      colors = {
        dark = scheme palette.dark palette.terminal.dark { onSurface = palette.dark.grey1; };
        # Everforest's light greys are too pale for body text.
        light = scheme palette.light palette.terminal.light { onSurface = palette.light.fg; };
      };
    };
  };
}
