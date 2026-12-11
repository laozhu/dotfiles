# 软件安装列表

安装清单以 [software.json](../software.json) 为准。每台 Mac 安装 shared 和对应的 home only 或 work only。
本页列出配置要求，不记录随机器变化的安装状态。

Git、Bash/Zsh、GNU Make、curl、unzip 等基础工具保留现有 Nix 配置，按约定不列入本表。
C/C++ 编译和链接使用 Xcode Command Line Tools 的系统 `cc`，不在全局 profile 安装 Nix GCC：
它的 wrapper 只适合 Nix 构建环境，全局使用时 Rust 等工具链会链接失败。
Homebrew Python 是明确替换系统版本的工具，因此保留。RabbitPro 和 Bitdefender 列为人工安装项，
只检测安装状态，bootstrap/rebuild 不负责安装。

## Shared

两台 Mac 共用。

| 软件                                 | 类型      | 命令                    | 安装方式                  |
| ------------------------------------ | --------- | ----------------------- | ------------------------- |
| ChatGPT                              | GUI       | -                       | Homebrew Cask             |
| Claude                               | GUI       | -                       | Homebrew Cask             |
| DeepSeek Harness                     | GUI       | -                       | Homebrew Cask             |
| Google Gemini                        | GUI       | -                       | Homebrew Cask             |
| Google Chrome                        | GUI       | -                       | Homebrew Cask             |
| Antigravity IDE                      | GUI + CLI | `antigravity-ide`       | Homebrew Cask             |
| VS Code                              | GUI + CLI | `code`                  | Homebrew Cask             |
| Grok Build（原 Cursor）              | GUI + CLI | `cursor` / `grok-build` | Homebrew Cask             |
| T3 Code                              | GUI       | -                       | Homebrew Cask             |
| WezTerm                              | GUI + CLI | `wezterm`               | Homebrew Cask             |
| SFM                                  | GUI       | -                       | Homebrew Cask             |
| 豆包输入法                           | GUI       | -                       | Homebrew Cask             |
| ImageOptim                           | GUI       | -                       | Homebrew Cask             |
| Keka                                 | GUI       | -                       | Homebrew Cask             |
| Shottr                               | GUI       | -                       | Homebrew Cask             |
| Bitwarden                            | GUI       | -                       | Homebrew Cask             |
| 微信                                 | GUI       | -                       | Homebrew Cask             |
| 微信开发者工具                       | GUI + CLI | `cli`                   | Homebrew Cask             |
| OrbStack / Docker / Compose / buildx | GUI + CLI | `orb` / `docker`        | Homebrew Cask             |
| Orca                                 | GUI + CLI | `orca`                  | Homebrew Cask             |
| antiburn                             | GUI       | -                       | Homebrew Cask             |
| Codex CLI                            | CLI       | `codex`                 | Homebrew Cask             |
| ngrok                                | CLI       | `ngrok`                 | Homebrew Cask             |
| Python 3 / pip3                      | CLI       | `python3` / `pip3`      | Homebrew Formula          |
| OpenJDK                              | CLI       | `java` / `javac`        | Homebrew Formula          |
| Gradle                               | CLI       | `gradle`                | Homebrew Formula          |
| OpenSSL                              | CLI       | `openssl`               | Homebrew Formula          |
| libpq                                | CLI       | `psql` / `pg_dump`      | Homebrew Formula          |
| Vale                                 | CLI       | `vale`                  | Homebrew Formula          |
| im-select                            | CLI       | `im-select`             | Homebrew Formula          |
| mo                                   | CLI       | `mo`                    | Homebrew Formula          |
| ripgrep                              | CLI       | `rg`                    | Nix                       |
| miniserve                            | CLI       | `miniserve`             | Nix                       |
| qrtool                               | CLI       | `qrtool`                | Nix                       |
| fd                                   | CLI       | `fd`                    | Nix                       |
| fzf                                  | CLI       | `fzf`                   | Nix                       |
| jq                                   | CLI       | `jq`                    | Nix                       |
| yq (Mike Farah)                      | CLI       | `yq`                    | Nix                       |
| Lazygit                              | CLI       | `lazygit`               | Nix                       |
| tig                                  | CLI       | `tig`                   | Nix                       |
| Neovim                               | CLI       | `nvim`                  | Nix                       |
| GitHub CLI                           | CLI       | `gh`                    | Nix                       |
| age                                  | CLI       | `age`                   | Nix                       |
| Bitwarden CLI                        | CLI       | `bw`                    | Nix                       |
| SOPS                                 | CLI       | `sops`                  | Nix                       |
| sing-box                             | CLI       | `sing-box`              | Nix                       |
| wget                                 | CLI       | `wget`                  | Nix                       |
| Node.js / npm / npx                  | CLI       | `node` / `npm` / `npx`  | Nix                       |
| pnpm / pnpx                          | CLI       | `pnpm` / `pnpx`         | Nix                       |
| Bun                                  | CLI       | `bun`                   | Nix                       |
| uv / uvx                             | CLI       | `uv` / `uvx`            | Nix                       |
| Bitwarden Secrets Manager            | CLI       | `bws`                   | Nix                       |
| rustup / Rust / Cargo                | CLI       | `rustup`                | Nix                       |
| proto                                | CLI       | `proto`                 | Nix                       |
| Caddy                                | CLI       | `caddy`                 | Nix                       |
| FFmpeg / ffprobe                     | CLI       | `ffmpeg` / `ffprobe`    | Nix                       |
| Herdr                                | CLI       | `herdr`                 | Nix                       |
| Kimi Code                            | CLI       | `kimi`                  | Nix                       |
| Pi                                   | CLI       | `pi`                    | Nix                       |
| Hack Nerd Font                       | Font      | -                       | Nix                       |
| DeepSeek Harness CLI                 | CLI       | `dsh`                   | Nix / llm-agents.nix      |
| DeepSeek Harness TUI                 | TUI       | `dsh tui`               | DSH plugin / Home Manager |
| CCometixLine                         | CLI       | `ccline`                | Nix / 官方 macOS 二进制   |
| Claude Code                          | CLI       | `claude`                | Nix / llm-agents.nix      |
| Antigravity CLI                      | CLI       | `agy`                   | Nix / llm-agents.nix      |
| Git LFS                              | CLI       | `git-lfs`               | Nix / Home Manager        |
| direnv                               | CLI       | `direnv`                | Nix / Home Manager        |
| Starship                             | CLI       | `starship`              | Nix / Home Manager        |
| Kotlin                               | CLI       | -                       | 项目 Gradle 插件          |

## Home only

仅家用电脑安装，RabbitPro 为人工项。

| 软件           | 类型 | 命令 | 安装方式      |
| -------------- | ---- | ---- | ------------- |
| Steam          | GUI  | -    | Homebrew Cask |
| UU 加速器      | GUI  | -    | Homebrew Cask |
| Logitech G HUB | GUI  | -    | Homebrew Cask |
| 腾讯会议       | GUI  | -    | Homebrew Cask |
| RabbitPro      | GUI  | -    | 人工安装      |

## Work only

仅工作电脑安装，Bitdefender 为人工项。

| 软件               | 类型          | 命令       | 安装方式                 |
| ------------------ | ------------- | ---------- | ------------------------ |
| Slack              | GUI           | -          | Homebrew Cask            |
| NordPass           | GUI           | -          | Homebrew Cask            |
| Granola            | GUI           | -          | Homebrew Cask            |
| Loom               | GUI           | -          | Homebrew Cask            |
| Slack CLI          | CLI           | `slack`    | Homebrew Cask            |
| Atlassian CLI      | CLI           | `acli`     | Homebrew Formula         |
| NordPass CLI       | CLI           | `np`       | Homebrew Formula         |
| AWS CLI            | CLI           | `aws`      | Homebrew Formula         |
| AWS SAM CLI        | CLI           | `sam`      | Homebrew Formula         |
| Temporal CLI       | CLI           | `temporal` | Homebrew Formula         |
| Temporal Cloud CLI | CLI           | `tcld`     | Homebrew Formula         |
| OpenJDK 21         | CLI           | `java`     | Homebrew Formula         |
| qpdf               | CLI           | `qpdf`     | Nix                      |
| Bitdefender        | GUI / Service | -          | 公司安装包 / MDM（人工） |

## 安装说明

- **SFM / sing-box**：新机先手动安装 SFM 准备网络，后续由 Homebrew 管理。sing-box CLI
  仅用于配置校验，不启动独立服务；SFM 负责代理运行、Network Extension 和 TUN。
- **OrbStack**：提供 Docker、Compose 和 buildx，不重复安装 Docker Desktop、Podman 或另一套 Compose。
  首次启动时按提示完成初始化。
- **Python / Java**：Python 3 使用 Homebrew 版本并优先于系统 Python；OpenJDK 使用 Homebrew
  默认版本，Gradle 使用对应的 `JAVA_HOME`。工作电脑额外安装 OpenJDK 21，并将其作为
  `java` 和 `JAVA_HOME` 的默认版本；两个 JDK 都注册到 `/usr/libexec/java_home`。Kotlin 由项目 Gradle 插件管理，不安装全局 `kotlinc`。
- **官方二进制**：pnpm、proto、uv、bws、sing-box、Herdr、Kimi Code 和 Pi 由 Nix 管理固定版本的
  官方 macOS 二进制；版本和校验值见 [macos-binaries.json](../macos-binaries.json)。
- **Logitech G HUB**：Homebrew 调用在线安装器，仍需联网下载软件主体。安装记录存在不代表应用安装成功；
  网络失败时见 [独立生成代理配置](sing-box.md#rebuild-被软件下载卡住时)。
- **RabbitPro**：用户自行安装到 `/Applications` 或 `~/Applications`，检查脚本会识别这两个位置。
- **Bitdefender**：需使用公司的安装包或 MDM，不通过通用 cask 猜测企业版本。
- **项目格式化工具**：Oxfmt、shfmt、nixfmt、StyLua 通过 `format.sh` 按需提供，不全局安装。

## 开发工具默认设置

两台 Mac 共用以下设置，由 Home Manager 管理：

| 工具   | 默认设置                                                                                                                                                                                                 |
| ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| PATH   | 加入 `~/.local/bin`、`~/.cargo/bin`、`~/.proto/shims`、`~/.proto/bin`，Homebrew 和 Nix 管理的工具保持优先                                                                                                |
| uv     | `python-preference = "system"`，优先使用已安装且满足项目要求的 Python，仍允许下载缺少的版本                                                                                                              |
| Gradle | `~/.gradle/gradle.properties` 启用 `org.gradle.caching=true`，复用构建产物                                                                                                                               |
| Rust   | rustup 下载官方预编译工具链到 `~/.rustup`；激活时若没有默认工具链则安装 stable（默认 profile 含 clippy 和 rustfmt），`rebuild.sh --update` 运行 `rustup update`；项目可用 `rust-toolchain.toml` 固定版本 |
| fzf    | 普通搜索和 `Ctrl-T` 使用 fd，包含隐藏文件，遵守 `.gitignore` 并排除 `.git`                                                                                                                               |

Gradle 通过 `~/.gradle/init.d/aliyun-mirrors.gradle` 把 Maven Central、Google 和插件门户的地址改写为阿里云镜像，
项目自定义的仓库和顺序保持不变；Maven 的 `~/.m2/settings.xml` 只镜像 `central`，私有仓库不受影响。
OrbStack 的 `~/.orbstack/config/docker.json` 在激活时合并 `registry-mirrors`（DaoCloud、毫秒镜像），
保留应用内的其他设置；修改后需在 OrbStack 中重启 Docker 引擎。公共镜像可能限流或停止服务，失败时 Docker 会回退到 Docker Hub。

Gradle 不额外开启全局并行或配置缓存；项目可用 `--no-build-cache` 临时禁用构建缓存。

## 检查本机安装状态

在仓库根目录执行，输出软件名称、分组、类型、声明的安装方式、安装状态及检测依据：

```bash
node scripts/software-inventory.mjs --profile home
```

工作电脑使用 `--profile work`；不指定 profile 则显示全部分组。导出 Markdown 或 JSON：

```bash
node scripts/software-inventory.mjs --profile home > software-status.md
node scripts/software-inventory.mjs --profile home --json
```

脚本需要 Node.js，只读取应用文件和命令路径，不启动应用或读取凭证。
检测结果不代表应用已登录、系统权限已批准或服务可用。安装与分组选择见 [README](../README.md)。
