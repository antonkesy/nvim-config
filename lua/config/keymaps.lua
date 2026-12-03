-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set

-- luacheck: globals Snacks LazyVim

-- Persistent side terminals (lazygit, Claude). Each key focuses its terminal;
-- pressing it again while that terminal is focused hides it and returns to the
-- editor. Switching hides the other terminal first.
local terms = {}

local function find(name)
  for _, t in ipairs(Snacks.terminal.list()) do
    local cmd = type(t.cmd) == "table" and t.cmd[1] or t.cmd
    if cmd == terms[name].match then
      return t
    end
  end
end

local function switch(name)
  local target = find(name)
  if target and target:win_valid() and target.win == vim.api.nvim_get_current_win() then
    target:hide()
    return
  end
  for other in pairs(terms) do
    local t = other ~= name and find(other)
    if t and t:win_valid() then
      t:hide()
    end
  end
  if target and target:win_valid() then
    target:focus()
  else
    terms[name].open()
  end
end

-- lazygit: quit keys are disabled so q can't destroy the session; <C-g> hides it.
if vim.fn.executable("lazygit") == 1 then
  terms.lazygit = {
    match = "lazygit",
    open = function()
      Snacks.lazygit({
        cwd = LazyVim.root.git(),
        config = {
          keybinding = {
            universal = {
              quit = "<disabled>",
              quitWithoutChangingDirectory = "<disabled>",
              ["quit-alt1"] = "<disabled>",
            },
          },
        },
        win = {
          width = 0.999,
          height = 0.999,
          border = "rounded",
          keys = {
            hide_lazygit = {
              "<C-g>",
              function(self)
                self:hide()
              end,
              mode = "t",
              desc = "Hide Lazygit",
            },
          },
        },
      })
    end,
  }
  map("n", "<leader>gg", function()
    switch("lazygit")
  end, { desc = "Lazygit" })
end

-- qucik 'no highlight'
vim.keymap.set("n", "<leader>h", "<cmd>noh<CR>", { desc = "Clear search highlight" })

-- Plain shell terminal (<C-/>, which arrives as <C-_> in most terminals)
terms.shell = {
  match = nil,
  open = function()
    Snacks.terminal.toggle(nil, { cwd = vim.fn.getcwd() })
  end,
}
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "t" }, lhs, function()
    switch("shell")
  end, { desc = "Toggle terminal" })
end

-- Claude Code terminal (prefer gnai-claude wrapper for auth, e.g. on WSL)
local claude_cmd = vim.fn.executable("gnai-claude") == 1 and "gnai-claude"
  or vim.fn.executable("claude") == 1 and "claude"
  or nil
if claude_cmd then
  terms.claude = {
    match = claude_cmd,
    open = function()
      Snacks.terminal.toggle(claude_cmd, { cwd = vim.fn.getcwd() })
    end,
  }
  map({ "n", "t" }, "<C-Bslash>", function()
    switch("claude")
  end, { desc = "Toggle Claude terminal" })
end
