{ self, inputs, ... }: {
    flake.nixosModules.bitwarden = { pkgs, lib, config, ... }: {
        environment.systemPackages = with pkgs; [
            bitwarden-desktop
            bws               # Bitwarden Secrets Manager CLI (machine-account secrets, e.g. homelab)
        ];
    };
}
