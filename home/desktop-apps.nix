{ pkgs, ... }:

{
  home.packages = [
    pkgs.chromium
    pkgs.deluge
    pkgs.pavucontrol
    pkgs.unstable.slack
    pkgs.unstable.google-chrome
    pkgs.unstable.postman
  ];
}
