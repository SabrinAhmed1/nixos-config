{ self, inputs, ... }: {
    flake.nixosModules.bitwarden = { pkgs, lib, config, ... }: {
        environment.systemPackages = with pkgs; [
            bitwarden-desktop # Desktop app
            bws               # Bitwarden Secrets Manager CLI (machine-account secrets, e.g. homelab)
        ];

        # Firefox policies (applied to every profile).
        programs.firefox.policies = {
            # Install the Bitwarden extension and pin it to the toolbar.
            ExtensionSettings = {
                "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
                    install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
                    installation_mode = "force_installed";
                    default_area = "navbar";
                };
            };

            # Stop Firefox from offering to save new logins so they go to Bitwarden instead.
            OfferToSaveLogins = false;

            # Disable Firefox password manager
            PasswordManagerEnabled = false;
        };
    };
}
