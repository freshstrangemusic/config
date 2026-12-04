# Common configuration between all nix hosts.

{
  inputs,
  lib,
  pkgs,
  system,
  ...
}:
{
  nix.settings.experimental-features = [
    "flakes"
    "nix-command"
  ];

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "1password-cli"
    ];

  nixpkgs.overlays = [
    inputs.patisserie.overlays.${system}.default
    (final: prev: {
      flake-updated = pkgs.callPackage ../packages/flake-updated { };
      rust-analyzer-wrapper = pkgs.callPackage ../packages/rust-analyzer-wrapper { };
    })
  ];

  environment.systemPackages = with pkgs; [
    any-nix-shell
    delta
    direnv
    eza
    fastmod
    fish
    flake-updated
    git
    gh
    gnumake
    jujutsu
    just
    just-lsp
    nixd
    nixfmt
    (neovim.override {
      withPython3 = true;
    })
    nodejs_24
    patisserie
    pipx
    poetry
    python314
    ripgrep
    rust-analyzer-wrapper
    rustup
    stow
    stylua
    tree-sitter
    uv
    watchman
    wget
    zellij
  ];
  environment.variables = {
    EDITOR = "nvim";
  };
  environment.shellAliases = {
    vim = "nvim";
  };

  programs.direnv.enable = true;

  # Require a git (or colocated jujutsu) checkout. If there is no git repository
  # present, these attributes will not exist and the rebuild will fail.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev;
}
