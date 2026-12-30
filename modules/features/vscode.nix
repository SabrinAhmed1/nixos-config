{ self, inputs, config, ... }:
let
    palette = config.palette;
in {
    flake.nixosModules.vscode = { pkgs, lib, config, ... }: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myVscode
        ];
    };

    perSystem = { pkgs, lib, ... }:
    let
        # VS Code rewrites settings.json itself, so it can't be a read-only file
        # in the store. Instead, every launch merges these keys into
        # ~/.config/Code/User/settings.json. These keys win; everything else in
        # that file (SQL connections, SSH hosts, ...) is left as it is.
        settings = {
            "workbench.colorTheme" = palette.themes.vscode;
            "workbench.colorCustomizations" = {
                "[${palette.themes.vscode}]" = {
                    focusBorder = palette.dark.${palette.accent};
                };
            };

            "editor.cursorBlinking" = "smooth";
            "editor.cursorSmoothCaretAnimation" = "on";
            "editor.smoothScrolling" = true;
            "workbench.list.smoothScrolling" = true;
            "terminal.integrated.smoothScrolling" = true;

            # niri closes windows (Mod+Q), so no window buttons or layout
            # toggles. Both only work with VS Code's own title bar.
            "window.titleBarStyle" = "custom";
            "window.controlsStyle" = "hidden";
            "workbench.layoutControl.enabled" = false;

            "workbench.editor.enablePreview" = false;
        };

        managedSettings = pkgs.writeText "vscode-settings.json" (builtins.toJSON settings);

        mergeSettings = pkgs.writeShellApplication {
            name = "vscode-merge-settings";
            runtimeInputs = [ pkgs.jq pkgs.coreutils pkgs.diffutils ];
            text = ''
                dir="''${XDG_CONFIG_HOME:-$HOME/.config}/Code/User"
                file="$dir/settings.json"

                # A symlinked settings.json is managed some other way: leave it.
                [ -L "$file" ] && exit 0

                mkdir -p "$dir"
                [ -s "$file" ] || printf '{}\n' > "$file"

                tmp=$(mktemp "$file.XXXXXX") || exit 0
                if jq --indent 4 -s '.[0] * .[1]' "$file" ${managedSettings} > "$tmp" 2>/dev/null; then
                    if cmp -s "$tmp" "$file"; then rm -f "$tmp"; else mv -f "$tmp" "$file"; fi
                else
                    rm -f "$tmp"
                    echo "code: couldn't read $file as JSON (comments or trailing commas?)," \
                        "so the Nix settings weren't applied" >&2
                fi
            '';
        };
    in {
        packages.myVscode = inputs.wrapper-modules.lib.wrapPackage {
            inherit pkgs;
            # FHS version, so marketplace extensions that ship their own
            # binaries (C++, Python, Remote SSH) keep working.
            package = pkgs.vscode.fhs;
            runShell = [ "${lib.getExe mergeSettings} || true" ];
        };
    };
}
