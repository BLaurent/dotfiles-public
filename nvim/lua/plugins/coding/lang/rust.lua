local idle = require("config.idle")

local function setup_rustaceanvim()
  vim.g.rustaceanvim = {
    server = {
      default_settings = {
        ["rust-analyzer"] = {
          checkOnSave = false,
          diagnostics = {
            enable = false,
          },
        },
      },
    },
  }

  vim.pack.add({
    "https://github.com/mrcjkb/rustaceanvim",
    "https://github.com/alexpasmantier/krust.nvim",
  }, { confirm = false, load = true })

  local rust_ftplugin =
    vim.fs.joinpath(vim.fn.stdpath("data"), "site/pack/core/opt/rustaceanvim/ftplugin/rust.lua")
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].filetype == "rust" then
      vim.api.nvim_buf_call(bufnr, function()
        dofile(rust_ftplugin)
      end)
    end
  end
end

local function setup_neotest()
  require("plugins.coding.neotest").register_adapter("rustaceanvim", function()
    return require("rustaceanvim.neotest")
  end)
end

local function setup_bacon_ls()
  vim.lsp.config("bacon_ls", {
    settings = {
      bacon_ls = {
        backend = "cargo",
        cargo = {
          command = "clippy",
          checkOnSave = true,
        },
      },
    },
  })
  vim.lsp.enable("bacon_ls")
end

local function setup_rust()
  setup_rustaceanvim()
  setup_neotest()
  setup_bacon_ls()
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
  pattern = "*.rs",
  once = true,
  callback = function()
    idle.enqueue("rust-tooling", setup_rust, 20)
  end,
  desc = "Load Rust coding plugins while idle",
})
