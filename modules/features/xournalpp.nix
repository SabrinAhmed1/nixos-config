{ self, inputs, config, ... }:
let
    palette = config.palette;
    inherit (palette) dark light;
in {
    flake.nixosModules.xournalpp = { pkgs, lib, config, ... }: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myXournalpp
        ];
    };

    perSystem = { pkgs, lib, ... }:
    let
        xournalpp = pkgs.xournalpp;

        # The toolbar shows 11 pens. Mostly the light variant, which reads on
        # light paper; the last one is the paper itself, for whiting out.
        pens = [
            { name = "Ink";         color = dark.medium.bg0; }
            { name = "Green";       color = light.green; }
            { name = "Aqua";        color = light.aqua; }
            { name = "Light Green"; color = dark.green; }
            { name = "Blue";        color = light.blue; }
            { name = "Grey";        color = light.grey2; }
            { name = "Red";         color = light.red; }
            { name = "Purple";      color = light.purple; }
            { name = "Orange";      color = light.orange; }
            { name = "Yellow";      color = light.yellow; }
            { name = "Paper";       color = palette.paper; }
        ];

        channel = color: i: toString (lib.fromHexString (builtins.substring (1 + 2 * i) 2 color));
        paletteFile = pkgs.writeText "${lib.toLower palette.name}.gpl" ''
            GIMP Palette
            Name: ${palette.name}
            #
            ${lib.concatMapStrings (c:
                "${channel c.color 0} ${channel c.color 1} ${channel c.color 2} ${c.name}\n") pens}'';

        # settings.xml stores colors as AARRGGBB in decimal.
        argb = alpha: color: toString (lib.fromHexString (alpha + lib.removePrefix "#" color));

        # Xournal++ rewrites settings.xml when it exits, so it can't be a
        # read-only file. Instead, every launch sets these properties in
        # ~/.config/xournalpp/settings.xml and leaves the rest alone.
        settings = {
            # Point at the current package, so these never go stale when
            # Xournal++ updates (they used to name a deleted 1.3.4 path).
            colorPalette = "${paletteFile}";
            "latexSettings.globalTemplatePath" =
                "${xournalpp}/share/xournalpp/resources/default_template.tex";

            backgroundColor = argb "FF" dark.medium.bg_dim;
            selectionBorderColor = argb "FF" light.red;
            selectionMarkerColor = argb "FF" light.blue;
            activeSelectionColor = argb "FF" light.green;
            cursorHighlightColor = argb "80" light.yellow;
            cursorHighlightBorderColor = argb "80" light.blue;
            # Settings > View > recolor (dark pages)
            "recolor.dark" = argb "FF" dark.medium.bg0;
            "recolor.light" = argb "FF" dark.fg;
        };

        # One xmlstarlet edit: drop each managed <property>, then append it fresh.
        xmlEdits = lib.concatStringsSep " \\\n    " (lib.mapAttrsToList (name: value:
            lib.escapeShellArgs [
                "-d" "/settings/property[@name='${name}']"
                "-s" "/settings" "-t" "elem" "-n" "property"
                "--var" "p" "$prev"
                "-i" "$p" "-t" "attr" "-n" "name" "-v" name
                "-i" "$p" "-t" "attr" "-n" "value" "-v" value
            ]) settings);

        applySettings = pkgs.writeShellApplication {
            name = "xournalpp-apply-settings";
            runtimeInputs = [ pkgs.xmlstarlet pkgs.coreutils pkgs.diffutils ];
            # '$prev' and '$p' are xmlstarlet variables, not shell ones.
            excludeShellChecks = [ "SC2016" ];
            text = ''
                dir="''${XDG_CONFIG_HOME:-$HOME/.config}/xournalpp"
                file="$dir/settings.xml"

                # A symlinked settings.xml is managed some other way: leave it.
                [ -L "$file" ] && exit 0

                mkdir -p "$dir"
                [ -s "$file" ] || printf '<?xml version="1.0" encoding="UTF-8"?>\n<settings/>\n' > "$file"

                tmp=$(mktemp "$file.XXXXXX") || exit 0
                if xmlstarlet ed \
                    ${xmlEdits} \
                    "$file" > "$tmp" 2>/dev/null; then
                    if cmp -s "$tmp" "$file"; then rm -f "$tmp"; else mv -f "$tmp" "$file"; fi
                else
                    rm -f "$tmp"
                    echo "xournalpp: couldn't read $file as XML, so the Nix settings weren't applied" >&2
                fi
            '';
        };
    in {
        packages.myXournalpp = inputs.wrapper-modules.lib.wrapPackage {
            inherit pkgs;
            package = xournalpp;
            runShell = [ "${lib.getExe applySettings} || true" ];
            # The app launcher starts xournalpp-wrapper (crash recovery), which
            # runs the real binary directly, so it needs the same treatment.
            wrapperVariants.xournalpp-wrapper = { };
        };
    };
}
