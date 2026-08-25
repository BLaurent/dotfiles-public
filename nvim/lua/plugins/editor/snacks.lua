vim.pack.add({
  "https://github.com/folke/snacks.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/rachartier/tiny-devicons-auto-colors.nvim",
}, { confirm = false })

require("nvim-web-devicons").setup({ color_icons = true })

require("tiny-devicons-auto-colors").setup({
  colors = require("catppuccin.palettes").get_palette("mocha"),
  cache = {
    enabled = true,
  },
})

local Snacks = require("snacks")

local function git_config_path(root)
  local dot_git = root .. "/.git"
  local stat = vim.uv.fs_stat(dot_git)

  if not stat then
    return nil
  end

  if stat.type == "directory" then
    return dot_git .. "/config"
  end

  local lines = vim.fn.readfile(dot_git, "", 1)
  local gitdir = lines[1] and lines[1]:match("^gitdir:%s*(.+)$")

  if not gitdir then
    return nil
  end

  if not vim.startswith(gitdir, "/") then
    gitdir = vim.fs.normalize(root .. "/" .. gitdir)
  end

  return gitdir .. "/config"
end

local function is_gitlab_repo()
  local root = Snacks.git.get_root()

  if not root then
    return false
  end

  local config_path = git_config_path(root)

  if not config_path or vim.fn.filereadable(config_path) == 0 then
    return false
  end

  for _, line in ipairs(vim.fn.readfile(config_path)) do
    local url = line:match("^%s*url%s*=%s*(.+)$")

    if url and url:find("gitlab", 1, true) then
      return true
    end
  end

  return false
end

Snacks.setup({
  animate = { enabled = false },
  bigfile = {
    enabled = true,
    size = 5 * 1024 * 1024,
    setup = function(ctx)
      vim.cmd("syntax clear")
      pcall(vim.treesitter.stop, ctx.buf)
      vim.wo[0].foldmethod = "manual"
      vim.wo[0].foldexpr = ""

      vim.schedule(function()
        pcall(vim.lsp.inlay_hint.enable, false, { bufnr = ctx.buf })
        if vim.lsp.document_color and vim.lsp.document_color.enable then
          pcall(vim.lsp.document_color.enable, false, { bufnr = ctx.buf })
        end
      end)

      pcall(vim.diagnostic.enable, false, { bufnr = ctx.buf })
      vim.b[ctx.buf].snacks_indent = false
    end,
  },
  dashboard = {
    preset = {
      header = [[
    ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
    ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
    ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
    ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
    ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
    ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
   ]],
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      {
        pane = 2,
        icon = " ",
        title = "Recent Files",
        section = "recent_files",
        indent = 2,
        padding = 1,
      },
      {
        pane = 2,
        icon = " ",
        title = "Projects",
        section = "projects",
        indent = 2,
        padding = 1,
      },
      {
        pane = 2,
        icon = " ",
        title = "Git Status",
        section = "terminal",
        enabled = require("snacks").git.get_root() ~= nil,
        cmd = "git status --short --branch --renames",
        height = 5,
        padding = 1,
        ttl = 5 * 60,
        indent = 3,
      },
      function()
        local in_gitlab = is_gitlab_repo()
        local cmds = {
          {
            title = "Open Issues",
            cmd = "glab issue list --assignee=@me -p 3",
            key = "i",
            action = function()
              vim.fn.jobstart("glab issue view --web", { detach = true })
            end,
            icon = " ",
            height = 7,
          },
          {
            icon = " ",
            title = "Open PRs",
            cmd = "glab mr list --author=@me -p 3",
            key = "P",
            action = function()
              vim.fn.jobstart("glab mr view --web", { detach = true })
            end,
            height = 7,
          },
        }
        return vim.tbl_map(function(cmd)
          return vim.tbl_extend("force", {
            pane = 2,
            section = "terminal",
            enabled = in_gitlab,
            padding = 1,
            ttl = 5 * 60,
            indent = 3,
          }, cmd)
        end, cmds)
      end,
    },
  },
  debug = { enabled = false },
  explorer = {
    hidden = true,
    ignored = true,
    supports_live = true,
    auto_close = true,
    diagnostics = true,
    diagnostics_open = false,
    focus = "list",
    follow_file = true,
    git_status = true,
    git_status_open = false,
    git_untracked = true,
    jump = { close = true },
    tree = true,
    watch = true,
    exclude = {
      ".yarn/cache/**",
      ".yarn/install/**",
      ".yarn/install*",
      ".yarn/releases/**",
      ".pnpm-store",
      ".venv",
      ".DS_Store",
      "**/.node-gyp/**",
      "**/claude/debug",
      "**/claude/file-history",
      "**/claude/plans",
      "**/claude/plugins",
      "**/claude/projects",
      "**/claude/session-env",
      "**/claude/shell-snapshots",
      "**/claude/statsig",
      "**/claude/telemetry",
      "**/claude/todos",
      "**/claude/history.jsonl",
      "**/claude/*cache*",
    },
  },
  gitbrowse = {
    enabled = true,
    url_patterns = {
      ["gitlab.apps.ge%-healthcare.net"] = {
        branch = "/-/tree/{branch}",
        file = "/-/blob/{branch}/{file}?ref_type=heads#L{line_start}-L{line_end}",
        commit = "/-/commit/{commit}",
      },
    },
  },
  gh = { enabled = false },
  image = {
    enabled = true,
    convert = {
      notify = true,
    },
  },
  indent = { enabled = false },
  input = { enabled = true },
  quickfile = {
    enabled = true,
    exclude = { "typescript", "rust", "cpp", "bash", "sh" },
  },
  layout = { enabled = false },
  notifier = {
    enabled = true,
    timeout = 3000,
  },
  picker = {
    enabled = true,
    previewers = {
      git = {
        native = true,
      },
    },
    sources = {
      help = {
        preview = function(ctx)
          Snacks.picker.preview.file(ctx)

          if not vim.api.nvim_buf_is_valid(ctx.buf) then
            return
          end

          vim.bo[ctx.buf].filetype = "help"

          local helpview = require("plugins.ui.helpview").setup()
          helpview.actions.attach(ctx.buf)
          helpview.render(ctx.buf)
        end,
      },
    },
  },
  scroll = { enabled = false },
  scope = { enabled = false },
  statuscolumn = { enabled = true },
  styles = {
    notification = {
      wo = { wrap = true },
    },
  },
  terminal = { enabled = true },
  words = { enabled = true },
  zen = {
    enabled = true,
    toggles = { dim = true },
    win = {
      backdrop = false,
      width = 0,
    },
  },
})

vim.ui.select = Snacks.picker.select
vim.ui.input = Snacks.input

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
      Snacks.toggle.diagnostics():map("<leader>ud")
      Snacks.toggle
        .option("conceallevel", {
          off = 0,
          on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2,
          name = "Conceal Level",
        })
        :map("<leader>uc")
      Snacks.toggle
        .option("showtabline", {
          off = 0,
          on = vim.o.showtabline > 0 and vim.o.showtabline or 2,
          name = "Tabline",
        })
        :map("<leader>uA")
      Snacks.toggle.treesitter():map("<leader>uT")
      Snacks.toggle
        .option("background", { off = "light", on = "dark", name = "Dark Background" })
        :map("<leader>ub")
      Snacks.toggle.dim():map("<leader>uD")
      Snacks.toggle.indent():map("<leader>ug")
      Snacks.toggle.profiler():map("<leader>dpp")
      Snacks.toggle.profiler_highlights():map("<leader>dph")
      Snacks.toggle.zoom():map("<leader>wm"):map("<leader>uZ")
      Snacks.toggle.zen():map("<leader>uz")
    end)
  end,
})

local function set_keymap(lhs, rhs, desc, mode, opts)
  opts = vim.tbl_extend("force", { desc = desc, noremap = true }, opts or {})
  vim.keymap.set(mode or "n", lhs, rhs, opts)
end

local function toggle_format(buf)
  return Snacks.toggle({
    name = "Auto Format (" .. (buf and "Buffer" or "Global") .. ")",
    get = function()
      if buf then
        return not vim.b.disable_autoformat
      end

      return not vim.g.disable_autoformat
    end,
    set = function(state)
      if buf then
        vim.b.disable_autoformat = not state
      else
        vim.g.disable_autoformat = not state
      end
    end,
  })
end

set_keymap("<leader>un", function()
  Snacks.notifier.hide()
end, "Dismiss All Notifications")
set_keymap("<leader>n", function()
  Snacks.notifier.show_history()
end, "Notification History")
set_keymap("<leader>N", function()
  Snacks.win({
    file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
    width = 0.6,
    height = 0.6,
    wo = {
      spell = false,
      wrap = false,
      signcolumn = "yes",
      statuscolumn = " ",
      conceallevel = 3,
    },
  })
end, "Neovim News")

set_keymap("<leader><space>", function()
  Snacks.picker.smart()
end, "Smart Find Files")
set_keymap("<leader>/", function()
  Snacks.picker.grep()
end, "Grep")
set_keymap("<leader>:", function()
  Snacks.picker.command_history()
end, "Command History")
set_keymap("<leader>e", function()
  Snacks.explorer()
end, "File Explorer")
set_keymap("<leader>,", function()
  Snacks.picker.buffers({
    win = {
      input = {
        keys = {
          ["dd"] = "bufdelete",
          ["<c-d>"] = { "bufdelete", mode = { "n", "i" } },
        },
      },
      list = { keys = { ["dd"] = "bufdelete" } },
    },
  })
end, "Buffers")

set_keymap("\\\\", function()
  Snacks.picker.buffers()
end, "search [B]uffer")
set_keymap("<leader>fb", function()
  Snacks.picker.buffers()
end, "Buffers")
set_keymap("<leader>fc", function()
  Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, "Find Config File")
set_keymap("<leader>ff", function()
  Snacks.picker.files()
end, "[f]ind [f]iles")
set_keymap("<leader>fg", function()
  Snacks.picker.git_files()
end, "Find Git Files")
set_keymap("<leader>fp", function()
  Snacks.picker.projects()
end, "Projects")
set_keymap("<leader>fr", function()
  Snacks.picker.recent()
end, "[f]ind [r]ecent")

set_keymap("<leader>gb", function()
  Snacks.picker.git_branches()
end, "Git Branches")
set_keymap("<leader>gl", function()
  Snacks.picker.git_log()
end, "Git Log")
set_keymap("<leader>gL", function()
  Snacks.picker.git_log_line()
end, "Git Log Line")
set_keymap("<leader>gs", function()
  Snacks.picker.git_status()
end, "[g]it [s]tatus")
set_keymap("<leader>gS", function()
  Snacks.picker.git_stash()
end, "Git Stash")
set_keymap("<leader>gp", function()
  Snacks.picker.git_diff()
end, "Git Diff Picker (Hunks)")
set_keymap("<leader>gP", function()
  Snacks.picker.git_diff({ base = "origin" })
end, "Git Diff Picker (origin)")
set_keymap("<leader>gf", function()
  Snacks.picker.git_log_file()
end, "Git Log File")
set_keymap("<leader>gB", function()
  Snacks.gitbrowse()
end, "Git Browse", { "n", "v" })
set_keymap("<leader>gg", function()
  Snacks.lazygit()
end, "Lazygit")

set_keymap(";r", function()
  Snacks.picker.grep()
end, "sea[r]ch (root dir)")
set_keymap(";rw", function()
  Snacks.picker.grep_word()
end, "sea[r]ch [w]ord under (root dir)", { "n", "x" })
set_keymap(";rW", function()
  Snacks.picker.grep({
    search = function()
      return vim.fn.expand("<cWORD>")
    end,
  })
end, "sea[r]ch [W]ORD under (root dir)")
set_keymap(";rg", function()
  Snacks.picker.registers()
end, "[Re]gisters")
set_keymap(";;", function()
  Snacks.picker.resume()
end, "resume")
set_keymap(";h", function()
  Snacks.picker.help()
end, "search [H]elp")
set_keymap(";k", function()
  Snacks.picker.keymaps()
end, "[K]eymaps")
set_keymap(";cd", function()
  Snacks.picker.zoxide()
end, "[C]hange [D]irectory")
set_keymap("z=", function()
  Snacks.picker.spelling()
end, "Spelling suggestions")

set_keymap("<leader>sb", function()
  Snacks.picker.lines()
end, "Buffer Lines")
set_keymap("<leader>sB", function()
  Snacks.picker.grep_buffers()
end, "Grep Open Buffers")
set_keymap("<leader>sg", function()
  Snacks.picker.grep()
end, "Grep")
set_keymap("<leader>sw", function()
  Snacks.picker.grep_word()
end, "Visual selection or word", { "n", "x" })
set_keymap('<leader>s"', function()
  Snacks.picker.registers()
end, "Registers")
set_keymap("<leader>s/", function()
  Snacks.picker.search_history()
end, "Search History")
set_keymap("<leader>sa", function()
  Snacks.picker.autocmds()
end, "Autocmds")
set_keymap("<leader>sc", function()
  Snacks.picker.command_history()
end, "Command History")
set_keymap("<leader>sC", function()
  Snacks.picker.commands()
end, "Commands")
set_keymap("<leader>sd", function()
  Snacks.picker.diagnostics()
end, "Workspace Diagnostics")
set_keymap("<leader>sD", function()
  Snacks.picker.diagnostics_buffer()
end, "Buffer Diagnostics")
set_keymap("<leader>sH", function()
  Snacks.picker.highlights()
end, "Highlights")
set_keymap("<leader>si", function()
  Snacks.picker.icons()
end, "Icons")
set_keymap("<leader>sj", function()
  Snacks.picker.jumps()
end, "Jumps")
set_keymap("<leader>sk", function()
  Snacks.picker.keymaps()
end, "Keymaps")
set_keymap("<leader>sl", function()
  Snacks.picker.loclist()
end, "Location List")
set_keymap("<leader>sm", function()
  Snacks.picker.marks()
end, "Marks")
set_keymap("<leader>sM", function()
  Snacks.picker.man()
end, "Man Pages")
set_keymap("<leader>sq", function()
  Snacks.picker.qflist()
end, "Quickfix List")
set_keymap("<leader>sR", function()
  Snacks.picker.resume()
end, "Resume")
set_keymap("<leader>su", function()
  Snacks.picker.undo()
end, "Undo History")
set_keymap("<leader>sp", function()
  Snacks.picker()
end, "[s]nacks [p]ickers")
set_keymap("<leader>sh", function()
  Snacks.picker.help()
end, "[s]earch [h]elp")

set_keymap(";dd", function()
  Snacks.picker.diagnostics()
end, "Workspace Diagnostics")
set_keymap(";dw", function()
  Snacks.picker.diagnostics_buffer()
end, "Buffer Diagnostics")

set_keymap("<leader>ss", function()
  Snacks.picker.lsp_symbols()
end, "LSP Symbols")
set_keymap("<leader>sS", function()
  Snacks.picker.lsp_workspace_symbols()
end, "LSP Workspace Symbols")

set_keymap("<leader>bd", function()
  Snacks.bufdelete()
end, "Delete buffer")
set_keymap("<leader>bo", function()
  Snacks.bufdelete.other()
end, "Delete other buffers")
set_keymap("<leader>fT", function()
  Snacks.terminal()
end, "Terminal (cwd)")
set_keymap("<leader>ft", function()
  Snacks.terminal(nil, { cwd = vim.fn.getcwd() })
end, "Terminal (Root Dir)")
set_keymap("<c-:>", function()
  Snacks.terminal(nil, { cwd = vim.fn.getcwd() })
end, "Terminal (Root Dir)")
set_keymap("<c-/>", function()
  Snacks.terminal()
end, "Toggle Terminal")
set_keymap("<c-_>", function()
  Snacks.terminal(nil, { cwd = vim.fn.getcwd() })
end, "which_key_ignore")
set_keymap("<leader>z", function()
  Snacks.zen()
end, "Toggle Zen Mode")
set_keymap("<leader>Z", function()
  Snacks.zen.zoom()
end, "Toggle Zoom")
set_keymap("<leader>.", function()
  Snacks.scratch()
end, "Toggle Scratch Buffer")
set_keymap("<leader>S", function()
  Snacks.scratch.select()
end, "Select Scratch Buffer")

toggle_format():map("<leader>uf")
toggle_format(true):map("<leader>uF")

set_keymap("<leader>cR", function()
  Snacks.rename.rename_file()
end, "Rename File")
set_keymap("]]", function()
  Snacks.words.jump(vim.v.count1)
end, "Next Reference", { "n", "t" })
set_keymap("[[", function()
  Snacks.words.jump(-vim.v.count1)
end, "Prev Reference", { "n", "t" })
