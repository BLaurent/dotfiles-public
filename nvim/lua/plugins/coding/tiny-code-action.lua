local M = {}

local tiny_code_action

local function setup()
  if tiny_code_action then
    return tiny_code_action
  end

  vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/rachartier/tiny-code-action.nvim",
  }, { confirm = false, load = true })

  tiny_code_action = require("tiny-code-action")
  tiny_code_action.setup({
    backend = "delta",
    picker = {
      "buffer",
      opts = {
        hotkeys = true,
        auto_preview = true,
        hotkeys_mode = "text_diff_based",
      },
    },
    backend_opts = {
      delta = {
        header_lines_to_remove = 4,
        args = {
          "--line-numbers",
          "--syntax-theme=Catppuccin-mocha",
        },
      },
    },
  })

  return tiny_code_action
end

function M.code_action(opts)
  setup().code_action(opts or {})
end

return M
