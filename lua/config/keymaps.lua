-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set

-- luacheck: globals Snacks LazyVim

-- Full-screen terminal panels (shell, lazygit, Claude, Antigravity).
-- A panel's key focuses that panel and hides every other one, so panels never
-- stack. Pressing the key while the panel is focused hides it and returns to
-- the code.
---@param cmd? string|string[]
---@param opts fun(): snacks.terminal.Opts
---@param open? fun(opts: snacks.terminal.Opts) creates the terminal; Snacks.terminal.get by default
local function panel(cmd, opts, open)
  open = open or function(o)
    Snacks.terminal.get(cmd, o)
  end
  return function()
    local o = opts()
    local target = Snacks.terminal.get(cmd, vim.tbl_extend("force", o, { create = false }))
    -- snacks may still return an exited terminal
    if target and not target:buf_valid() then
      target = nil
    end
    if target and target:valid() and target.win == vim.api.nvim_get_current_win() then
      target:hide()
      return
    end
    for _, t in ipairs(Snacks.terminal.list()) do
      if t ~= target and t:valid() then
        t:hide()
      end
    end
    if target then
      target:show():focus()
    else
      open(o)
    end
  end
end

-- shell (<C-/> arrives as <C-_> in most terminals)
local shell = panel(nil, function()
  return { cwd = LazyVim.root() }
end)
map({ "n", "t" }, "<C-/>", shell, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<C-_>", shell, { desc = "which_key_ignore" })

-- lazygit: <leader>gg from the code; <leader> types into lazygit, so <C-g> hides it
if vim.fn.executable("lazygit") == 1 then
  map(
    "n",
    "<leader>gg",
    panel({ "lazygit" }, function()
      return {
        cwd = LazyVim.root.git(),
        win = {
          width = 0.999,
          height = 0.999,
          border = "rounded",
          keys = { hide_lazygit = { "<C-g>", "hide", mode = "t", desc = "Hide Lazygit" } },
        },
      }
    end, function(o)
      Snacks.lazygit(o)
    end),
    { desc = "Lazygit" }
  )
end

-- qucik 'no highlight'
vim.keymap.set("n", "<leader>h", "<cmd>noh<CR>", { desc = "Clear search highlight" })

-- Claude Code (prefer gnai-claude wrapper for auth, e.g. on WSL)
local claude_cmd = vim.fn.executable("gnai-claude") == 1 and "gnai-claude"
  or vim.fn.executable("claude") == 1 and "claude"
  or nil
if claude_cmd then
  map(
    { "n", "t" },
    "<C-Bslash>",
    panel(claude_cmd, function()
      return { cwd = vim.fn.getcwd() }
    end),
    { desc = "Toggle Claude terminal" }
  )
end

-- Antigravity CLI (overrides <C-]> tag jump; use gd instead)
if vim.fn.executable("agy") == 1 then
  map(
    { "n", "t" },
    "<C-]>",
    panel("agy", function()
      return { cwd = vim.fn.getcwd() }
    end),
    { desc = "Toggle Antigravity terminal" }
  )
end
