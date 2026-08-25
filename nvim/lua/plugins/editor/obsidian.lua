local loaded = false

local function setup_obsidian()
  if loaded then
    return
  end

  loaded = true

  vim.pack.add({
    "https://github.com/obsidian-nvim/obsidian.nvim",
  }, { confirm = false, load = true })

  require("obsidian").setup({
    ui = {
      enable = false,
    },
    picker = {
      name = "snacks.picker",
    },
    workspaces = {
      {
        name = "notes",
        path = "~/git/100026625/notes",
      },
      {
        name = "personal",
        path = "~/Documents/Private/Perso",
      },
      {
        name = "no-vault",
        path = function()
          return assert(vim.fs.dirname(vim.api.nvim_buf_get_name(0)))
        end,
        overrides = {
          notes_subdir = vim.NIL,
          new_notes_location = "current_dir",
          templates = {
            folder = vim.NIL,
          },
          disable_frontmatter = true,
        },
      },
    },
    daily_notes = {
      folder = "dailies",
      alias_format = "%A %dth %B %Y",
      default_tags = { "type/daily-notes" },
      template = "daily.md",
      workdays_only = true,
    },
    templates = {
      folder = "obsidian-templates",
      date_format = "%A %dth %B %Y",
      time_format = "%H:%M",
      substitutions = {
        year = function()
          return os.date("%Y", os.time())
        end,
        month = function()
          return os.date("%B", os.time())
        end,
        author = function()
          return vim.trim(vim.fn.system("rg -N '(name = )(.*)' -or '$2' ~/.gitconfig | head -1"))
        end,
        fulldate = function()
          return os.date("%A %dth %B %Y", os.time())
        end,
        week = function()
          return os.date("W%V")
        end,
      },
    },
    ---@param id string
    ---@param dir obsidian.Path
    ---@return string
    note_id_func = function(id, dir)
      local daily_notes_dir = Obsidian.dir / Obsidian.opts.daily_notes.folder
      if daily_notes_dir == dir then
        return id
      end

      return require("obsidian.builtin").zettel_id()
    end,
  })
end

vim.api.nvim_create_autocmd("BufReadPre", {
  pattern = {
    vim.fn.expand("~") .. "/git/100026625/notes/**.md",
    vim.fn.expand("~") .. "/Documents/Private/Perso/**.md",
  },
  callback = setup_obsidian,
})

vim.keymap.set("n", "<leader>obc", function()
  setup_obsidian()
  vim.cmd("Obsidian check")
end, { desc = "Obsidian check" })

vim.keymap.set("n", "<leader>obs", function()
  setup_obsidian()
  vim.cmd("Obsidian search")
end, { desc = "Obsidian search" })

vim.keymap.set("n", "<leader>obt", function()
  setup_obsidian()
  vim.cmd("Obsidian today")
end, { desc = "Obsidian today" })

vim.keymap.set("n", "<leader>obd", function()
  setup_obsidian()
  vim.cmd("Obsidian dailies")
end, { desc = "Obsidian dailies" })
