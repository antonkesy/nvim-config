-- LSPs and tools installed by Home Manager (home/modules/nvim.nix); keep mason from duplicating them
local nix_servers = { "clangd", "lua_ls", "pyright", "ruff", "jdtls", "neocmakelsp", "marksman", "yamlls", "bashls" }
local nix_tools = { stylua = true, shfmt = true, shellcheck = true, ruff = true, ["markdownlint-cli2"] = true }

return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      for _, server in ipairs(nix_servers) do
        local sopts = opts.servers[server]
        sopts = type(sopts) == "table" and sopts or {}
        sopts.mason = false
        opts.servers[server] = sopts
      end
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- dedupe too: clangd and rust extras both add codelldb, and a double install trips mason's assert
      local seen = {}
      opts.ensure_installed = vim.tbl_filter(function(tool)
        if nix_tools[tool] or seen[tool] then
          return false
        end
        seen[tool] = true
        return true
      end, opts.ensure_installed or {})
    end,
  },
  {
    -- LazyVim adds a lombok javaagent from $MASON/share/jdtls, absent with the nix jdtls
    "mfussenegger/nvim-jdtls",
    optional = true,
    opts = function(_, opts)
      opts.cmd = { vim.fn.exepath("jdtls") }
    end,
  },
  {
    -- rust-analyzer-nix (home/modules/nvim.nix); plain rust-analyzer on PATH is rustup's proxy
    "mrcjkb/rustaceanvim",
    optional = true,
    opts = function(_, opts)
      if vim.fn.executable("rust-analyzer-nix") == 1 then
        opts.server = opts.server or {}
        opts.server.cmd = { "rust-analyzer-nix" }
      end
    end,
  },
}
