{
  config,
  pkgs,
  lib,
  ...
}:

let
  custom-r-studio = pkgs.rstudioWrapper.override {
    packages = with pkgs.rPackages; [
      scatterplot3d
      corrplot
      ggplot2
      dplyr
      xts
      cv
      leaps
      glmnet
    ];
  };
in
{
  config = lib.mkIf config.ventureos.bundles.dev.enable {
    home.packages =
      (with pkgs; [
        nil
        nixfmt
        rustup
        pkg-config
        gcc
        swi-prolog
        haskellPackages.ghc
        haskellPackages.cabal-install

        custom-r-studio

        bun
        ffmpeg
        nodejs
        pnpm
        ripgrep

        # Utilities
        perf
        graphviz
      ])
      ++ (with pkgs.python314Packages; [
        python
        numpy
        matplotlib
        pillow
        scikit-learn
        scipy
        torch
      ]);

    home.sessionVariables.JAVA_TOOL_OPTIONS = lib.concatStringsSep " " [
      "-Dawt.useSystemAAFontSettings=on"
      "-Dswing.aatext=true"
      "-Dswing.defaultlaf=com.sun.java.swing.plaf.gtk.GTKLookAndFeel"
    ];

    programs.hermes-agent.enable = true;
    services.hermes-agent = {
      enable = true;
      settings = {
        model.default = "nvidia/nemotron-3-ultra-550b-a55b:free";

        platform_toolsets.cli = [
          "file"
          "terminal"
          "memory"
          "skills"
          "todo"
          "session_search"
          "context_engine"
        ];

        agent.disabled_toolsets = [
          "browser" "computer_use" "cronjob" "delegation"
          "image_gen" "tts" "vision" "video" "video_gen"
        ];
      };
    };

    home.sessionPath = [ "$HOME/.cache/.bun/bin" ];
  };
}
