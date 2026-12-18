{
  description = "PassPort - A secure, cross-platform password manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = false;
        };

        version = "1.0.2";

        commonAttrs = {
          inherit version;
          src = ./.;
          vendorHash = "sha256-u8QbonSwR7FW2mZ9+h307aHRBTlbIt/9dRSRBf22bZw=";
        };

        guiPackage = pkgs.buildGoModule (commonAttrs // {
          pname = "passport";

          nativeBuildInputs = with pkgs; [
            pkg-config
            copyDesktopItems
          ];

          buildInputs = with pkgs; [
            libGL
            libx11
            libxcursor
            libxrandr
            libxinerama
            libxi
            libxxf86vm
            libxrender
            libsm
            libice
            libxkbcommon
            wayland
          ];

          env.CGO_ENABLED = "1";
          subPackages = [ "src" "cli" ];

          postInstall = ''
            mv $out/bin/src $out/bin/passport
            mv $out/bin/cli $out/bin/passport-cli
            install -Dm644 img/logo.png $out/share/icons/hicolor/256x256/apps/passport.png
          '';

          desktopItems = [ ./packaging/passport.desktop ];

          meta = with pkgs.lib; {
            description = "A secure, cross-platform password manager (GUI + CLI)";
            homepage = "https://github.com/Buct0r/PassPort";
            license = licenses.mit;
            platforms = [ "x86_64-linux" "aarch64-linux" ];
            mainProgram = "passport";
          };
        });

        cliPackage = pkgs.buildGoModule (commonAttrs // {
          pname = "passport-cli";

          env.CGO_ENABLED = "0";
          subPackages = [ "cli" ];

          postInstall = ''
            mv $out/bin/cli $out/bin/passport-cli
          '';

          meta = with pkgs.lib; {
            description = "A secure, cross-platform password manager (CLI only)";
            homepage = "https://github.com/Buct0r/PassPort";
            license = licenses.mit;
            platforms = platforms.unix;
            mainProgram = "passport-cli";
          };
        });
      in
      {
        packages = {
          passport = guiPackage;
          passport-cli = cliPackage;
          default = guiPackage;
        };

        apps = {
          passport = {
            type = "app";
            program = "${guiPackage}/bin/passport";
          };
          passport-cli = {
            type = "app";
            program = "${cliPackage}/bin/passport-cli";
          };
          default = self.apps.${system}.passport;
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [ guiPackage ];
          packages = with pkgs; [
            go
            gopls
            gotools
          ];
        };
      });
}
