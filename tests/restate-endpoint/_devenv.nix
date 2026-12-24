{ config, inputs, pkgs, ... }:

let
  port = process: name: toString config.processes.${process}.ports.${name}.value;
in
{
  packages = [ pkgs.hurl ];

  services.mailpit.enable = true;
  env.MAILPIT_URL = "http://127.0.0.1:${port "mailpit" "ui"}";

  services.restate = {
    enable = true;
    package = inputs.nix-restate.packages.${pkgs.stdenv.hostPlatform.system}.restate-bin;
    deployments.email = {
      uri = "http://127.0.0.1:${port "email" "http"}";
      after = [ "devenv:processes:email@ready" ];
    };
  };

  processes.email = {
    after = [ "devenv:processes:mailpit@ready" ];
    ports.http.allocate = 9080;
    env = {
      PORT = port "email" "http";
      RESTATE_EMAIL_TRANSPORTS__TRANSACTIONAL__PROVIDER = "smtp";
      RESTATE_EMAIL_TRANSPORTS__TRANSACTIONAL__URL = "smtp://127.0.0.1:${port "mailpit" "smtp"}";
    };
    exec = "exec cargo run --locked --bin restate-email";
  };
}
