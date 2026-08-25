vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  once = true,
  callback = function()
    require("plugins.coding.neotest").register_adapter("neotest-python", function()
      vim.pack.add({
        "https://github.com/nvim-neotest/neotest-python",
      }, { confirm = false, load = true })

      return require("neotest-python")({
        runner = "unittest",
      })
    end)
  end,
  desc = "Load Neotest Python adapter",
})
