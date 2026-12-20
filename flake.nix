{
  description = "{{ description }}";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-utils.url = "github:numtide/flake-utils";

    crane = {
      url = "github:ipetkov/crane";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wild = {
      url = "github:davidlattimore/wild";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      crane,
      flake-utils,
      rust-overlay,
      wild,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [
            (import rust-overlay)
            wild.overlays.default
          ];
        };

        craneLib = (crane.mkLib pkgs).overrideToolchain (
          p: p.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml
        );

        {{ project-name }} = craneLib.buildPackage {
          src = craneLib.cleanCargoSource (craneLib.path ./.);

          doCheck = true;
          doNotSign = false;
        };
      in
      {
        checks = {
          inherit {{ project-name }};
        };

        packages.default = {{ project-name }};

        devShells.default = craneLib.devShell {
          # Inherit inputs from checks
          checks = self.checks.${system};

          packages = [
            pkgs.clang
            pkgs.openssl
            pkgs.pkg-config

            # Very fast x86 linker
            pkgs.wild

            # For broken link detection
            pkgs.lychee

            # For faster pre-commit hooks
            pkgs.prek

            # A better 'make' for running build / development commands
            pkgs.just

            # For embedding build-related metadata into Rust binaries
            pkgs.cargo-auditable

            # For generating CycloneDX SBOMs from Cargo.lock files
            pkgs.cargo-cyclonedx

            # Checking for accidental semver breaking changes in Rust libraries
            pkgs.cargo-semver-checks
          ];
        };
      }
    );
}
