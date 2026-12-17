-- mark children (:terminal shells) as running inside this nvim; zsh refuses
-- to start nvim or lazygit while this pid is an ancestor (dotfiles: zsh/nvim.zsh)
vim.env.AK_NVIM_TERMINAL_PID_453C94DE2539 = tostring(vim.fn.getpid())

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
