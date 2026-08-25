local idle = require("config.idle")

local function setup_inline_diagnostics()
  vim.pack.add({
    "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
  }, { confirm = false, load = true })

  local colors = require("catppuccin.palettes").get_palette("mocha")
  require("tiny-inline-diagnostic").setup({
    hi = { mixing_color = colors.surface0 },
    options = {
      multilines = { enabled = true, always_show = false },
      virt_texts = { priority = 2048 },
      override_open_float = true,
    },
    disabled_ft = {},
  })
end

vim.api.nvim_create_autocmd("LspAttach", {
  once = true,
  callback = function()
    idle.enqueue("inline-diagnostics", setup_inline_diagnostics, 30)
  end,
  desc = "Load inline diagnostics while idle",
})

vim.keymap.set("n", "<leader>cd", function()
  vim.diagnostic.open_float()
end, { desc = "Line Diagnostics" })
