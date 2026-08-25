vim.pack.add({ { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } })

require("catppuccin").setup({
  flavour = "mocha", -- latte, frappe, macchiato, mocha
  transparent_background = true,
  float = {
    transparent = true,
  },
  default_integrations = false,
  integrations = {
    blink_cmp = {
      style = "bordered",
    },
    blink_indent = true,
    dashboard = true,
    gitsigns = true,
    markdown = true,
    mini = true,
    render_markdown = true,
    snacks = {
      enabled = true,
    },
  },
})

vim.cmd.colorscheme("catppuccin-nvim")
