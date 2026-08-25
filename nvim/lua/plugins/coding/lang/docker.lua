local idle = require("config.idle")

local loaded = false

local function setup_dap()
  if loaded then
    return
  end
  loaded = true

  require("plugins.coding.dap").ensure()

  vim.pack.add({
    "https://github.com/docker/nvim-dap-docker",
  }, { confirm = false, load = true })

  require("dap-docker").setup({})
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "dockerfile",
  once = true,
  callback = function()
    idle.enqueue("docker-dap", setup_dap, 20)
  end,
  desc = "Configure Docker DAP while idle",
})
