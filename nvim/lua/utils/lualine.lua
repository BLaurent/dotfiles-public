local M = {}

local function normalize(path)
  if not path or path == "" then
    return ""
  end

  return vim.fs.normalize(path)
end

local function cwd()
  return normalize(vim.uv.cwd() or vim.fn.getcwd())
end

local function root()
  local bufname = vim.api.nvim_buf_get_name(0)
  local start = bufname ~= "" and vim.fs.dirname(bufname) or cwd()

  local clients = vim.lsp.get_clients({ bufnr = 0 })
  for _, client in ipairs(clients) do
    if client.root_dir and bufname:find(normalize(client.root_dir), 1, true) == 1 then
      return normalize(client.root_dir)
    end
  end

  local marker = vim.fs.find({ ".git", "lua" }, { path = start, upward = true })[1]
  return normalize(marker and vim.fs.dirname(marker) or cwd())
end

local function relative_to(path, base)
  if path == base then
    return vim.fs.basename(path)
  end

  if path:find(base .. "/", 1, true) == 1 then
    return path:sub(#base + 2)
  end

  return nil
end

---@param component any
---@param text string
---@param hl_group? string
---@return string
function M.format(component, text, hl_group)
  text = text:gsub("%%", "%%%%")
  if not hl_group or hl_group == "" then
    return text
  end

  component.hl_cache = component.hl_cache or {}
  local lualine_hl_group = component.hl_cache[hl_group]
  if not lualine_hl_group then
    local utils = require("lualine.utils.utils")
    local gui = vim.tbl_filter(function(x)
      return x
    end, {
      utils.extract_highlight_colors(hl_group, "bold") and "bold",
      utils.extract_highlight_colors(hl_group, "italic") and "italic",
    })

    lualine_hl_group = component:create_hl({
      fg = utils.extract_highlight_colors(hl_group, "fg"),
      gui = #gui > 0 and table.concat(gui, ",") or nil,
    }, "Nvim3_" .. hl_group)
    component.hl_cache[hl_group] = lualine_hl_group
  end

  return component:format_hl(lualine_hl_group) .. text .. component:get_default_hl()
end

---@param opts? {relative: "cwd"|"root", modified_hl: string?, directory_hl: string?, filename_hl: string?, modified_sign: string?, readonly_icon: string?, length: number?}
function M.pretty_path(opts)
  opts = vim.tbl_extend("force", {
    relative = "cwd",
    modified_hl = "MatchParen",
    directory_hl = "",
    filename_hl = "Bold",
    modified_sign = "",
    readonly_icon = " 󰌾 ",
    length = 3,
  }, opts or {})

  return function(self)
    local path = normalize(vim.fn.expand("%:p"))
    if path == "" then
      return ""
    end

    local display_path
    if opts.relative == "cwd" then
      display_path = relative_to(path, cwd()) or relative_to(path, root()) or path
    else
      display_path = relative_to(path, root()) or relative_to(path, cwd()) or path
    end

    local sep = package.config:sub(1, 1)
    local parts = vim.split(display_path, "[\\/]")

    if opts.length ~= 0 and #parts > opts.length then
      parts = { parts[1], "…", unpack(parts, #parts - opts.length + 2, #parts) }
    end

    if opts.modified_hl and vim.bo.modified then
      parts[#parts] = M.format(self, parts[#parts] .. opts.modified_sign, opts.modified_hl)
    else
      parts[#parts] = M.format(self, parts[#parts], opts.filename_hl)
    end

    local dir = ""
    if #parts > 1 then
      dir = table.concat({ unpack(parts, 1, #parts - 1) }, sep)
      dir = M.format(self, dir .. sep, opts.directory_hl)
    end

    local readonly = ""
    if vim.bo.readonly then
      readonly = M.format(self, opts.readonly_icon, opts.modified_hl)
    end

    return dir .. parts[#parts] .. readonly
  end
end

---@param opts? {cwd: boolean?, subdirectory: boolean?, parent: boolean?, other: boolean?, icon: string?, color: function?, separator: table|string?, padding: table?}
function M.root_dir(opts)
  opts = vim.tbl_extend("force", {
    cwd = false,
    subdirectory = true,
    parent = true,
    other = true,
    icon = "󱉭 ",
    color = function()
      return { fg = require("snacks").util.color("Special") }
    end,
  }, opts or {})

  local function get()
    local current_cwd = cwd()
    local current_root = root()
    local name = vim.fs.basename(current_root)

    if current_root == current_cwd then
      return opts.cwd and name or nil
    elseif current_root:find(current_cwd .. "/", 1, true) == 1 then
      return opts.subdirectory and name or nil
    elseif current_cwd:find(current_root .. "/", 1, true) == 1 then
      return opts.parent and name or nil
    end

    return opts.other and name or nil
  end

  return {
    function()
      local name = get()
      return name and (opts.icon and opts.icon .. " " or "") .. name or ""
    end,
    cond = function()
      return type(get()) == "string"
    end,
    color = opts.color,
    separator = opts.separator,
    padding = opts.padding,
  }
end

---@param opts? {icon: string?, color: function?}
function M.cwd_dir(opts)
  opts = vim.tbl_extend("force", {
    icon = " ",
    color = function()
      return { fg = require("snacks").util.color("Special") }
    end,
  }, opts or {})

  return {
    function()
      local name = vim.fs.basename(cwd())
      return (opts.icon and opts.icon .. " " or "") .. name
    end,
    cond = function()
      return cwd() ~= ""
    end,
    color = opts.color,
  }
end
return M
