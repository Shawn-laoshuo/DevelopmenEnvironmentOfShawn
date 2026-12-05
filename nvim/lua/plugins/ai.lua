-- Inline FIM completion through DeepSeek Flash, using DEEPSEEK_API_KEY.
--
-- The API key is read at request time from the same place omp stores it, so the
-- secret is never copied into this config or into the nix/nvim repo.
-- Automatic ghost text waits for a pause in code files.
-- Ctrl-g sequences work over SSH without relying on macOS Option/Meta handling.

local function dotenv_value(path, name)
  local file = io.open(vim.fn.expand(path), "r")
  if not file then
    return nil
  end
  local value
  for line in file:lines() do
    local raw = line:match("^%s*" .. name .. "%s*=(.+)$")
    if raw then
      value = raw:gsub("^[\"']", ""):gsub("[\"']%s*$", ""):gsub("%s+$", "")
    end
  end
  file:close()
  return value
end

local function deepseek_api_key()
  return vim.env.DEEPSEEK_API_KEY or dotenv_value("~/.omp/agent/.env", "DEEPSEEK_API_KEY")
end

return {
  {
    "milanglacier/minuet-ai.nvim",
    dependencies = { { "Saghen/blink.cmp", optional = true } },
    config = function()
      require("minuet").setup({
        provider = "openai_fim_compatible",
        provider_options = {
          openai_fim_compatible = {
            name = "DeepSeek",
            model = "deepseek-flash",
            end_point = "https://api.deepseek.com/beta/completions",
            api_key = deepseek_api_key,
            stream = true,
            optional = {
              max_tokens = 128,
              stop = { "\n" },
            },
          },
        },
        -- Only virtual text requests automatically; the AI menu remains manual.
        blink = { enable_auto_complete = false },
        virtualtext = {
          auto_trigger_ft = {
            "python", "lua", "c", "cpp", "go", "rust",
            "javascript", "javascriptreact", "typescript", "typescriptreact",
          },
          show_on_completion_menu = true,
          keymap = {
            next = "<C-g>n",
            accept_line = "<C-g>a",
            prev = "<C-g>p",
            dismiss = "<C-g>e",
          },
        },
        context_window = 3000,
        debounce = 1100,
        throttle = 3000,
        request_timeout = 12,
        n_completions = 1,
        notify = "warn",
      })
    end,
  },
  {
    "Saghen/blink.cmp",
    opts = function(_, opts)
      opts.sources = opts.sources or {}
      -- Replaces the list, which LazyVim's merging had duplicated.
      opts.sources.default = { "lsp", "path", "snippets", "buffer" }
      opts.sources.providers = opts.sources.providers or {}
      opts.sources.providers.minuet = {
        name = "minuet",
        module = "minuet.blink",
        async = true,
        score_offset = 100,
        timeout_ms = 21000,
      }
      opts.keymap = opts.keymap or {}
      opts.keymap["<C-g>y"] = {
        function(cmp)
          cmp.show({ providers = { "minuet" } })
        end,
      }
      opts.completion = opts.completion or {}
      -- Minuet owns inline suggestions; Blink still provides its normal menu.
      opts.completion.ghost_text = { enabled = false }
      opts.completion.trigger = vim.tbl_extend("force", opts.completion.trigger or {}, {
        prefetch_on_insert = false,
      })
    end,
  },
}
