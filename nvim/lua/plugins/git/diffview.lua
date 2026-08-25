local loaded = false

local function setup_diffview()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/sindrets/diffview.nvim",
  }, { confirm = false, load = true })
end

Snacks.toggle({
  name = "Diffview",
  get = function()
    if not loaded then
      return false
    end

    return require("diffview.lib").get_current_view() ~= nil
  end,
  set = function(state)
    if state then
      setup_diffview()
      vim.cmd("DiffviewOpen")
    elseif loaded then
      vim.cmd("DiffviewClose")
    end
  end,
}):map("<leader>gdd")
