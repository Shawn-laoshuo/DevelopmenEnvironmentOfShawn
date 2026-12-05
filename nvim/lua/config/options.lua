-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 让默认寄存器使用系统剪贴板（y/p 等都和系统剪贴板互通）
vim.opt.clipboard = "unnamedplus"

-- 桌面环境使用 Neovim 自动检测的系统剪贴板工具。
-- 无图形会话时使用 OSC52；读取剪贴板需要终端支持并允许 OSC52 查询。
if not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
  local osc52 = require("vim.ui.clipboard.osc52")
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = osc52.copy("+"),
      ["*"] = osc52.copy("*"),
    },
    paste = {
      ["+"] = osc52.paste("+"),
      ["*"] = osc52.paste("*"),
    },
  }
end

