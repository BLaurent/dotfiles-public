local loaded = false

local function setup_agentic()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({ "https://github.com/carlos-algms/agentic.nvim" })

  require("agentic").setup({
    -- Any ACP-compatible provider works. Built-in: "claude-agent-acp" | "gemini-acp" | "codex-acp" | "opencode-acp" | "cursor-acp" | "copilot-acp" | "auggie-acp" | "mistral-vibe-acp" | "cline-acp" | "goose-acp" | "kiro-acp" | "pi-acp"
    provider = "oh-my-pi-acp", -- setting the name here is all you need to get started
    acp_providers = {
      ["oh-my-pi-acp"] = {
        name = "Oh My Pi ACP",
        command = "omp",
        args = { "acp" },
        default_mode = "bypassPermissions",
        env = {},
      },
    },
  })
end

vim.keymap.set({ "n", "v", "i" }, "<M-\\>", function()
  setup_agentic()
  require("agentic").toggle()
end, { desc = "Toggle Agentic Chat" })

vim.keymap.set({ "n", "v" }, "<M-'>", function()
  setup_agentic()
  require("agentic").add_selection_or_file_to_context()
end, { desc = "Add file or selection to Agentic to Context" })

vim.keymap.set({ "n", "v", "i" }, "<M-,>", function()
  setup_agentic()
  require("agentic").new_session()
end, { desc = "New Agentic Session" })

vim.keymap.set({ "n", "v", "i" }, "<M-i>r", function()
  setup_agentic()
  require("agentic").restore_session()
end, { desc = "Agentic Restore session", silent = true })

vim.keymap.set("n", "<leader>ad", function()
  setup_agentic()
  require("agentic").add_current_line_diagnostics()
end, { desc = "Add current line diagnostic to Agentic" })

vim.keymap.set("n", "<leader>aD", function()
  setup_agentic()
  require("agentic").add_buffer_diagnostics()
end, { desc = "Add all buffer diagnostics to Agentic" })
