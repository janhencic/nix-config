{ pkgs, ... }:

{
  virtualisation.docker = {
    enable = true;
    package = pkgs.docker_29;
    daemon.settings = {
      hosts = [
        "tcp://0.0.0.0:2375"
        "tcp://0.0.0.0:2376"
        "unix:///var/run/docker.sock"
      ];
      insecure-registries = [ "127.0.0.1:5000" ];
    };
  };

  # The TCP ports the Docker daemon listens on, see `hosts` above.
  networking.firewall.allowedTCPPorts = [
    2375
    2376
  ];
}
