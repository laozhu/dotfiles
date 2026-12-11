{
  config,
  lib,
  pkgs,
  user,
  inputs,
  profile,
  ...
}:

let
  software = import ./software.nix { inherit lib profile; };
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  githubAccount =
    if profile == "work" then
      {
        login = "ritchie-paid";
        configDir = "gh";
      }
    else
      {
        login = "laozhu";
        configDir = "gh-laozhu";
      };
  githubSelection = ''
    export GH_CONFIG_DIR="$HOME/.config/${githubAccount.configDir}"
    export GITHUB_ACTOR=${githubAccount.login}
  ''
  + lib.optionalString (profile == "work") ''
    case "$PWD/" in
      "$HOME/Developer/laozhu/"* | "$HOME/Developer/beebat-dev/"* | "$HOME/orca/workspaces/sdlc/"* | "$HOME/orca/workspaces/skills/"*)
        export GH_CONFIG_DIR="$HOME/.config/gh-laozhu"
        export GITHUB_ACTOR=laozhu
        ;;
    esac
  '';
  githubEnvironment = githubSelection + ''
    unset GH_TOKEN GITHUB_TOKEN
  '';
  githubToken = builtins.readFile ./scripts/github-token.sh;
  # Zsh selects at startup for non-interactive snapshots (such as agent shells). On work,
  # it reselects after every cd so a shell opened in a personal tree does not keep that
  # account elsewhere; the token is reread only when the account changes.
  githubZsh = ''
    _dotfiles_github_account() {
      local previous_config="$GH_CONFIG_DIR"
      ${githubSelection}
      if [ "''${1:-}" = changed ] && [ "$GH_CONFIG_DIR" = "$previous_config" ]; then
        return 0
      fi
      unset GH_TOKEN GITHUB_TOKEN
      ${githubToken}
    }
    _dotfiles_github_account
  ''
  + lib.optionalString (profile == "work") ''
    _dotfiles_github_account_chpwd() { _dotfiles_github_account changed; }
    autoload -Uz add-zsh-hook
    add-zsh-hook chpwd _dotfiles_github_account_chpwd
  '';
  # Work tooling requires JDK 21; the latest OpenJDK stays installed for Gradle and home.
  javaPrefix = "/opt/homebrew/opt/${if profile == "work" then "openjdk@21" else "openjdk"}";

  # 用于 AI 智能体的统一全局上下文规则
  sharedAgentContext = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  claudeContext = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/CLAUDE.md";

  # 提取当前系统的 llm-agents 包集合
  llmPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  fileSearch = "${pkgs.fd}/bin/fd --type f --strip-cwd-prefix --hidden --exclude .git";
in
{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.05";

  home.packages = software.packages pkgs llmPkgs;

  # Keep the screen saver from covering windows that GUI agents drive on work.
  # The screen lock needs a password, so scripts/disable-screen-lock.sh handles it.
  targets.darwin.currentHostDefaults."com.apple.screensaver".idleTime = lib.mkIf (
    profile == "work"
  ) 0;

  # Shared by bootstrap and rebuild; profiles and credentials remain writable/local.
  # Installs need the network, so a failure warns instead of aborting the whole switch.
  home.activation.dshPlugins = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatMapStringsSep "\n" (plugin: ''
      run env PATH="${
        lib.makeBinPath [
          pkgs.nodejs_26
          pkgs.pnpm
          pkgs.jq
          llmPkgs.dsh
        ]
      }:$PATH" \
        ${pkgs.bash}/bin/bash ${./scripts/sync-dsh-plugin.sh} \
        ${
          lib.escapeShellArgs [
            plugin.profile
            plugin.package
            plugin.version
          ]
        } \
        || warnEcho "DSH plugin ${plugin.package}@${plugin.version} was not installed; rerun rebuild once the network works."
    '') software.dshPlugins
  );

  # Homebrew Python and Java must precede Apple's CLT Python and launcher stubs.
  home.sessionPath = [
    "/opt/homebrew/opt/python/libexec/bin"
    "${javaPrefix}/bin"
    "/opt/homebrew/bin"
    # libpq is keg-only; expose psql and friends without installing a PostgreSQL server.
    "/opt/homebrew/opt/libpq/bin"
    "${config.home.profileDirectory}/bin"
    "/run/current-system/sw/bin"
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    # proto tools stay behind Nix and Homebrew; moon uses them through proto.
    "$HOME/.proto/shims"
    "$HOME/.proto/bin"
  ];
  home.sessionVariables.JAVA_HOME = "${javaPrefix}/libexec/openjdk.jdk/Contents/Home";
  programs.uv = {
    enable = true;
    package = null; # The pinned binary is already declared in software.json.
    settings.python-preference = "system";
  };
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";
  home.sessionVariables.GH_CONFIG_DIR = "${config.home.homeDirectory}/.config/${githubAccount.configDir}";
  home.sessionVariables.GITHUB_ACTOR = githubAccount.login;

  # 启用并完全接管 Git
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      core.editor = "nvim";
      init.defaultBranch = "main";
      user.name = "Ritchie Zhu";
      push.autoSetupRemote = true;
      fetch.prune = true;
      merge.conflictStyle = "zdiff3";
      pull.ff = "only";
      rerere.enabled = true;
      diff.colorMoved = "zebra";
    };
  };

  # 启用 fzf 及其 Zsh Shell 集成
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = fileSearch;
    fileWidget.command = fileSearch;
  };

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    # 优化历史记录容量，提升 autosuggestion 的联想效果
    history = {
      size = 10000;
      save = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
      ignoreDups = true;
      share = true;
    };

    initContent = ''
      bindkey '^f' autosuggest-accept
      ${githubZsh}
      # Apply after macOS path_helper and Home Manager's Nix profile setup.
      export PATH="/opt/homebrew/opt/python/libexec/bin:${javaPrefix}/bin:/opt/homebrew/bin:/opt/homebrew/opt/libpq/bin:$PATH"

      if [[ "''${TERM_PROGRAM:-}" == "Orca" ]]; then
        export TERM=xterm-256color
        export TERM_PROGRAM=WezTerm
      fi
    '';

    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      cc = "claude --dangerously-skip-permissions";
      co = "codex --full-auto";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  # Install the official stable toolchain once; `rebuild.sh --update` runs `rustup update`.
  # Never override a default chosen locally, and warn instead of aborting when offline.
  home.activation.rustToolchain = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if ! ${pkgs.rustup}/bin/rustup default >/dev/null 2>&1; then
      run ${pkgs.rustup}/bin/rustup default stable \
        || warnEcho "Rust stable toolchain was not installed; rerun rebuild once the network works."
    fi
  '';

  # Shared activation makes bootstrap and rebuild preserve local Claude settings.
  # Invalid local JSON is left untouched and only skips the status line updates.
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run env PATH="${lib.makeBinPath [ pkgs.jq ]}:$PATH" \
      ${pkgs.bash}/bin/bash ${./scripts/sync-claude-settings.sh} \
      "$HOME/.claude/settings.json" ${./home/.claude/settings.json} \
      "${pkgs.ccometixline}/bin/ccline" \
      || warnEcho "Claude statusLine not updated; fix ~/.claude/settings.json and rerun rebuild."
  '';

  # Merge the managed Codex footer status line; Codex keeps writing the rest of the file.
  home.activation.codexStatusLine = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run env PATH="${lib.makeBinPath [ pkgs.yq-go ]}:$PATH" \
      ${pkgs.bash}/bin/bash ${./scripts/sync-codex-statusline.sh} \
      "$HOME/.codex/config.toml" ${./home/.codex/tui.toml} \
      || warnEcho "Codex status line not updated; fix ~/.codex/config.toml and rerun rebuild."
  '';

  # OrbStack edits docker.json from its settings UI, so only merge the registry mirrors.
  # Restart the Docker engine in OrbStack to apply changes.
  home.activation.orbstackDockerMirrors = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run env PATH="${lib.makeBinPath [ pkgs.jq ]}:$PATH" \
      ${pkgs.bash}/bin/bash ${./scripts/sync-orbstack-docker.sh} \
      "$HOME/.orbstack/config/docker.json" \
      https://docker.m.daocloud.io https://docker.1ms.run \
      || warnEcho "OrbStack registry mirrors not updated; fix ~/.orbstack/config/docker.json and rerun rebuild."
  '';

  # Convert a Pi settings link left by older generations before linkGeneration removes it.
  home.activation.piSettingsMigration =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
      ''
        if [ -L "$HOME/.pi/agent/settings.json" ]; then
          run ${pkgs.bash}/bin/bash ${./scripts/init-pi-settings.sh} \
            "$HOME/.pi/agent/settings.json" ${./home/.pi/agent/settings.json}
        fi
      '';

  # 统一文件映射 (使用软链接便于实时修改)
  home.file = {
    ".gradle/gradle.properties".text = ''
      org.gradle.caching=true
      org.gradle.daemon.idletimeout=900000
    '';
    ".local/bin/heavy" = {
      source = ./scripts/heavy.sh;
      executable = true;
    };
    ".gradle/init.d/aliyun-mirrors.gradle".source = ./home/.gradle/init.d/aliyun-mirrors.gradle;
    ".m2/settings.xml".source = ./home/.m2/settings.xml;

    # Public identity configuration only; private keys and gh OAuth stay local.
    # Keep the legacy out-of-store sources intact until old generations are replaced.
    ".gitconfig".text =
      builtins.readFile ./home/.config/git/common.inc
      + ''
        [include]
          path = ~/.config/git/${githubAccount.login}.inc
      ''
      + lib.optionalString (profile == "work") ''
        [includeIf "gitdir:~/Developer/laozhu/"]
          path = ~/.config/git/laozhu.inc
        [includeIf "gitdir:~/Developer/beebat-dev/"]
          path = ~/.config/git/laozhu.inc
      '';
    ".config/git/ritchie-paid.inc" = lib.mkIf (profile == "work") {
      source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/git/ritchie-paid.inc";
    };
    ".ssh/config".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.ssh/config";
    ".config/git/laozhu.inc" =
      if profile == "home" then
        {
          # The single-account home machine keeps its personal key at the default path.
          text = lib.replaceStrings [ "id_ed25519_laozhu" ] [ "id_ed25519" ] (
            builtins.readFile ./home/.config/git/laozhu.inc
          );
        }
      else
        {
          source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/git/laozhu.inc";
        };
    ".config/direnv/direnvrc".text =
      githubEnvironment
      + lib.optionalString (profile == "work") (
        builtins.readFile ./home/.config/direnv/work-secrets.envrc
      )
      + githubToken;
    "Developer/paid-inc/.envrc".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/direnv/github.envrc";
    "Developer/laozhu/.envrc".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/direnv/github.envrc";
    "Developer/beebat-dev/.envrc".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/direnv/github.envrc";
    # Orca worktrees of work repositories load the same secrets as ~/Developer/paid-inc.
    "orca/workspaces/.envrc" = lib.mkIf (profile == "work") {
      source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/direnv/github.envrc";
    };

    # 基础应用配置
    ".config/wezterm".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
    ".config/herdr".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
    ".config/sing-box/config.json".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/state/sing-box/config.json";

    # 只接管仓库维护的 Pi 资源，凭证、会话和缓存继续保留在本机
    ".pi/agent/themes/rose-pine-moon.json".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/themes/rose-pine-moon.json";
    ".pi/agent/extensions/terminal-status-title.js".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/extensions/terminal-status-title.js";

    ".claude/ccline/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/ccline/config.toml";

    # AI Agents 配置文件注入
    ".claude/CLAUDE.md".source = claudeContext;
    ".claude/AGENTS.md".source = sharedAgentContext;
    ".pi/agent/AGENTS.md".source = sharedAgentContext;
    ".codex/AGENTS.md".source = sharedAgentContext;
  };
}
