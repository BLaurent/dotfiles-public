local idle = require("config.idle")
local loaded = false

local function setup_clangd_extensions()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({
    "https://github.com/p00f/clangd_extensions.nvim",
  }, { confirm = false, load = true })

  local border = require("config.ui.border").default_border
  require("clangd_extensions").setup({
    memory_usage = { border = border },
    symbol_info = { border = border },
  })
end

local function setup_dap()
  local dap = require("plugins.coding.dap").ensure()

  -- mason-nvim-dap registers the codelldb adapter and launch configurations from the
  -- installed codelldb package; add the missing attach configuration here.
  local attach = {
    type = "codelldb",
    request = "attach",
    name = "Attach to process",
    pid = require("dap.utils").pick_process,
    cwd = "${workspaceFolder}",
  }

  for _, ft in ipairs({ "c", "cpp" }) do
    dap.configurations[ft] = dap.configurations[ft] or {}
    table.insert(dap.configurations[ft], attach)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" },
  once = true,
  callback = function()
    idle.enqueue("clangd-extensions", setup_clangd_extensions, 20)
    idle.enqueue("cpp-dap", setup_dap, 20)
  end,
  desc = "Load clangd extensions while idle",
})
