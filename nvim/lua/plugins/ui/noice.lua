local M = {}
local loaded = false

function M.setup()
  if loaded then
    return require("noice")
  end
  loaded = true

  vim.pack.add({
    "https://github.com/MunifTanjim/nui.nvim",
    "https://github.com/folke/noice.nvim",
  }, { confirm = false, load = true })

  require("noice").setup({
    cmdline = {
      enabled = true,
      view = "cmdline",
      format = {
        cmdline = { pattern = "^:", icon = " 󰘳  ", lang = "vim" },
        search_down = { kind = "search", pattern = "^/", icon = " ", lang = "regex" },
        search_up = { kind = "search", pattern = "^%?", icon = " ", lang = "regex" },
        filter = { pattern = "^:%s*!", icon = "   ", lang = "bash" },
        help = { pattern = "^:%s*he?l?p?%s+", icon = " 󰋖 " },
        input = { view = "cmdline_input", icon = "󰥻 " },
        lua = {
          pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" },
          icon = "",
          lang = "lua",
        },
      },
    },
    messages = {
      enabled = true,
      view = "notify",
      view_warn = "notify",
      view_error = "notify",
      view_history = "messages",
      view_search = "virtualtext",
    },
    popupmenu = {
      enabled = true,
      backend = "nui",
    },
    notify = {
      enabled = true,
      view = "notify",
    },
    lsp = {
      progress = {
        enabled = false,
        view = "notify",
      },
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = false,
      },
    },
    redirect = {
      view = "popup",
      filter = { event = "msg_show" },
    },
    presets = {
      bottom_search = false,
      command_palette = false,
      inc_rename = true,
      lsp_doc_border = true,
      long_message_to_split = true,
    },
    routes = {
      {
        view = "notify",
        filter = {
          event = "msg_show",
          kind = "search_count",
        },
        opts = { skip = true },
      },
      {
        view = "mini",
        filter = {
          event = "msg_show",
          any = {
            find = "code-action",
          },
        },
        opts = { skip = false },
      },
      {
        filter = {
          event = "notify",
          any = {
            { find = "Searching in files..." },
            { find = "Loading workspace" },
            { find = "Diagnosing" },
            { find = "Processing file symbols..." },
          },
        },
        opts = { skip = true },
      },
      {
        filter = {
          event = "msg_show",
          any = {
            { find = "%d+L, %d+B" },
            { find = "; after #%d+" },
            { find = "; before #%d+" },
            { find = "%d fewer lines" },
            { find = "%d more lines" },
          },
        },
        opts = { skip = true },
      },
    },
  })

  vim.keymap.set({ "i", "n", "s" }, "<C-f>", function()
    if not require("noice.lsp").scroll(4) then
      return "<C-f>zz"
    end
  end, { silent = true, expr = true, desc = "Scroll Forward" })

  vim.keymap.set({ "i", "n", "s" }, "<C-b>", function()
    if not require("noice.lsp").scroll(-4) then
      return "<C-b>zz"
    end
  end, { silent = true, expr = true, desc = "Scroll Backward" })

  return require("noice")
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(M.setup)
  end,
  desc = "Initialize Noice after the first screen",
})

return M
