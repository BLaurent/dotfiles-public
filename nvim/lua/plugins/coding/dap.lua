local M = {}

local core_loaded = false

local function toggle_watch(word)
  if word == nil or word == "" then
    return
  end

  local watches = require("dapui").elements.watches
  for i, watch in ipairs(watches.get()) do
    if watch.expression == word then
      watches.remove(i)
      return
    end
  end
  watches.add(word)
end

--- Load nvim-dap (via config.mason) and set up the shared DAP UI once.
---
---@return table dap
function M.ensure()
  local dap = require("config.mason").load_dap()

  if core_loaded then
    return dap
  end
  core_loaded = true

  dap.set_log_level("error")

  -- launch.json files may contain comments
  vim.pack.add({
    "https://github.com/nvim-lua/plenary.nvim",
  }, { confirm = false, load = true })

  local vscode = require("dap.ext.vscode")
  vscode.json_decode = function(str)
    return vim.json.decode(require("plenary.json").json_strip_comments(str))
  end

  if vim.g.dotfile_config_type ~= "minimal" then
    vim.pack.add({
      "https://github.com/nvim-neotest/nvim-nio",
      "https://github.com/rcarriga/nvim-dap-ui",
    }, { confirm = false, load = true })

    local dapui = require("dapui")
    dapui.setup({
      floating = { border = "rounded" },
      layouts = {
        {
          elements = {
            { id = "stacks", size = 0.30 },
            { id = "breakpoints", size = 0.20 },
            { id = "scopes", size = 0.50 },
          },
          position = "left",
          size = 40,
        },
      },
    })

    dap.listeners.after.event_initialized["dapui_config"] = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated["dapui_config"] = function()
      dapui.close()
    end
    dap.listeners.before.event_exited["dapui_config"] = function()
      dapui.close()
    end
  end

  return dap
end

vim.keymap.set("n", "<F5>", function()
  M.ensure().continue()
end, { desc = "DAP: Continue", noremap = true, silent = true })
vim.keymap.set("n", "<S-F5>", function()
  M.ensure().terminate()
end, { desc = "DAP: Terminate", noremap = true, silent = true })
vim.keymap.set("n", "<F6>", function()
  M.ensure().step_into()
end, { desc = "DAP: Step Into", noremap = true, silent = true })
vim.keymap.set("n", "<F7>", function()
  M.ensure().step_over()
end, { desc = "DAP: Step Over", noremap = true, silent = true })
vim.keymap.set("n", "<F8>", function()
  M.ensure().step_out()
end, { desc = "DAP: Step Out", noremap = true, silent = true })
vim.keymap.set("n", "<leader>db", function()
  M.ensure().toggle_breakpoint()
end, { desc = "DAP: Toggle Breakpoint", noremap = true, silent = true })
vim.keymap.set("n", "<leader>dc", function()
  M.ensure().set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "DAP: Breakpoint Condition", noremap = true, silent = true })
vim.keymap.set("n", "<leader>lp", function()
  M.ensure().set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, { desc = "DAP: Log Point", noremap = true, silent = true })
vim.keymap.set("n", "<leader>dr", function()
  M.ensure().repl_open()
end, { desc = "DAP: Open REPL", noremap = true, silent = true })

if vim.g.dotfile_config_type ~= "minimal" then
  vim.keymap.set({ "n", "v" }, "<leader>de", function()
    M.ensure()
    require("dapui").eval()
  end, { desc = "DAP: Evaluate Expression", noremap = true, silent = true })
  vim.keymap.set({ "n", "v" }, "<leader>dew", function()
    M.ensure()
    local word
    if vim.fn.mode() == "v" then
      word = require("dapui.util").get_current_expr()
    else
      word = vim.fn.expand("<cword>")
    end
    toggle_watch(word)
  end, { desc = "DAP: Toggle Word Watch", noremap = true, silent = true })
  vim.keymap.set({ "n", "v" }, "<leader>deW", function()
    M.ensure()
    local word
    if vim.fn.mode() == "v" then
      word = require("dapui.util").get_current_expr()
    else
      word = vim.fn.expand("<cWORD>")
    end
    toggle_watch(word)
  end, { desc = "DAP: Toggle WORD Watch", noremap = true, silent = true })
end

vim.api.nvim_create_autocmd("CmdUndefined", {
  pattern = "Dap*",
  callback = M.ensure,
  desc = "Set up DAP UI on first Dap command",
})

return M
