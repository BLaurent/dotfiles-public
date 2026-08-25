local loaded = false

local function setup_omp()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({ "https://github.com/rauls-kjarners/omp.nvim" })

  require("omp").setup({})
end

vim.keymap.set("n", "<leader>ao", function()
  setup_omp()
  Snacks.terminal.toggle("omp", {
    win = {
      position = "right",
      width = 0.4,
    },
  })
end, { desc = "Toggle Oh My Pi" })
