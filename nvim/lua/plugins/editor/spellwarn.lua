local idle = require("config.idle")
local loaded = false

local function setup_spellwarn()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({ "https://github.com/ravibrock/spellwarn.nvim" }, {
    confirm = false,
    load = true,
  })
  require("spellwarn").setup({
    ft_default = false,
    ft_config = {
      markdown = true,
    },
    max_file_size = 600,
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    idle.enqueue("spellwarn", setup_spellwarn, 30)
  end,
  desc = "Load Markdown spelling diagnostics while idle",
})
