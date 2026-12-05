return {
  {
    "saghen/blink.cmp",
    opts = {
      -- Tab accepts one line of Minuet text and moves through snippet placeholders.
      keymap = {
        preset = "super-tab",
        ["<Tab>"] = {
          function(cmp)
            local loaded, virtualtext = pcall(require, "minuet.virtualtext")
            if loaded and virtualtext.action.is_visible() then
              cmp.hide()
              virtualtext.action.accept_line()
              return true
            end
            if cmp.snippet_active() then
              return cmp.accept()
            end
            return cmp.select_and_accept()
          end,
          "snippet_forward",
          "fallback",
        },
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
      },
      completion = {
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        ghost_text = { enabled = true },
      },
      signature = { enabled = true },
    },
  },
}
