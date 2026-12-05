return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      sources = {
        explorer = {
          hidden = true,
          include = { ".env", ".env.*" },
        },
        files = {
          hidden = true,
          include = { ".env", ".env.*" },
        },
      },
    },
  },
}
