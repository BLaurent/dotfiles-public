local idle = require("config.idle")
local on_attach = require("config.lsp.attach").on_attach

vim.lsp.log.set_level("ERROR")

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local bufnr = args.buf

    if client and (client.name == "GitHub Copilot" or client.name == "copilot") then
      vim.lsp.inline_completion.enable()
    end

    on_attach(client, bufnr)
  end,
  desc = "Configure mappings and features for attached language servers",
})

local capabilities = vim.lsp.protocol.make_client_capabilities()
local servers_by_filetype = {}

local function add_server(filetype, server_name)
  servers_by_filetype[filetype] = servers_by_filetype[filetype] or {}
  if not vim.tbl_contains(servers_by_filetype[filetype], server_name) then
    servers_by_filetype[filetype][#servers_by_filetype[filetype] + 1] = server_name
  end
end

for _, config in ipairs(require("config.languages")) do
  for _, server_name in ipairs(config.mason or {}) do
    local ignored
    if type(config.lsp_ignore) == "table" then
      ignored = vim.tbl_contains(config.lsp_ignore, server_name)
    else
      ignored = config.lsp_ignore or false
    end

    -- copilot.lua owns the Copilot language server lifecycle.
    if not ignored and server_name ~= "copilot" then
      for _, filetype in ipairs(config.filetypes or {}) do
        if filetype ~= "*" then
          add_server(filetype, server_name)
        end
      end
    end
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = vim.tbl_keys(servers_by_filetype),
  callback = function(event)
    for _, server_name in ipairs(servers_by_filetype[vim.bo[event.buf].filetype] or {}) do
      idle.enqueue("lsp:" .. server_name, function()
        vim.lsp.config(server_name, { capabilities = capabilities })
        vim.lsp.enable(server_name)
      end, 20)
    end
  end,
  desc = "Enable language servers relevant to the current filetype while idle",
})

require("plugins.lsp.blink-cmp")
require("plugins.lsp.outline")
