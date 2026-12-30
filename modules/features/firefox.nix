{ self, inputs, config, ... }:
let
    theme = config.palette.themes.firefox;
in {
    flake.nixosModules.firefox = { pkgs, lib, config, ... }: {
        # Don't also set programs.firefox.enable: that module always writes
        # /etc/firefox/policies/policies.json, and Firefox on Linux reads that
        # file *instead of* the policies baked into this package.
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myFirefox
        ];
    };

    perSystem = { pkgs, lib, ... }:
    let
        amo = slug: extra: {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
            installation_mode = "force_installed";
        } // extra;

        # Enterprise policies: https://mozilla.github.io/policy-templates/
        policies = {
            ExtensionSettings = {
                ${theme.id} = amo theme.slug { };
                "{446900e4-71c2-419f-a6a7-df9c091e268b}" =
                    amo "bitwarden-password-manager" { default_area = "navbar"; };
            };

            # Logins go to Bitwarden instead.
            OfferToSaveLogins = false;
            PasswordManagerEnabled = false;
        };

        # about:config values, set on every launch. Changing one in the UI
        # works until Firefox restarts, then it goes back to this value.
        prefs = {
            "extensions.activeThemeID" = theme.id;
            "browser.compactmode.show" = true;
            "browser.uidensity" = 1;
            # Vertical tabs in a sidebar that expands on hover, as in the
            # existing profile.
            "sidebar.revamp" = true;
            "sidebar.verticalTabs" = true;
            "sidebar.visibility" = "expand-on-hover";
            "sidebar.verticalTabs.dragToPinPromo.dismissed" = true;
        };

        userChrome = pkgs.writeText "firefox-userChrome.css" ''
            @-moz-document url("chrome://browser/content/browser.xhtml") {
                :root {
                    --tab-border-radius: 0px !important;
                    --toolbarbutton-border-radius: 0px !important;
                    --arrowpanel-border-radius: 0px !important;
                    --border-radius-small: 0px !important;
                    --border-radius-medium: 0px !important;
                    --border-radius-large: 0px !important;
                }
                * { border-radius: 0px !important; }
            }
        '';

        # AutoConfig (mozilla.cfg) runs with full privileges at startup, which
        # lets it register userChrome without a file in the profile.
        autoconfig = pkgs.writeText "firefox-autoconfig.js" ''
            ${lib.concatStrings (lib.mapAttrsToList (name: value:
                "pref(${builtins.toJSON name}, ${builtins.toJSON value});\n") prefs)}
            (function () {
                try {
                    const sss = Components.classes["@mozilla.org/content/style-sheet-service;1"]
                        .getService(Components.interfaces.nsIStyleSheetService);
                    const uri = Components.classes["@mozilla.org/network/io-service;1"]
                        .getService(Components.interfaces.nsIIOService)
                        .newURI("file://${userChrome}");
                    if (!sss.sheetRegistered(uri, sss.USER_SHEET)) {
                        sss.loadAndRegisterSheet(uri, sss.USER_SHEET);
                    }
                } catch (e) {
                    Components.utils.reportError(e);
                }
            })();
        '';
    in {
        packages.myFirefox = inputs.wrapper-modules.lib.wrapPackage {
            inherit pkgs;
            package = pkgs.wrapFirefox pkgs.firefox-unwrapped {
                extraPolicies = policies;
                extraPrefsFiles = [ autoconfig ];
                # Needed for the userChrome loader above to reach Components.
                extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
            };
        };
    };
}
