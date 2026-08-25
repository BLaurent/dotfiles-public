vim.g.tmux_navigator_no_mappings = 1

local M = {}
local loaded = false

local function setup_tmux_navigator()
  if loaded then
    return
  end
  loaded = true
  vim.pack.add({
    "https://github.com/christoomey/vim-tmux-navigator",
  }, { confirm = false, load = true })
end

function M.navigate(command)
  setup_tmux_navigator()
  vim.cmd(command)
end

local function map(lhs, command, desc)
  vim.keymap.set("n", lhs, function()
    setup_tmux_navigator()
    vim.cmd(command)
  end, { desc = desc, noremap = true, silent = true })

  local terminal_rhs = ("<C-w><cmd>lua require('plugins.ui.tmux-navigator').navigate('%s')<cr>"):format(
    command
  )
  vim.keymap.set("t", lhs, terminal_rhs, { desc = desc, noremap = true, silent = true })
end

map("<c-h>", "TmuxNavigateLeft", "Tmux navigate left")
map("<c-j>", "TmuxNavigateDown", "Tmux navigate down")
map("<c-k>", "TmuxNavigateUp", "Tmux navigate up")
map("<c-l>", "TmuxNavigateRight", "Tmux navigate right")
map("<c-\\>", "TmuxNavigatePrevious", "Tmux navigate previous")

return M
