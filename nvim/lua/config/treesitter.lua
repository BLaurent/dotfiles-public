vim.pack.add({
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
}, { confirm = false })

local idle = require("config.idle")
local heavy_parsers = {
  bash = true,
  cpp = true,
  rust = true,
  typescript = true,
}

vim.treesitter.language.register("yaml", "yaml.helm-values")

require("nvim-treesitter-textobjects").setup({
  move = {
    set_jumps = true,
  },
})

local move = require("nvim-treesitter-textobjects.move")
local movement_mappings = {
  goto_next_start = {
    ["]f"] = "@function.outer",
    ["]c"] = "@class.outer",
    ["]a"] = "@parameter.inner",
  },
  goto_next_end = {
    ["]F"] = "@function.outer",
    ["]C"] = "@class.outer",
    ["]A"] = "@parameter.inner",
  },
  goto_previous_start = {
    ["[f"] = "@function.outer",
    ["[c"] = "@class.outer",
    ["[a"] = "@parameter.inner",
  },
  goto_previous_end = {
    ["[F"] = "@function.outer",
    ["[C"] = "@class.outer",
    ["[A"] = "@parameter.inner",
  },
}

for method, mappings in pairs(movement_mappings) do
  for lhs, query in pairs(mappings) do
    vim.keymap.set({ "n", "x", "o" }, lhs, function()
      move[method](query, "textobjects")
    end, { desc = "Move to Treesitter textobject" })
  end
end
local treesitter = require("nvim-treesitter")

local installed_parsers

local function add_unique(list, value)
  if value ~= "*" and value ~= "text" and not vim.tbl_contains(list, value) then
    table.insert(list, value)
  end
end

local function get_installed(refresh)
  if installed_parsers and not refresh then
    return installed_parsers
  end

  installed_parsers = {}
  for _, parser in ipairs(treesitter.get_installed("parsers")) do
    installed_parsers[parser] = true
  end

  return installed_parsers
end

local function have_parser(filetype, query)
  local lang = vim.treesitter.language.get_lang(filetype)
  if not lang or not get_installed()[lang] then
    return false
  end

  if query then
    local ok, parsed_query = pcall(vim.treesitter.query.get, lang, query)
    return ok and parsed_query ~= nil
  end

  return true
end

local function start_treesitter(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
    return
  end

  local filetype = vim.bo[bufnr].filetype

  if not have_parser(filetype) then
    return
  end

  local ok = pcall(vim.treesitter.start, bufnr)
  if not ok then
    return
  end

  if have_parser(filetype, "folds") then
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end

  if
    have_parser(filetype, "indents")
    and not vim.tbl_contains({ "yaml", "bash", "python" }, filetype)
  then
    vim.bo[bufnr].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local function queue_treesitter(bufnr, parser_name)
  local name = ("treesitter:%d:%s"):format(bufnr, parser_name)
  idle.enqueue(name, function()
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end

    if get_installed()[parser_name] then
      start_treesitter(bufnr)
      return
    end

    treesitter.install({ parser_name }):await(function()
      get_installed(true)
      vim.schedule(function()
        start_treesitter(bufnr)
      end)
    end)
  end, 10)
end

local function start_treesitter_after_startup(bufnr, parser_name)
  if not get_installed()[parser_name] or heavy_parsers[parser_name] then
    queue_treesitter(bufnr, parser_name)
  elseif vim.v.vim_did_enter == 1 then
    start_treesitter(bufnr)
  else
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.schedule(function()
          start_treesitter(bufnr)
        end)
      end,
      desc = "Start lightweight Treesitter highlighting after startup",
    })
  end
end

local function setup_treesitter_autocmd()
  local filetypes = {}

  for _, parser in ipairs(treesitter.get_available()) do
    for _, filetype in ipairs(vim.treesitter.language.get_filetypes(parser)) do
      add_unique(filetypes, filetype)
    end
  end

  -- Some Neovim filetypes do not share the parser name (for example, sh -> bash).
  for _, language in ipairs(require("config.languages")) do
    local parsers = language.treesitter
    if parsers == nil then
      parsers = language.filetypes or {}
    end
    if #parsers > 0 then
      for _, filetype in ipairs(language.filetypes or {}) do
        add_unique(filetypes, filetype)
      end
    end
  end

  vim.api.nvim_create_autocmd("FileType", {
    pattern = filetypes,
    callback = function(event)
      local filetype = vim.bo[event.buf].filetype
      local parser_name = vim.treesitter.language.get_lang(filetype)

      if not parser_name then
        return
      end

      start_treesitter_after_startup(event.buf, parser_name)
    end,
  })
end

setup_treesitter_autocmd()
