local M = {}

local idle = require("config.idle")
local helpview

function M.setup()
  if helpview then
    return helpview
  end

  require("plugins.coding.mini").setup_icons()
  vim.pack.add({
    "https://github.com/OXY2DEV/helpview.nvim",
  }, { confirm = false, load = true })

  helpview = require("helpview")
  helpview.setup({
    renderers = {},
    preview = {
      enable = true,
      enable_hybrid_mode = true,
      modes = { "n", "c", "no" },
      hybrid_modes = {},
      linewise_hybrid_mode = false,
      filetypes = { "help" },
      ignore_previews = {},
      ignore_buftypes = {},
      condition = nil,
      max_buf_lines = 500,
      draw_range = { 2 * vim.o.lines, 2 * vim.o.lines },
      edit_range = { 0, 0 },
      debounce = 150,
      callbacks = {},
      icon_provider = "mini",
      splitview_winopts = { split = "right" },
      preview_winopts = { width = 80 },
    },
    vimdoc = {
      arguments = {},
      code_blocks = {},
      headings = {},
      highlight_groups = {},
      horizontal_rules = {},
      inline_codes = {},
      keycodes = {},
      modelines = {},
      notes = {},
      optionlinks = {},
      tags = {},
      taglinks = {},
      urls = {},
    },
  })

  if vim.bo.filetype == "help" then
    helpview.actions.attach(0)
    helpview.render(0)
  end
  return helpview
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "help",
  callback = function()
    idle.enqueue("helpview", M.setup, 30)
  end,
  desc = "Load help rendering while idle",
})

return M
