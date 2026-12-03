-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local map = vim.keymap.set

-- lazygit
if vim.fn.executable("lazygit") == 1 then
  -- Snacks.lazygit toggles a persistent terminal per cwd; hide it (instead of
  -- quitting lazygit) with <C-g> so the next open resumes the same session.
  -- lazygit's own quit keys are disabled so q can't destroy the session.
  map("n", "<leader>gg", function()
    -- luacheck: globals Snacks LazyVim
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
  end, { desc = "Lazygit" })
end

-- qucik 'no highlight'
vim.keymap.set("n", "<leader>h", "<cmd>noh<CR>", { desc = "Clear search highlight" })

-- Claude Code terminal toggle (prefer gnai-claude wrapper for auth, e.g. on WSL)
local claude_cmd = vim.fn.executable("gnai-claude") == 1 and "gnai-claude"
  or vim.fn.executable("claude") == 1 and "claude"
  or nil
if claude_cmd then
  map({ "n", "t" }, "<C-Bslash>", function()
    -- luacheck: globals Snacks
    Snacks.terminal.toggle(claude_cmd, { cwd = vim.fn.getcwd() })
  end, { desc = "Toggle Claude terminal" })
end
