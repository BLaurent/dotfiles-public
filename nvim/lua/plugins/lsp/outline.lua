local loaded = false

local function setup_outline()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({
    "https://github.com/hedyhli/outline.nvim",
  }, { confirm = false, load = true })

  require("outline").setup({
    outline_window = {
      position = "right",
    },
    outline_items = {
      show_symbol_lineno = true,
    },
    providers = {
      lsp = {
        blacklist_clients = { "obsidian-ls" },
      },
    },
  })
end

vim.keymap.set("n", "<leader>o", function()
  setup_outline()
  vim.cmd("Outline")
end, { desc = "Toggle Outline" })
