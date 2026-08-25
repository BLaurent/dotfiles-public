vim.g._start_time = vim.uv.hrtime()

vim.loader.enable()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.env.PATH = table.concat({
  vim.env.PATH,
  vim.fs.joinpath(vim.env.HOME, ".local/share/mise/shims"),
  vim.fs.joinpath(vim.env.HOME, "Library/pnpm"),
}, ":")

require("config")

require("plugins.coding")
require("plugins.editor")
require("plugins.ui")
require("plugins.git.gitsigns")
require("plugins.git.diffview")
require("plugins.ai")
require("plugins.lsp")

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      local elapsed_ms = (vim.uv.hrtime() - vim.g._start_time) / 1e6
      -- Deferred idle tasks are intentionally excluded from this first-paint metric.
      local loaded_plugins = 0
      for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
        if plugin.active then
          loaded_plugins = loaded_plugins + 1
        end
      end
      vim.notify(
        ("UI ready with %d active plugins in %.1f ms"):format(loaded_plugins, elapsed_ms),
        vim.log.levels.INFO,
        { title = "UI ready" }
      )
    end)
  end,
  desc = "Report startup performance",
})
