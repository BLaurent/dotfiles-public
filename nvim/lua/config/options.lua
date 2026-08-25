-- Highlight the current CSV column in csv.vim.
vim.g.csv_highlight_column = "y"
-- Preserve indentation from the current line when starting a new line.
vim.o.autoindent = true
-- Reload files automatically when they change outside Neovim.
vim.o.autoread = true
-- Allow backspace over indentation, line breaks, and insert-start text.
vim.o.backspace = "indent,eol,start"
-- Avoid creating persistent backup files.
vim.o.backup = false
-- Keep wrapped lines visually aligned with their original indentation.
vim.o.breakindent = true
-- Use the system clipboard for yank, delete, change, and put operations.
vim.o.clipboard = "unnamedplus"
-- Keep one command-line row visible.
vim.o.cmdheight = 1
-- Show a guide at the preferred maximum line length.
vim.o.colorcolumn = "100"
-- Configure completion menu behavior without inserting a choice automatically.
vim.o.completeopt = "menu,menuone,noinsert"
-- Highlight the screen line containing the cursor.
vim.o.cursorline = true
-- Use Neovim's diff engine with better moved-line and histogram matching.
vim.o.diffopt = "internal,filler,closeoff,indent-heuristic,linematch:60,algorithm:histogram"
-- Use UTF-8 internally for buffers, registers, and messages.
vim.o.encoding = "utf-8"
-- Insert spaces instead of tab characters.
vim.o.expandtab = true
-- Keep most folds open by default.
vim.o.foldlevel = 99
-- Open files with only deeply nested folds closed.
vim.o.foldlevelstart = 4
-- Avoid synchronous syntax-fold computation; Treesitter enables expression folds on demand.
vim.o.foldmethod = "manual"
-- Limit fold nesting to keep folding predictable.
vim.o.foldnestmax = 4
-- Use Neovim's default fold text rendering.
vim.o.foldtext = ""
-- Parse grep output as file, line, column, and message.
vim.o.grepformat = "%f:%l:%c:%m"
-- Use ripgrep for :grep with smart-case matching.
vim.o.grepprg = "rg --vimgrep --no-heading --smart-case"
-- Use the terminal's default cursor shape in all modes.
vim.o.guicursor = ""
-- Highlight all matches after a search.
vim.o.hlsearch = true
-- Make searches case-insensitive unless smartcase overrides it.
vim.o.ignorecase = true
-- Preview substitution results in a split while typing.
vim.o.inccommand = "split"
-- Show search matches incrementally while typing.
vim.o.incsearch = true
-- Treat @-separated names as filename characters.
vim.o.isfname = vim.o.isfname .. ",@-@"
-- Use one global statusline for the whole UI.
vim.o.laststatus = 3
-- Keep buffers modifiable by default.
vim.o.modifiable = true
-- Enable mouse support in all modes.
vim.o.mouse = "a"
-- Show absolute line numbers.
vim.o.number = true
-- Make popup menus slightly transparent.
vim.o.pumblend = 5
-- Show relative line numbers for motion counts.
vim.o.relativenumber = true
-- Keep context lines above and below the cursor.
vim.o.scrolloff = 8
-- Use zsh for shell commands.
vim.o.shell = "zsh"
-- Indent by two spaces when shifting lines.
vim.o.shiftwidth = 2
-- Show partial commands while they are being typed.
vim.o.showcmd = true
-- Hide the mode message because the statusline shows mode.
vim.o.showmode = false
-- Always reserve space for signs to avoid text shifting.
vim.o.signcolumn = "yes"
-- Make searches case-sensitive when the pattern contains uppercase letters.
vim.o.smartcase = true
-- Add C-like indentation automatically when appropriate.
vim.o.smartindent = true
-- Insert shiftwidth-sized indentation when pressing Tab at line start.
vim.o.smarttab = true
-- Make Tab and Backspace in insert mode use two-space tab stops.
vim.o.softtabstop = 2
-- Check spelling with English and French dictionaries.
vim.o.spelllang = "en_us,fr"
-- Open horizontal splits above the current window.
vim.o.splitbelow = false
-- Keep the cursor position stable when opening or closing splits.
vim.o.splitkeep = "cursor"
-- Open vertical splits to the right of the current window.
vim.o.splitright = true
-- Avoid creating swap files.
vim.o.swapfile = false
-- Display tab characters as two columns.
vim.o.tabstop = 2
-- Enable full RGB color support.
vim.o.termguicolors = true
-- Wait 800 ms for mapped key sequences to complete.
vim.o.timeoutlen = 800
-- Set the terminal window title from the current buffer.
vim.o.title = true
-- Store persistent undo history under Neovim's state directory.
vim.o.undodir = os.getenv("HOME") .. "/.local/state/nvim/undodir"
-- Persist undo history across sessions.
vim.o.undofile = true
-- Reduce idle time before CursorHold events and swap writes.
vim.o.updatetime = 500
-- Hide temporary, compiled, VCS, and macOS metadata files from wildcard expansion.
vim.o.wildignore = vim.o.wildignore .. "*swp,*.class,*.pyc,.git,.DS_Store"
-- Use the popup menu for command-line completion.
vim.o.wildoptions = "pum"
-- Keep floating windows opaque.
vim.o.winblend = 0
-- Wrap long lines at the window edge.
vim.o.wrap = true
-- Avoid creating backup files before overwriting files.
vim.o.writebackup = false

local function helm_chart_filetype(path)
  local chart_file = vim.fs.find("Chart.yaml", {
    path = vim.fs.dirname(path),
    upward = true,
    type = "file",
  })[1]
  if chart_file == nil then
    return nil
  end

  local relative = vim.fs.relpath(vim.fs.dirname(chart_file), path)
  if relative == nil then
    return nil
  end

  relative = relative:gsub("\\", "/")
  if relative:match("^templates/") then
    return "helm"
  end
  if relative:match("^values[^/]*%.ya?ml$") then
    return "yaml.helm-values"
  end
  if relative == "Chart.lock" then
    return "yaml"
  end
end

vim.filetype.add({
  extension = {
    env = "dotenv",
    tofu = "terraform",
  },
  filename = {
    [".env"] = "dotenv",
    env = "dotenv",
    ["tsconfig.json"] = "jsonc",
  },
  pattern = {
    [".*/templates/.*"] = { helm_chart_filetype, { priority = 10 } },
    -- Avoid "/" in this key: filetype.add treats it as a full-path pattern.
    ["values.*%.ya?ml"] = { helm_chart_filetype, { priority = 10 } },
    ["Chart%.lock"] = { helm_chart_filetype, { priority = 10 } },
    ["%.env%.[%w_.-]+"] = "dotenv",
    Brewfile = "ruby",
    ["%.mdx"] = "markdown",
    ["%.tofu"] = "terraform",
  },
})

local default_plugins = {
  "gzip",
  "tar",
  "tarPlugin",
  "zip",
  "zipPlugin",
  "netrw",
  "netrwPlugin",
  "netrwSettings",
  "netrwFileHandlers",
  "tutor",
  "rplugin",
  "2html_plugin",
}

for _, plugin in ipairs(default_plugins) do
  vim.g["loaded_" .. plugin] = 1
end

local default_providers = {
  "composer",
  "julia",
  "node",
  "perl",
  "php",
  "python3",
  "ruby",
}

for _, provider in ipairs(default_providers) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end

-- We need to add this to allow mmdc to render mermaid graph
vim.env.PUPPETEER_EXECUTABLE_PATH = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
