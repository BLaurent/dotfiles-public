local neogen

local function setup_neogen()
  if neogen then
    return neogen
  end

  vim.pack.add({
    "https://github.com/danymat/neogen",
  }, { confirm = false, load = true })

  neogen = require("neogen")
  neogen.setup({ snippet_engine = "nvim" })
  return neogen
end

vim.keymap.set("n", ";cc", function()
  setup_neogen().generate({})
end, { desc = "Neogen Comment", noremap = true, silent = true })

local mini = require("plugins.coding.mini")
require("config.idle").enqueue("mini-icons", mini.setup_icons, 30)
require("plugins.coding.dap")
require("plugins.coding.neotest")
require("plugins.coding.overseer")
require("plugins.coding.lang")
require("plugins.coding.tiny-code-action")
require("plugins.coding.schema-store")
