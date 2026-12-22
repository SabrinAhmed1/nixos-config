{ self, inputs, ... }: {
    flake.nixosModules.krita = { pkgs, lib, config, ... }: {
        environment.systemPackages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.myKrita
        ];
    };

    perSystem = { pkgs, lib, self', ... }: {
        # Krita defaults to X11 (XWayland), where it resizes its own window
        # when dialogs like the color picker open. Run it natively on Wayland.
        packages.myKrita = pkgs.symlinkJoin {
            name = "krita-wayland";
            paths = [ pkgs.krita ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
                wrapProgram $out/bin/krita --set QT_QPA_PLATFORM wayland
            '';
        };
    };
}
