{
  inputs,
  currentSystemName,
  ...
}:

{
  config,
  lib,
  pkgs,
  ...
}:

{

  imports = [
    inputs.agenix.homeManagerModules.default
    inputs.hermes-agent.homeManagerModules.default
    inputs.nixvim.homeModules.nixvim
    ./vim
  ];

  home.username = "yruyrui";
  home.homeDirectory = "/home/yruyrui";
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  xdg.enable = true;

  home.file = {
    ".emacs.d/init.el".source = ../config/emacs/init.el;
    ".emacs.d/early-init.el".source = ../config/emacs/early-init.el;
  };

  xdg.configFile =
    builtins.foldl' (acc: name: acc // { "${name}".text = builtins.readFile ../config/${name}; }) { }
      [
        "ghostty/config.ghostty"
        "niri/config.kdl"
        "noctalia/config.toml"
      ];

  fonts.fontconfig.enable = true;
  
  home.packages =
    with pkgs;
    [
      android-tools
      bat
      btop
      clang-tools
      claude-code
      cmake
      cmake-language-server
      fastfetch
      fd
      fzf
      mecab
      nix-diff
      perf
      python3
      rakudo
      ripgrep
      sentencepiece
      tree
      uv
      valgrind
      viu
      watch
      yaml-language-server
      zellij

      moralerspace
      nerd-fonts.fira-code
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
      discord
      slack
      spotify
    ]
    ++ (with inputs; [
      agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default
      nil.packages.${pkgs.stdenv.hostPlatform.system}.default
    ])
    ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      opencode2
    ]);

  age = {
    # secrets.hermes-env.file = ./secrets/hermes-env.age;
  };

  services.hermes-agent = {
    enable = true;
    # environmentFiles = [ config.age.secrets.hermes-env.path ];
    gateway.enable = true;
  };

  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  programs.firefox = {
    enable = true;
    package = pkgs.firefox-devedition;
    globalExtensions = with pkgs.nur.repos.rycee.firefox-addons; [
      privacy-badger
      {
        package = ublock-origin;
        settings = {
          private_browsing = true;
        };
      }
    ];
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
    '';
    prefix = "C-t";
    terminal = "screen-256color";
  };

  programs.fuzzel = {
    enable = true;
  };
  
  home.stateVersion = "26.05";
}
