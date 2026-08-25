local idle = require("config.idle")

local loaded = false

local function setup_dap()
  if loaded then
    return
  end
  loaded = true

  local dap = require("plugins.coding.dap").ensure()

  vim.pack.add({
    "https://github.com/jbyuki/one-small-step-for-vimkind",
  }, { confirm = false, load = true })

  dap.adapters.nlua = function(callback, config)
    callback({ type = "server", host = config.host or "127.0.0.1", port = config.port or 8086 })
  end

  dap.configurations.lua = {
    {
      type = "nlua",
      request = "attach",
      name = "Attach to running Neovim instance",
      port = 8086,
    },
  }
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "lua",
  once = true,
  callback = function()
    idle.enqueue("lua-dap", setup_dap, 20)
  end,
  desc = "Configure Lua DAP while idle",
})

vim.keymap.set("n", "<leader>dl", function()
  setup_dap()
  require("osv").launch({ port = 8086 })
end, { desc = "DAP: Launch Neovim DAP server", noremap = true, silent = true })
