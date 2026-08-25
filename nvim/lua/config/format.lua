vim.pack.add({
  "https://github.com/stevearc/conform.nvim",
}, { confirm = false })

local languages = require("config.languages")

local formatters_by_ft = {}

for _, config in ipairs(languages) do
  if config.formatter then
    for _, filetype in ipairs(config.filetypes) do
      formatters_by_ft[filetype] = config.formatter
    end
  end
end

formatters_by_ft["*"] = { "trim_whitespace" }

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

local function smallest_enclosing_object(bufnr)
  if bufnr ~= vim.api.nvim_get_current_buf() then
    return
  end
  local mini_ai = require("mini.ai")
  local objects = {}
  local silent = mini_ai.config.silent
  mini_ai.config.silent = true
  for _, id in ipairs({ "f", "c", "o" }) do
    local ok, region = pcall(mini_ai.find_textobject, "a", id, { search_method = "cover" })
    if ok and region and region.to then
      table.insert(objects, region)
    end
  end
  mini_ai.config.silent = silent

  table.sort(objects, function(a, b)
    local a_lines = a.to.line - a.from.line
    local b_lines = b.to.line - b.from.line
    if a_lines ~= b_lines then
      return a_lines < b_lines
    end
    return a.to.col - a.from.col < b.to.col - b.from.col
  end)

  return objects[1]
end

local function native_range_formatters(bufnr)
  local conform = require("conform")
  local formatters = vim
    .iter(conform.list_formatters(bufnr))
    :filter(function(formatter)
      return formatter.name ~= "trim_whitespace"
    end)
    :totable()

  if #formatters > 0 then
    if
      not vim.iter(formatters):all(function(formatter)
        local config = conform.get_formatter_config(formatter.name, bufnr)
        return config and config.range_args
      end)
    then
      return
    end

    return vim.tbl_map(function(formatter)
      return formatter.name
    end, formatters),
      true,
      false
  end

  local clients = vim.lsp.get_clients({ bufnr = bufnr })
  if
    vim.iter(clients):any(function(client)
      return client.server_capabilities.documentRangeFormattingProvider
    end)
  then
    return {}, true, true
  end

  if
    vim.iter(clients):any(function(client)
      return client.server_capabilities.documentFormattingProvider
    end)
  then
    return {}, false, true
  end
end

local function whole_buffer_options(bufnr)
  return {
    bufnr = bufnr,
    lsp_format = vim.bo[bufnr].filetype == "zsh" and "never" or "fallback",
  }
end

local function format_options(bufnr)
  local opts = whole_buffer_options(bufnr)
  local region = smallest_enclosing_object(bufnr)
  local formatters, native_range, lsp_only = native_range_formatters(bufnr)

  if region and native_range then
    opts.formatters = formatters
    opts.range = {
      start = { region.from.line, region.from.col - 1 },
      ["end"] = { region.to.line, region.to.col },
    }
  elseif lsp_only then
    opts.formatters = formatters
  end

  return opts
end

require("conform").setup({
  formatters = {
    injected = { options = { ignore_errors = true } },
  },
  formatters_by_ft = formatters_by_ft,
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end

    local opts = format_options(bufnr)
    opts.timeout_ms = 500
    return opts
  end,
})

vim.keymap.set("n", "<leader>cf", function()
  require("conform").format(whole_buffer_options(vim.api.nvim_get_current_buf()))
end, { desc = "Format Buffer" })

vim.keymap.set("n", "<leader>CF", function()
  local conform = require("conform")
  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if
      vim.bo[bufnr].buflisted
      and vim.api.nvim_buf_is_loaded(bufnr)
      and vim.bo[bufnr].buftype == ""
      and vim.bo[bufnr].modifiable
    then
      conform.format(whole_buffer_options(bufnr))
    end
  end
end, { desc = "Format All Open Buffers" })

vim.keymap.set({ "n", "x" }, "<leader>cF", function()
  require("conform").format({ formatters = { "injected" }, timeout_ms = 3000 })
end, { desc = "Format Injected Langs" })
