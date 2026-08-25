local idle = require("config.idle")

local function setup_blink_indent()
  vim.pack.add({ "https://github.com/saghen/blink.indent" }, {
    confirm = false,
    load = true,
  })
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  once = true,
  callback = function()
    idle.enqueue("blink-indent", setup_blink_indent, 30)
  end,
  desc = "Load indent guides while idle",
})
