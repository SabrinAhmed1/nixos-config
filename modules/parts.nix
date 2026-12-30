{ inputs, ... }: {
  config = {
    systems = [
      "x86_64-linux"
    ];

    # Unfree allowed for the wrapped VS Code.
    perSystem = { system, ... }: {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    };
  };
}
