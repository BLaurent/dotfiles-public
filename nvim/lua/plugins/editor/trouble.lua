local loaded = false

local function setup_trouble()
  if loaded then
    return
  end
  loaded = true

  pcall(vim.api.nvim_del_user_command, "Trouble")

  vim.pack.add({
    "https://github.com/folke/trouble.nvim",
  }, { confirm = false, load = true })

  require("trouble").setup({
    modes = {
      lsp = {
        win = {
          position = "right",
          size = 0.2,
        },
      },
    },
  })
end

local function trouble_is_open()
  return loaded and require("trouble").is_open()
end

local function trouble_command(args)
  setup_trouble()
  vim.cmd("Trouble " .. args)
end

vim.api.nvim_create_user_command("Trouble", function(opts)
  setup_trouble()
  vim.api.nvim_cmd({
    cmd = "Trouble",
    args = vim.split(opts.args, " ", { trimempty = true }),
    bang = opts.bang,
  }, {})
end, { nargs = "*", bang = true })

vim.keymap.set("n", "<leader>xx", function()
  trouble_command("diagnostics toggle")
end, { desc = "Diagnostics (Trouble)" })

vim.keymap.set("n", "<leader>xX", function()
  trouble_command("diagnostics toggle filter.buf=0")
end, { desc = "Buffer Diagnostics (Trouble)" })

vim.keymap.set("n", "<leader>cs", function()
  trouble_command("symbols toggle")
end, { desc = "Symbols (Trouble)" })

vim.keymap.set("n", "<leader>cS", function()
  trouble_command("lsp toggle")
end, { desc = "LSP references/definitions/... (Trouble)" })

vim.keymap.set("n", "<leader>xL", function()
  trouble_command("loclist toggle")
end, { desc = "Location List (Trouble)" })

vim.keymap.set("n", "<leader>xQ", function()
  trouble_command("qflist toggle")
end, { desc = "Quickfix List (Trouble)" })

vim.keymap.set("n", "[q", function()
  if trouble_is_open() then
    require("trouble").prev({ skip_groups = true, jump = true })
  else
    local ok, err = pcall(vim.cmd.cprev)
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end, { desc = "Previous Trouble/Quickfix Item" })

vim.keymap.set("n", "]q", function()
  if trouble_is_open() then
    require("trouble").next({ skip_groups = true, jump = true })
  else
    local ok, err = pcall(vim.cmd.cnext)
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
    end
  end
end, { desc = "Next Trouble/Quickfix Item" })

vim.keymap.set("n", "<leader>ic", function()
  trouble_command("lsp_incoming_calls toggle")
end, { desc = "[I]ncoming [C]alls" })

vim.keymap.set("n", "<leader>oc", function()
  trouble_command("lsp_outgoing_calls toggle")
end, { desc = "[O]utgoing [C]alls" })
