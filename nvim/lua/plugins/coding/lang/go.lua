vim.api.nvim_create_autocmd("FileType", {
  pattern = "go",
  once = true,
  callback = function()
    require("plugins.coding.neotest").register_adapter("neotest-golang", function()
      vim.pack.add({
        "https://github.com/fredrikaverpil/neotest-golang",
      }, { confirm = false, load = true })

      return require("neotest-golang")({
        go_test_args = {
          "-v",
          "-timeout=60s",
        },
      })
    end)
  end,
  desc = "Load Neotest Go adapter",
})
