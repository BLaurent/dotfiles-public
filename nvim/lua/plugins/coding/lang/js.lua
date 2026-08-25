local idle = require("config.idle")

local filetypes = { "javascript", "javascriptreact", "javascript.jsx" }

local M = {}

local vscode_js_loaded = false

--- Register the vscode-js-debug adapters once and DAP configurations for the given filetypes.
---
---@param target_filetypes string[]
function M.setup_dap(target_filetypes)
  local dap = require("plugins.coding.dap").ensure()

  if not vscode_js_loaded then
    vscode_js_loaded = true

    vim.pack.add({
      "https://github.com/mxsdev/nvim-dap-vscode-js",
    }, { confirm = false, load = true })

    require("dap-vscode-js").setup({
      debugger_path = vim.env.HOME .. "/git/vscode-js-debug",
    })

    -- launch.json files may use the legacy "node" adapter type
    dap.adapters["node"] = dap.adapters["pwa-node"]

    local vscode = require("dap.ext.vscode")
    local all_js_filetypes = {
      "javascript",
      "javascriptreact",
      "javascript.jsx",
      "typescript",
      "typescriptreact",
      "typescript.tsx",
    }
    vscode.type_to_filetypes["node"] = all_js_filetypes
    vscode.type_to_filetypes["pwa-node"] = all_js_filetypes
  end

  for _, ft in ipairs(target_filetypes) do
    dap.configurations[ft] = M.configs()
  end
end

--- Shared launch configurations for JavaScript/TypeScript.
---
---@return table[]
function M.configs()
  return {
    -- Debug a single nodejs file
    {
      type = "pwa-node",
      request = "launch",
      name = "Launch file",
      program = "${file}",
      cwd = "${workspaceFolder}",
      sourceMaps = true,
    },
    -- Debug a nodejs process (run it with --inspect)
    {
      type = "pwa-node",
      request = "attach",
      name = "Attach",
      processId = require("dap.utils").pick_process,
      cwd = "${workspaceFolder}",
      sourceMaps = true,
    },
    -- Debug a web application (client side)
    {
      type = "pwa-chrome",
      request = "launch",
      name = "Launch & Debug Chrome",
      url = function()
        return coroutine.create(function(eval_co)
          vim.ui.input({
            prompt = "Enter URL: ",
            default = "http://localhost:3000",
          }, function(url)
            if url == nil or url == "" then
              vim.notify("DAP: pwa-chrome launch cancelled", vim.log.levels.WARN)
              url = ""
            end
            coroutine.resume(eval_co, url)
          end)
        end)
      end,
      webRoot = "${workspaceFolder}",
      protocol = "inspector",
      sourceMaps = true,
      userDataDir = false,
    },
    -- Divider for the launch.json derived configs
    {
      name = "----- ↓ launch.json configs ↓ -----",
      type = "",
      request = "launch",
    },
  }
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = filetypes,
  once = true,
  callback = function()
    idle.enqueue("js-dap", function()
      M.setup_dap(filetypes)
    end, 20)
  end,
  desc = "Configure JS DAP while idle",
})

return M
