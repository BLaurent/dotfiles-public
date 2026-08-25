local M = {}

local languages = require("config.languages")
local mason_loaded = false
local formatters_synced = false
local dap_loaded = false

local function add_unique(list, value)
  if not vim.tbl_contains(list, value) then
    list[#list + 1] = value
  end
end

local function collect_tools()
  local tools = { lsp = {}, formatters = {}, dap = {} }

  for _, config in ipairs(languages) do
    for _, server in ipairs(config.mason or {}) do
      add_unique(tools.lsp, server)
    end
    for _, formatter in ipairs(config.formatter or {}) do
      add_unique(tools.formatters, formatter)
    end
    for _, adapter in ipairs(config.dap or {}) do
      add_unique(tools.dap, adapter)
    end
  end

  return tools
end

M.tools = collect_tools()

function M.setup()
  if mason_loaded then
    return
  end
  mason_loaded = true

  vim.pack.add({
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/zapling/mason-conform.nvim",
  }, { confirm = false, load = true })

  require("mason").setup({
    registries = {
      "github:mason-org/mason-registry",
    },
    ui = {
      border = require("config.ui.border").default_border,
      keymaps = {
        toggle_server_expand = "<CR>",
        install_server = "i",
        update_server = "u",
        check_server_version = "c",
        update_all_servers = "U",
        check_outdated_servers = "C",
        uninstall_server = "X",
        cancel_installation = "<C-c>",
      },
    },
  })
end

function M.sync_formatters()
  if formatters_synced then
    return
  end
  formatters_synced = true
  M.setup()
  require("mason-conform").setup({
    ensure_installed = M.tools.formatters,
    automatic_installation = true,
  })
end

---@return table dap
function M.load_dap()
  if dap_loaded then
    return require("dap")
  end
  dap_loaded = true

  vim.pack.add({
    "https://github.com/mfussenegger/nvim-dap",
    "https://github.com/jay-babu/mason-nvim-dap.nvim",
  }, { confirm = false, load = true })

  if vim.g.dotfile_config_type ~= "minimal" and #M.tools.dap > 0 then
    M.setup()
    require("mason-nvim-dap").setup({
      ensure_installed = M.tools.dap,
      automatic_installation = true,
      handlers = {},
    })
  end

  return require("dap")
end

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Mason*",
  callback = function()
    M.setup()
    M.sync_formatters()
  end,
  desc = "Load Mason and synchronize formatters on first use",
})

vim.api.nvim_create_user_command("DapLoad", M.load_dap, {
  desc = "Load nvim-dap and configured adapters",
})

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Dap*",
  callback = M.load_dap,
  desc = "Load nvim-dap on first Dap command",
})

return M
