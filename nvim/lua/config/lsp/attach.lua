local M = {}

local progress = vim.defaulttable()
vim.api.nvim_create_autocmd("LspProgress", {
  ---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local value = ev.data.params.value --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
    if not client or type(value) ~= "table" then
      return
    end
    local p = progress[client.id]

    for i = 1, #p + 1 do
      if i == #p + 1 or p[i].token == ev.data.params.token then
        p[i] = {
          token = ev.data.params.token,
          msg = ("[%3d%%] %s%s"):format(
            value.kind == "end" and 100 or value.percentage or 100,
            value.title or "",
            value.message and (" **%s**"):format(value.message) or ""
          ),
          done = value.kind == "end",
        }
        break
      end
    end

    local msg = {} ---@type string[]
    progress[client.id] = vim.tbl_filter(function(v)
      return table.insert(msg, v.msg) or not v.done
    end, p)

    local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
    vim.notify(table.concat(msg, "\n"), "info", {
      id = "lsp_progress",
      title = client.name,
      opts = function(notif)
        notif.icon = #progress[client.id] == 0 and " "
          or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
      end,
    })
  end,
})

local methods = vim.lsp.protocol.Methods

local signature_help = vim.lsp.buf.signature_help
---@diagnostic disable-next-line: duplicate-set-field
vim.lsp.buf.signature_help = function()
  return signature_help({
    max_height = math.floor(vim.o.lines * vim.g.float_height),
    max_width = math.floor(vim.o.columns * vim.g.float_width),
  })
end

M.lsp_rename = function()
  local curr_name = vim.fn.expand("<cword>")
  local value = vim.fn.input("LSP Rename: ", curr_name)
  local win = vim.api.nvim_get_current_win()
  local lsp_params = vim.lsp.util.make_position_params(win, vim.lsp.util.offset_encoding)

  if not value or #value == 0 or curr_name == value then
    return
  end

  lsp_params.newName = value
  vim.lsp.buf_request(0, "textDocument/rename", lsp_params, function(_, res, ctx, _)
    if not res then
      return
    end

    local client = vim.lsp.get_client_by_id(ctx.client_id)
    vim.lsp.util.apply_workspace_edit(res, client.offset_encoding)

    local changed_files_count = 0
    local changed_instances_count = 0

    if res.documentChanges then
      for _, changed_file in pairs(res.documentChanges) do
        changed_instances_count = changed_instances_count + #changed_file.edits
        changed_files_count = changed_files_count + 1
      end
    elseif res.changes then
      for _, changed_file in pairs(res.changes) do
        changed_instances_count = changed_instances_count + #changed_file
        changed_files_count = changed_files_count + 1
      end
    end

    vim.notify(
      string.format(
        "Renamed %s instance%s in %s file%s.",
        changed_instances_count,
        changed_instances_count == 1 and "" or "s",
        changed_files_count,
        changed_files_count == 1 and "" or "s"
      )
    )

    vim.cmd("silent! wa")
  end)
end

function M.on_attach(client, bufnr)
  vim.lsp.document_color.enable(true, { bufnr = bufnr }, {
    style = "virtual",
  })

  if client:supports_method(methods.textDocument_codeLens, bufnr) then
    vim.lsp.codelens.enable(true, { bufnr = bufnr, client_id = client.id })
  end

  vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover({ border = "rounded" })
  end, { buffer = bufnr, desc = "hover documentation" })

  if client:supports_method(methods.textDocument_codeAction) then
    vim.keymap.set({ "n" }, "<leader>ca", function()
      require("plugins.coding.tiny-code-action").code_action({})
    end, { noremap = true, silent = true, desc = "code action" })
  end

  local picker = require("snacks").picker
  vim.keymap.set("n", "gd", picker.lsp_definitions, { buffer = bufnr, desc = "Goto Definition" })
  vim.keymap.set("n", "gD", picker.lsp_declarations, { buffer = bufnr, desc = "Goto Declaration" })
  vim.keymap.set(
    "n",
    "gi",
    picker.lsp_implementations,
    { buffer = bufnr, desc = "Goto Implementation" }
  )
  vim.keymap.set(
    "n",
    "gy",
    picker.lsp_type_definitions,
    { buffer = bufnr, desc = "Goto Type Definition" }
  )
  vim.keymap.set(
    "n",
    "gr",
    picker.lsp_references,
    { buffer = bufnr, nowait = true, desc = "Goto References" }
  )
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = bufnr })

  if client:supports_method("callHierarchy/incomingCalls", bufnr) then
    vim.keymap.set(
      "n",
      "gai",
      picker.lsp_incoming_calls,
      { buffer = bufnr, desc = "Incoming Calls" }
    )
  end
  if client:supports_method("callHierarchy/outgoingCalls", bufnr) then
    vim.keymap.set(
      "n",
      "gao",
      picker.lsp_outgoing_calls,
      { buffer = bufnr, desc = "Outgoing Calls" }
    )
  end

  if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlineCompletion, bufnr) then
    vim.lsp.inline_completion.enable(true, { bufnr = bufnr })
    vim.keymap.set("i", "<C-y>", vim.lsp.inline_completion.get, {
      buffer = bufnr,
      desc = "Accept inline completion",
    })
  end
end

return M
