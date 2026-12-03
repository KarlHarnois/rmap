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

        knaveVersion = "0.22.0";

        knaveSource = pkgs.fetchCrate {
          pname = "knave";
          version = knaveVersion;
          hash = "sha256-2tR3Z2PYIzOzjZwG5WrRIK1ABjLsAveiffUOHE3rs8c=";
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

        knaveCommandantRevision = "20237b1e9e0c4feb1d1c86626fcc72786e1818f8";

        knaveCommandantSource = pkgs.fetchgit {
          url = "https://github.com/KarlHarnois/knave-commandant";
          rev = knaveCommandantRevision;
          hash = "sha256-b+jm9MoN5trVxPsupTwk5YQK4pR4D1XrMhGPtayFMPQ=";
        };

        vendoredCrates = pkgs.rustPlatform.importCargoLock {
          lockFile = ./Cargo.lock;
        };

        cliFile = "src/cli/command-line/rmap-cli.knv";

        semanticVersion =
          builtins.head (builtins.match ''.*:version "([^"]+)".*''
            (builtins.readFile (./. + "/${cliFile}")));

        commitSuffix =
          if self ? shortRev then "-g${self.shortRev}"
          else if self ? dirtyShortRev then "-g${self.dirtyShortRev}"
          else "";

        stampedVersion = "${semanticVersion}${commitSuffix}";

        rmap = pkgs.stdenv.mkDerivation {
          pname = "rmap";
          version = stampedVersion;
          src = ./.;
          nativeBuildInputs = [ knave pkgs.cargo pkgs.rustc pkgs.rustfmt pkgs.installShellFiles ];
          postPatch = ''
            substituteInPlace ${cliFile} \
              --replace-fail ':version "${semanticVersion}"' ':version "${stampedVersion}"'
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
