{ config, lib, pkgs, ... }:

{
  dotenv.enable = true;

  worker-build = {
    enable = true;
    cargoLock = ./examples/cloudflare-worker/Cargo.lock;
  };

  # Use the tools matched to the Worker rather than downloading them at build time.
  env = {
    WASM_BINDGEN_BIN = lib.getExe' config.languages.rust.wasm.wasm-bindgen.package "wasm-bindgen";
    WASM_OPT_BIN = lib.getExe' config.languages.rust.wasm.wasm-opt.package "wasm-opt";
    ESBUILD_BIN = lib.getExe config.worker-build.esbuild.package;
  };

  packages = with pkgs; [
    just
    jq
    lychee

    cargo-audit
    cargo-deny
    cargo-fuzz
    cargo-release
    cargo-watch

    openssl
    pkg-config
  ];

  languages.rust = {
    enable = true;
    channel = "stable";
    lld.enable = true;
  };

  profiles.msrv.module.languages.rust.version =
    (builtins.fromTOML (builtins.readFile ./Cargo.toml)).workspace.package.rust-version + ".0";

  # Keep the test ingress and SMTP settings out of the normal development shell.
  profiles.e2e.module = import ./tests/restate-endpoint/_devenv.nix;
}
