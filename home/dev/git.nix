{
  programs = {
    gh.enable = true;
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
        line-numbers = true;
        side-by-side = true;
      };
    };
    git = {
      enable = true;
      lfs.enable = true;
      signing = {
        format = "ssh";
        key = "~/.ssh/id_ed25519.pub";
        signByDefault = true;
        allowedSigners = "git@nahsi.dev ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILd/6tTC0ZiExgsuvZnJzF32mjFVJBRwZDcUuKb3d5ia";
      };
      ignores = [
        ".codebase-memory"
        ".omp/"
        ".scratch/"
        ".teach/"
        "AGENTS.md"
        "AGENTS.local.md"
        "CLAUDE.md"
        "CLAUDE.local.md"
        "CONTEXT.md"
        "NOTES.md"
        "docs/adr/"
        "docs/agents/"
        "docs/research/"
        "tickets.md"
      ];
      settings = {
        user = {
          name = "nahsi";
          email = "git@nahsi.dev";
        };
        alias = {
          c = "commit";
          ci = "commit";
          co = "checkout";
          s = "status";
        };
        init.defaultBranch = "main";
        fetch.prune = true;
        push.autoSetupRemote = true;
        merge.conflictStyle = "zdiff3";
        branch.sort = "-committerdate";
        tag.sort = "version:refname";
        diff.algorithm = "histogram";
        commit.verbose = true;
      };
    };
  };
}
