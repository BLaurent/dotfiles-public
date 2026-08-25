local loaded = false

local function setup_sort_keys()
  if loaded then
    return
  end
  loaded = true

  pcall(vim.api.nvim_del_user_command, "SortKeys")
  pcall(vim.api.nvim_del_user_command, "DeepSortKeys")

  vim.pack.add(
    { "https://github.com/airRnot1106/sort-keys.nvim" },
    { confirm = false, load = true }
  )
  require("sort-keys").setup()
end

vim.api.nvim_create_user_command("SortKeys", function(opts)
  setup_sort_keys()
  require("sort-keys.command").run(opts, false)
end, { range = true, bang = true, nargs = "?" })

vim.api.nvim_create_user_command("DeepSortKeys", function(opts)
  setup_sort_keys()
  require("sort-keys.command").run(opts, true)
end, { range = true, bang = true, nargs = "?" })
