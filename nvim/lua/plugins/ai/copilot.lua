local M = {}
local idle = require("config.idle")
local loaded = false

function M.setup()
  if loaded then
    return require("copilot")
  end
  loaded = true

  vim.pack.add({ "https://github.com/zbirenbaum/copilot.lua" })

  local copilot = require("copilot")
  copilot.setup({
    server = {
      type = "binary",
    },
    filetypes = {
      markdown = true,
      yaml = true,
    },
    nes = {
      enabled = false,
    },
    copilot_node_command = vim.fn.expand("$HOME")
      .. "/.local/share/mise/installs/node/26.3.0/bin/node",
    server_opts_overrides = {
      settings = {
        advanced = {
          listCount = 10, -- #completions for panel
          inlineSuggestCount = 4, -- #completions for getCompletions
        },
      },
    },
    should_attach = function(bufnr, bufname)
      local filetype = vim.bo[bufnr].filetype

      if filetype == "AgenticInput" then
        return true
      end

      -- Delegate to default behavior for all other buffers
      local default_should_attach = require("copilot.config.should_attach").default
      return default_should_attach(bufnr, bufname)
    end,
  })
  return copilot
end

idle.enqueue("copilot", M.setup, 50)

vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = function()
    idle.run_now("copilot", M.setup)
  end,
})

return M
