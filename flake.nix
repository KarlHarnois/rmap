{
  description = "rmap: a ledger of roadmap items over SQLite";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        knaveVersion = "0.24.0";

        knaveSource = pkgs.fetchCrate {
          pname = "knave";
          version = knaveVersion;
          hash = "sha256-rZ2Fd+MYK61vkatEKCCovsdUuZS8/ax0w4y0LxksQ8w=";
        };

        knave = pkgs.rustPlatform.buildRustPackage {
          pname = "knave";
          version = knaveVersion;
          src = knaveSource;
          cargoLock.lockFile = "${knaveSource}/Cargo.lock";
          doCheck = false;
        };

        ledelintRevision = "67d735e0d9c632fc04508b53d4c42dcd1102e95b";

        ledelintSource = pkgs.fetchgit {
          url = "https://github.com/KarlHarnois/ledelint";
          rev = ledelintRevision;
          hash = "sha256-10RYPOSnMQE826i4NGTInQwSPQ+9rgxtIOBtu3GXOL4=";
        };

        knaveCommandantRevision = "28751e03d873f9300c0aecbc6e7d82608b6bdc7d";

        knaveCommandantSource = pkgs.fetchgit {
          url = "https://github.com/KarlHarnois/knave-commandant";
          rev = knaveCommandantRevision;
          hash = "sha256-tAMSTgIQPqomUv3uoldpSCKr/IIf3FPqRdl5YTyBnyQ=";
        };

        vendoredCrates = pkgs.rustPlatform.importCargoLock {
          lockFile = ./Cargo.lock;
        };

        cliFile = "src/cli/command-line/rmap-cli.knv";

        cliVersion =
          builtins.head (builtins.match ''.*:version "([^"]+)".*''
            (builtins.readFile ./${cliFile}));

        versionSuffix =
          if self ? shortRev then "-g${self.shortRev}"
          else if self ? dirtyShortRev then "-g${self.dirtyShortRev}"
          else "";

        rmap = pkgs.stdenv.mkDerivation {
          pname = "rmap";
          version = "${cliVersion}${versionSuffix}";
          src = ./.;
          nativeBuildInputs = [ knave pkgs.cargo pkgs.rustc pkgs.rustfmt pkgs.installShellFiles ];
          postPatch = ''
            substituteInPlace ${cliFile} \
              --replace-fail ':version "${cliVersion}"' ':version "${cliVersion}${versionSuffix}"'
          '';
          buildPhase = ''
            export HOME=$TMPDIR
            export CARGO_HOME=$TMPDIR/cargo
            mkdir -p $CARGO_HOME
            cat > $CARGO_HOME/config.toml <<CONFIG
            [source.crates-io]
            replace-with = "vendored"

            [source.vendored]
            directory = "${vendoredCrates}"

            [net]
            offline = true
            CONFIG
            export XDG_CACHE_HOME=$TMPDIR/xdg-cache
            mkdir -p "$XDG_CACHE_HOME/knave/git"
            cp -r "${ledelintSource}" "$XDG_CACHE_HOME/knave/git/${ledelintRevision}"
            cp -r "${knaveCommandantSource}" "$XDG_CACHE_HOME/knave/git/${knaveCommandantRevision}"
            knave build
          '';
          installPhase = ''
            install -Dm755 target/knave/rmap/rmap $out/bin/rmap
            installShellCompletion --cmd rmap --bash <(COMPLETE=bash $out/bin/rmap)
          '';
        };
      in
      {
        packages = {
          default = rmap;
          inherit knave;
        };

        devShells.default = pkgs.mkShell {
          packages = [ knave pkgs.cargo pkgs.rustc pkgs.rustfmt pkgs.git pkgs.sqlite ];
        };
      });
}
