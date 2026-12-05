# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## Minuet AI 补全（SSH / macOS）

配置位于 `lua/plugins/ai.lua`，重启 Neovim 后生效。

- Python、Lua、C/C++、Go、Rust、JavaScript/TypeScript（含 JSX/TSX）会在停笔后自动显示灰字建议；每次只生成一行。
- Blink 普通补全菜单保持可用，不自动调用 AI。

插入模式下先按 `Ctrl-g`，松开后再按下列字母，无需 Option 键：

| 字母 | 操作 |
| --- | --- |
| `a` | 接受一行灰字 |
| `e` | 关闭当前建议 |
| `n` / `p` | 下一项 / 上一项；没有建议时手动请求 |
| `y` | 手动请求 AI 候选菜单 |

按 `Tab` 优先接受一行 AI 灰字；没有 AI 建议时保留普通补全、代码片段跳转及缩进。

自动补全会把光标附近代码发送给 DeepSeek Flash。凭证从环境变量 `DEEPSEEK_API_KEY` 或 `~/.omp/agent/.env` 的同名项读取；需使用 DeepSeek 的 API Key，不能使用 Moonshot Key。
