{ pkgs, ... }:

{
  home.packages = [
    pkgs.pass
    pkgs.lua-language-server
    pkgs.selene
    pkgs.gcc
    pkgs.ripgrep
    pkgs.awscli
    pkgs.tree
    pkgs.shellcheck
    pkgs.jq
    pkgs.htop
    pkgs.nixfmt
    pkgs.pkg-config
    pkgs.just
    (pkgs.google-cloud-sdk.withExtraComponents [
      pkgs.google-cloud-sdk.components.gke-gcloud-auth-plugin
    ])
    pkgs.tvbeat-ssh
    pkgs.unstable.protobuf
    pkgs.unstable.natscli
    pkgs.unstable.skaffold
    pkgs.unstable.kubernetes-helm
    pkgs.unstable.typescript
    pkgs.unstable.postgresql_jit
    pkgs.unstable.pgrok
    pkgs.unstable.acpi
    pkgs.unstable.fish-lsp
    pkgs.unstable.nixd
    pkgs.unstable.codex
    pkgs.unstable.claude-code
    pkgs.unstable.quickemu
  ];
}
