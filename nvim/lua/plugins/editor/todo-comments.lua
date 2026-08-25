local idle = require("config.idle")
local todo_comments

local function setup_todo_comments()
  if todo_comments then
    return todo_comments
  end

  vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/folke/todo-comments.nvim",
  }, { confirm = false, load = true })

  todo_comments = require("todo-comments")
  todo_comments.setup()
  pcall(vim.api.nvim_del_user_command, "TodoFzfLua")
  pcall(vim.api.nvim_del_user_command, "TodoTelescope")
  return todo_comments
end

local function load_todo_comments()
  idle.run_now("todo-comments", setup_todo_comments)
  return setup_todo_comments()
end

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  once = true,
  callback = function()
    idle.enqueue("todo-comments", setup_todo_comments, 30)
  end,
  desc = "Load Todo Comments while idle",
})

vim.keymap.set("n", "]t", function()
  load_todo_comments().jump_next()
end, { desc = "Next Todo Comment" })

vim.keymap.set("n", "[t", function()
  load_todo_comments().jump_prev()
end, { desc = "Previous Todo Comment" })

vim.keymap.set("n", "<leader>xt", function()
  load_todo_comments()
  vim.cmd("Trouble todo toggle")
end, { desc = "Todo (Trouble)" })

vim.keymap.set("n", "<leader>xT", function()
  load_todo_comments()
  vim.cmd("Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}")
end, { desc = "Todo/Fix/Fixme (Trouble)" })

vim.keymap.set("n", "<leader>st", function()
  load_todo_comments()
  Snacks.picker.todo_comments()
end, { desc = "Todo" })

vim.keymap.set("n", "<leader>sT", function()
  load_todo_comments()
  Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } })
end, { desc = "Todo/Fix/Fixme" })
