local idle = require("config.idle")

local filetypes = { "typescript", "typescriptreact", "typescript.tsx" }

vim.api.nvim_create_autocmd("FileType", {
  pattern = filetypes,
  once = true,
  callback = function()
    idle.enqueue("ts-dap", function()
      require("plugins.coding.lang.js").setup_dap(filetypes)
    end, 20)
  end,
  desc = "Configure TS DAP while idle",
})
