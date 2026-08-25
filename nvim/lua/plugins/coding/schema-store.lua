local loaded = false

local function setup_schema_store()
  if loaded then
    return
  end
  loaded = true

  vim.pack.add({
    "https://github.com/b0o/SchemaStore.nvim",
  }, { confirm = false, load = true })

  local schemastore = require("schemastore")

  vim.lsp.config("jsonls", {
    settings = {
      json = {
        schemas = schemastore.json.schemas(),
        validate = { enable = true },
      },
    },
  })

  vim.lsp.config("yamlls", {
    settings = {
      yaml = {
        schemaStore = {
          enable = false,
          url = "",
        },
        schemas = schemastore.yaml.schemas(),
      },
    },
  })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "json", "jsonc", "yaml", "yaml.helm-values", "yml" },
  callback = setup_schema_store,
})
