local loaded = false
local idle = require("config.idle")

local function setup_render_markdown()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
  }, { confirm = false, load = true })

  require("render-markdown").setup({
    file_types = { "markdown", "AgenticChat" },
    bullet = {
      enabled = true,
    },
    checkbox = {
      enabled = true,
      unchecked = {
        icon = "󰄱 ",
        highlight = "RenderMarkdownUnchecked",
      },
      checked = {
        icon = " ",
        highlight = "RenderMarkdownChecked",
      },
      custom = {
        todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
        rightarrow = { raw = "[>]", rendered = " ", highlight = "RenderMarkdownWarn" },
        tilde = { raw = "[~]", rendered = "󰅙 ", highlight = "RenderMarkdownError" },
        important = { raw = "[!]", rendered = " ", highlight = "RenderMarkdownWarn" },
      },
    },
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "AgenticChat" },
  callback = function()
    idle.enqueue("render-markdown", setup_render_markdown, 10)
  end,
})
