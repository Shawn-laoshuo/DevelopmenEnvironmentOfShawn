-- Run: nvim --headless -u NONE -l tests/minuet_auto.lua
-- Isolated fixtures: no network requests or API keys are used.
local config_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/minuet-ai.nvim")
local specs = dofile(config_dir .. "/lua/plugins/ai.lua")
specs[1].config()
local minuet = require("minuet")
local action = require("minuet.virtualtext").action
local calls = 0
package.loaded["minuet.backends.openai_fim_compatible"] = {
  complete = function(_, callback)
    calls = calls + 1
    callback({ "return total" })
  end,
}

-- A fake clock exercises the real scheduler without sleeping for its cooldown.
local now, timers = 0, {}
vim.defer_fn = function(callback, delay)
  local timer = { due = now + delay, closed = false }
  function timer:is_closing() return self.closed end
  function timer:stop() self.closed = true end
  function timer:close() self.closed = true end
  timer.callback = callback
  timers[#timers + 1] = timer
  return timer
end
local function advance(ms)
  local target = now + ms
  while true do
    local next_timer
    for _, timer in ipairs(timers) do
      if not timer.closed and timer.due <= target and (not next_timer or timer.due < next_timer.due) then
        next_timer = timer
      end
    end
    if not next_timer then break end
    now = next_timer.due
    next_timer.closed = true
    next_timer.callback()
  end
  now = target
end
vim.fn.mode = function() return "i" end
local function event(name)
  vim.api.nvim_exec_autocmds(name, { buffer = 0 })
end
local function buffer(ft)
  vim.cmd("enew!")
  vim.bo.filetype = ft
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "    " })
  vim.api.nvim_win_set_cursor(0, { 1, 4 })
end

buffer("markdown")
event("InsertEnter")
advance(2000)
assert(calls == 0, "prose must not request automatic completion")
buffer("python")
event("InsertEnter")
advance(300)
event("CursorMovedI")
advance(minuet.config.debounce - 1)
assert(calls == 0, "typing must reset the idle delay")
advance(1)
assert(calls == 1 and action.is_visible(), "idle code must show a suggestion")

local keymap = vim.fn.maparg("<C-g>e", "i", false, true)
keymap.callback()
assert(not action.is_visible(), "Ctrl-g e must dismiss the suggestion")
event("CursorMovedI")
advance(minuet.config.debounce - 1)
assert(calls == 1, "the next request must still wait for an idle pause")
advance(1)
assert(calls == 1, "throttle must suppress repeated requests")
advance(minuet.config.throttle)
event("CursorMovedI")
advance(minuet.config.debounce)
assert(calls == 2, "completion should resume after cooldown")
vim.fn.maparg("<C-g>a", "i", false, true).callback()
assert(vim.wait(100, function()
  return vim.api.nvim_get_current_line():find("return total", 1, true) ~= nil
end), "Ctrl-g a must insert the suggestion")

action.disable_auto_trigger()
event("InsertEnter")
advance(minuet.config.debounce)
assert(calls == 2, "disabled automatic completion must not request again")
local opts = { completion = { ghost_text = { enabled = true } } }
specs[2].opts(nil, opts)
assert(not opts.completion.ghost_text.enabled, "Blink must not overlap Minuet ghost text")
print("PASS: excluded filetypes, idle debounce, rate limit, dismissal, acceptance, disable, non-overlapping ghost text")

local tab = dofile(config_dir .. "/lua/plugins/completion.lua")[1].opts.keymap["<Tab>"][1]
buffer("python")
advance(minuet.config.throttle)
event("InsertEnter")
advance(minuet.config.debounce)
local hidden = false
assert(tab({ hide = function() hidden = true end }) == true)
assert(hidden, "Tab must hide the ordinary menu before accepting AI text")
assert(vim.wait(100, function()
  return vim.api.nvim_get_current_line():find("return total", 1, true) ~= nil
end), "Tab must insert the AI suggestion")
assert(tab({
  snippet_active = function() return false end,
  select_and_accept = function() return false end,
}) == false, "Tab must fall through to indentation when no suggestion exists")
assert(tab({
  snippet_active = function() return true end,
  accept = function() return true end,
}) == true, "Tab must preserve ordinary snippet completion")
print("PASS: Tab accepts AI text and preserves completion/indentation fallbacks")
