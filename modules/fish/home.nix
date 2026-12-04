{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.fish;
  current = ../..;
in {
  options.my.fish = {
    enable = mkEnableOption "fish";
  };

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      fd
      eza
    ];

    programs.fzf.enable = true;
    # programs.zoxide.enable = true;
    programs.fish = {
      enable = true;
      package = pkgs.fish;
      shellInit = ''
        if test -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
          source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.fish
        end
      '';
      interactiveShellInit = ''
        set -U Z_CMD "j"
        # add .local/bin to path using fish's function for adding paths
        fish_add_path $HOME/.local/bin
      '';
      # Disable fish greeting by default (can be overridden by other modules)
      functions.fish_greeting = lib.mkDefault "";
      functions.wt = ''
        if not git rev-parse --git-dir >/dev/null 2>&1
          echo "wt: not in a Git repository" >&2
          return 1
        end

        set -l entries (git worktree list --porcelain -z | string split0)
        set -l selected (begin
          set -l wt_path
          for entry in $entries
            if string match -rq '(?s)^worktree (?<wt_path>.*)$' -- "$entry"
              printf '%s\0' "$wt_path"
            end
          end
        end | fzf --read0 --print0 --no-multi | string split0)

        if set -q selected[1]
          cd -- "$selected[1]"
        end
      '';
      shellAliases = {
        nixos-update = "nix flake update ${current}";
        ls = "eza --color=always --git --icons=always";
        la = "eza --color=always --git --long --all --icons=always";
        vim = "nvim";
        lg = "lazygit";
        ld = "lazydocker";
        gu = "gitui";
        shell = "export NIXPKGS_ALLOW_INSECURE=1 && nix shell --impure";
        to = "turbotmux open";
        tc = "turbotmux close";
        tp = "turbotmux project";
        tn = "turbotmux new";
      };
      plugins = [
        {
          name = "z";
          src = pkgs.fetchFromGitHub {
            owner = "jethrokuan";
            repo = "z";
            rev = "ddeb28a7b6a1f0ec6dae40c636e5ca4908ad160a";
            sha256 = "0c5i7sdrsp0q3vbziqzdyqn4fmp235ax4mn4zslrswvn8g3fvdyh";
          };
        }
        {
          name = "eclm";
          src = pkgs.fetchFromGitHub {
            owner = "oh-my-fish";
            repo = "theme-eclm";
            rev = "185c84a41947142d75c68da9bc6c59bcd32757e7";
            sha256 = "1gx7y6b752wvrahw9krdh54g84mapb6nir053nvyni0c1kijw69q";
          };
        }
        # {
        #   name = "wakatime";
        #   src = pkgs.fetchFromGitHub {
        #     owner = "ik11235";
        #     repo = "wakatime.fish";
        #     rev = "cb88b955546642b0d41c80d14ae740a4426c4fbb";
        #     sha256 = "03b5yrldfsz3ypjmw90qlwd8dfp721664g202yhbclqdz67gqimp";
        #   };
        # }
      ];
    };
  };
}
