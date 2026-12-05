# DevelopmentEnvOfShawn

Shawn 的 Neovim/LazyVim 配置仓库，包含 Minuet AI 补全设置。`nvim/` 是唯一的配置来源。

## 新机器安装

先安装 Git、Neovim 0.11 或更新版本及网络可用的插件依赖，然后：

```bash
git clone <本仓库的远程地址> ~/DevelopmentEnvOfShawn
~/DevelopmentEnvOfShawn/install.sh
nvim
```

`install.sh` 将 `~/.config/nvim` 链接到仓库的 `nvim/`。如果目标位置已有配置，脚本会先将它改名备份；重复运行不会重复备份。首次启动 Neovim 时，LazyVim 会按 `nvim/lazy-lock.json` 安装插件。

Minuet 的 DeepSeek 密钥不保存在仓库中。它从环境变量 `DEEPSEEK_API_KEY` 或 `~/.omp/agent/.env` 的同名项读取。换机器时需在本机重新提供密钥。

## 日常修改

直接编辑 `~/.config/nvim` 下的文件，修改会落在本仓库的 `nvim/` 中。完成后在仓库运行：

```bash
git status
git add nvim
git commit -m "Update Neovim configuration"
```

当前机器没有独立的 `~/.vimrc`、`~/.gvimrc` 或 `~/.vim/` 配置；若今后新增，可再纳入仓库和安装脚本。
