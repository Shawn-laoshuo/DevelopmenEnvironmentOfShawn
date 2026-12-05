# DevelopmentEnvOfShawn

Shawn 的 Neovim/LazyVim 配置备份，包含 Minuet AI 补全设置。

## 内容

- `nvim/`：`~/.config/nvim` 的配置快照，包括 LazyVim 插件设置、锁文件、键位、Minuet 配置和本地验证脚本。
- 当前机器没有独立的 `~/.vimrc`、`~/.gvimrc` 或 `~/.vim/` 配置。

## 恢复

在新机器上安装 Neovim 和 Git 后，将 `nvim/` 内的文件复制到 `~/.config/nvim/`，然后启动 `nvim` 安装锁定的插件版本。

Minuet 的 API 密钥不在仓库中。它从环境变量 `DEEPSEEK_API_KEY` 或 `~/.omp/agent/.env` 读取；恢复时需自行配置。

如后续修改了本机配置，请重新同步 `~/.config/nvim/` 到本仓库并提交。此仓库只是快照，不会自动同步。
