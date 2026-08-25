vim.pack.add({
  "https://github.com/nvim-lualine/lualine.nvim",
}, { confirm = false })

vim.g.lualine_laststatus = vim.o.laststatus
if vim.fn.argc(-1) > 0 then
  vim.o.statusline = " "
else
  vim.o.laststatus = 0
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      local colors = require("catppuccin.palettes").get_palette("mocha")
      local signs = require("config.ui.signs")
      local lualine_utils = require("utils.lualine")
      local noncode_ft = {
        "text",
        "help",
        "gitcommit",
        "gitrebase",
        "svn",
        "diff",
        "markdown",
        "txt",
        "plaintext",
        "jsonc",
      }

      local function get_vlinecount_str()
        local raw_count = vim.fn.line(".") - vim.fn.line("v")
        raw_count = raw_count < 0 and raw_count - 1 or raw_count + 1
        return math.abs(raw_count)
      end

      local function get_scrollbar()
        local sbar_chars =
          { "▔", "🮂", "🬂", "🮃", "▀", "▄", "▃", "🬭", "▂", "▁" }
        local cur_line = vim.api.nvim_win_get_cursor(0)[1]
        local lines = vim.api.nvim_buf_line_count(0)
        local i = math.floor((cur_line - 1) / lines * #sbar_chars) + 1
        return string.rep(sbar_chars[i], 1)
      end

      local conditions = {
        buffer_not_empty = function()
          return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
        end,
        check_git_workspace = function()
          local filepath = vim.fn.expand("%:p:h")
          local gitdir = vim.fn.finddir(".git", filepath .. ";")
          return gitdir and #gitdir > 0 and #gitdir < #filepath
        end,
      }

      local is_inside_container = false
      vim.system(
        { "sh", "-c", "if [ -f /.dockerenv ] || [ -f /run/.containerenv ]; then printf 1; fi" },
        { text = true },
        function(result)
          if result.stdout == "1" then
            vim.schedule(function()
              is_inside_container = true
              pcall(require("lualine").refresh)
            end)
          end
        end
      )

      local sections = {
        lualine_a = {
          {
            "mode",
            fmt = function(str)
              return " " .. str
            end,
            padding = { left = 1, right = 1 },
          },
        },
        lualine_b = {
          {
            function()
              local msg = " No Active Lsp"
              local text_clients = ""

              local clients = vim.lsp.get_clients({ bufnr = 0 })
              if next(clients) == nil then
                return msg
              end
              for _, client in ipairs(clients) do
                if client.name ~= "copilot" then
                  text_clients = text_clients .. client.name .. ", "
                end
              end
              if text_clients ~= "" then
                return text_clients:sub(1, -3)
              end
              return msg
            end,
            icon = "",
            color = { fg = colors.text },
            padding = { left = conditions.check_git_workspace() and 1 or 2, right = 0 },
          },
          {
            "branch",
            icon = "",
            color = { fg = colors.mauve },
            padding = { left = 1, right = 0 },
          },
        },
        lualine_c = {
          lualine_utils.root_dir({
            cwd = true,
            separator = { right = "" },
            padding = { left = 1, right = 1 },
          }),
          {
            "diagnostics",
            symbols = {
              error = signs.diagnostic.error,
              warn = signs.diagnostic.warn,
              info = signs.diagnostic.info,
              hint = signs.diagnostic.hint,
            },
          },
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { lualine_utils.pretty_path() },
        },
        lualine_x = {
          {
            function()
              if is_inside_container then
                return " "
              end
              return ""
            end,
            color = { fg = colors.blue },
            padding = { left = 1, right = 1 },
          },
          {
            "diff",
            symbols = {
              added = signs.git.added,
              modified = signs.git.modified,
              removed = signs.git.removed,
            },
            source = function()
              local gitsigns = vim.b.gitsigns_status_dict
              if gitsigns then
                return {
                  added = gitsigns.added,
                  modified = gitsigns.changed,
                  removed = gitsigns.removed,
                }
              end
            end,
          },
          {
            function()
              return require("noice").api.status.command.get()
            end,
            cond = function()
              return package.loaded["noice"] and require("noice").api.status.command.has()
            end,
            color = function()
              return { fg = Snacks.util.color("Statement") }
            end,
          },
          {
            function()
              return require("noice").api.status.mode.get()
            end,
            cond = function()
              return package.loaded["noice"] and require("noice").api.status.mode.has()
            end,
            color = function()
              return { fg = Snacks.util.color("Constant") }
            end,
          },
          {
            function()
              return "  " .. require("dap").status()
            end,
            cond = function()
              return package.loaded["dap"] and require("dap").status() ~= ""
            end,
            color = function()
              return { fg = Snacks.util.color("Debug") }
            end,
          },
        },
        lualine_y = {
          { "progress", separator = " ", padding = { left = 0, right = 0 } },
          {
            function()
              local ft = vim.api.nvim_get_option_value("filetype", { buf = 0 })
              local lines = vim.api.nvim_buf_line_count(0)
              local wc_table = vim.fn.wordcount()

              if wc_table.visual_words and wc_table.visual_chars then
                return table.concat({
                  "‹› ",
                  get_vlinecount_str(),
                  " lines  ",
                  wc_table.visual_words,
                  " words  ",
                  wc_table.visual_chars,
                  " chars ",
                })
              end

              if vim.tbl_contains(noncode_ft, ft) then
                return table.concat({
                  lines,
                  " lines  ",
                  wc_table.words,
                  " words ",
                })
              end

              return table.concat({
                string.format("%0" .. string.len(tostring(lines)) .. "d", vim.fn.line(".")),
                "/",
                tostring(lines),
                " ",
                string.format("%03d", vim.fn.col(".")),
              })
            end,
            padding = { left = 0, right = 1 },
            color = { fg = colors.text },
          },
          {
            function()
              return get_scrollbar()
            end,
            color = { fg = colors.blue },
            padding = { left = 1, right = 0 },
          },
        },
        lualine_z = {},
      }

      require("lualine").setup({
        extensions = { "mason" },
        options = {
          theme = "catppuccin-nvim",
          disabled_filetypes = {
            statusline = {
              "dashboard",
              "snacks_dashboard",
              "AgenticChat",
              "AgenticInput",
              "AgenticCode",
              "AgenticFiles",
              "AgenticDiagnostics",
            },
            winbar = {
              "AgenticChat",
              "AgenticInput",
              "AgenticCode",
              "AgenticFiles",
              "AgenticDiagnostics",
            },
          },
          icons_enabled = true,
          globalstatus = true,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
        },
        sections = sections,
        inactive_sections = sections,
      })
    end)
  end,
  desc = "Initialize statusline after startup",
})
