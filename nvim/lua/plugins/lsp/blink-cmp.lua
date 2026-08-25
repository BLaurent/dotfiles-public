local M = {}
local idle = require("config.idle")
local loaded = false

function M.setup()
  if loaded then
    return require("blink.cmp")
  end
  loaded = true

  vim.pack.add({
    "https://github.com/rafamadriz/friendly-snippets",
    "https://github.com/mikavilpas/blink-ripgrep.nvim",
    "https://github.com/Kaiser-Yang/blink-cmp-dictionary",
    "https://github.com/folke/lazydev.nvim",
    "https://github.com/saghen/blink.compat",
    "https://github.com/fang2hou/blink-copilot",
    "https://github.com/copilotlsp-nvim/copilot-lsp",
    {
      src = "https://github.com/saghen/blink.cmp",
      version = vim.version.range("^1"),
    },
  })
  local blink = require("blink.cmp")
  blink.setup({
    keymap = {
      preset = "enter",
      ["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
      ["<C-b>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      ["<C-e>"] = {
        function(cmp)
          if not require("copilot-lsp.nes").clear() then
            cmp.cancel()
          end
        end,
        "cancel",
        "fallback",
      },
      ["<C-n>"] = { "select_next", "fallback" },
      ["<Tab>"] = {
        "select_next",
        "snippet_forward",
        "fallback",
      },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<CR>"] = { "accept", "fallback" },
    },
    appearance = {
      nerd_font_variant = "mono",
      use_nvim_cmp_as_default = true,
    },
    completion = {
      accept = { auto_brackets = { enabled = true } },
      ghost_text = { enabled = false },
      list = {
        selection = { preselect = true, auto_insert = false },
      },
      documentation = { auto_show = true, auto_show_delay_ms = 500 },
      menu = { draw = { treesitter = { "lsp" } } },
    },
    sources = {
      default = { "lsp", "buffer", "snippets", "path", "ripgrep", "copilot" },
      per_filetype = {
        md = { "lsp", "buffer", "copilot", "snippets", "path", "ripgrep", "dictionary" },
        txt = { "buffer", "copilot", "path", "ripgrep", "dictionary" },
        ["dap-repl"] = { "path" },
        dap_console = { "path" },
        AgenticInput = { "lsp", "copilot", "path", "ripgrep" },
      },

      providers = {
        -- https://github.com/Kaiser-Yang/blink-cmp-dictionary
        -- In macOS to get started with a dictionary:
        -- cp /usr/share/dict/words ~/git/dotfiles/dictionaries
        dictionary = {
          module = "blink-cmp-dictionary",
          name = "Dict",
          score_offset = 20, -- the higher the number, the higher the priority
          enabled = true,
          max_items = 8,
          min_keyword_length = 3,
          opts = {
            dictionary_directories = { vim.fn.expand("~/git/blaurent/dictionaries") },
          },
        },
        ripgrep = {
          module = "blink-ripgrep",
          name = "Ripgrep",
        },
        copilot = {
          name = "copilot",
          module = "blink-copilot",
          score_offset = 100,
          async = true,
          opts = { max_completions = 3, max_attempts = 4 },
        },
      },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  })
  return blink
end

idle.enqueue("blink-cmp", M.setup, 40)

vim.api.nvim_create_autocmd("InsertEnter", {
  pattern = "*",
  group = vim.api.nvim_create_augroup("BlinkCmpLazyLoad", { clear = true }),
  once = true,
  callback = function()
    idle.run_now("blink-cmp", M.setup)
  end,
})

return M
