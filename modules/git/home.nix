{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.git;
in {
  options.my.git = {
    enable = mkEnableOption "git";
  };

  config = mkIf cfg.enable {
    # home.packages = with pkgs; [
    #   git-crypt
    #   git-remote-gcrypt
    # ];
    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true; # Use n/N to jump between diff sections
        light = false;
        line-numbers = true;
        side-by-side = true;
      };
    };

    programs.git = {
      enable = true;
      ignores = [
        ".*.sw?"
        ".stignore"
      ];
      includes = [
        {
          condition = "gitdir:~/work/";
          # Git uses only one excludesFile, so include the global patterns here too.
          contents.core.excludesFile = let
            patterns = config.programs.git.ignores ++ [
              ".devenv/"
              "devenv.lock"
              ".direnv/"
              ".envrc"
            ];
          in "${pkgs.writeText "git-work-ignore" (lib.concatLines patterns)}";
        }
      ];
      settings = {
        user = {
          email = config.my.email;
          name = config.my.name;
        };
        aliases = {
          br = "branch";
          ci = "commit";
          co = "checkout";
          cp = "cherry-pick";
          di = "diff";
          st = "status";

          fixup = "!sh -c 'git commit --fixup=$1 && git rebase --interactive --autosquash $1~' -";
          gch = "!sh -c 'git reflog expire --expire=now --all && git gc --prune=now --aggressive'";
          lg = "log --abbrev-commit --graph --date=relative --pretty=format:'%C(yellow)%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %Cblue<%an>%Creset'";
          rewind = "!sh -c 'git update-ref refs/heads/$1 \${2:-HEAD}' -";
          amend = "commit --amend --no-edit";
          unstage = "reset HEAD --";
          last = "log -1 HEAD";
          graph = "log --graph --oneline --decorate --all";
          force = "push --force-with-lease";
          clean-branches = "!git branch --merged | grep -v '\\*\\|main\\|master' | xargs -n 1 git branch -d";
        };
        core = {
          autocrlf = "input"; # Fuck Windows line endings
          ignorecase = false;
        };
        init.defaultBranch = "main";
        pull = {
          rebase = true; # Rebase on pull by default
          ff = "only";
        };
        push = {
          default = "simple";
          autoSetupRemote = true; # Set up remote branch on new branch push
        };
        merge.ff = false; # Always create merge commits for explicit merges
        branch.autoSetupRebase = "always";
        fetch.prune = true;
        diff.tool = "nvimdiff";
        rebase = {
          autosquash = true;
          autostash = true;
          stat = true;
        };
        rerere = {
          autoupdate = true;
          enabled = true;
        };
        status = {
          submoduleSummary = true;
          showUntrackedFiles = "all"; # Show untracked files in subdirs
        };

        # Quality of life improvements
        help.autoCorrect = 10; # Auto-correct typos after 1 second
        commit.verbose = true; # Show diff in commit message

        url = {
          "ssh://git@github.com:22/" = {pushInsteadOf = "https://github.com/";};
        };
      };
    };
  };
}
