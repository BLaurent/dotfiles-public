local M = {}

local adapters = {}
local adapter_factories = {}
local registered_adapters = {}
local neotest_instance
local configured = false

local function load_neotest()
  if neotest_instance then
    return neotest_instance
  end

  vim.pack.add({
    "https://github.com/nvim-neotest/nvim-nio",
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/nvim-neotest/neotest",
  }, { confirm = false, load = true })

  neotest_instance = require("neotest")
  return neotest_instance
end

local function add_adapter(name, factory)
  local adapter = factory()
  assert(adapter.name == name, ("Expected Neotest adapter %q, got %q"):format(name, adapter.name))
  adapters[#adapters + 1] = adapter
end

local function setup_neotest()
  local instance = load_neotest()
  if configured then
    return instance
  end

  for _, registration in ipairs(adapter_factories) do
    add_adapter(registration.name, registration.factory)
  end

  instance.setup({
    adapters = adapters,
    output = { open_on_run = true },
    status = { virtual_text = true },
  })

  adapters = require("neotest.config").adapters
  configured = true
  return instance
end

function M.register_adapter(name, factory)
  if registered_adapters[name] then
    return
  end

  registered_adapters[name] = true
  if configured then
    add_adapter(name, factory)
  else
    adapter_factories[#adapter_factories + 1] = { name = name, factory = factory }
  end
end

local function map(lhs, callback, desc)
  vim.keymap.set("n", lhs, function()
    callback(setup_neotest())
  end, { desc = desc })
end

map("<leader>ta", function(neotest)
  neotest.run.attach()
end, "Attach to Test (Neotest)")

map("<leader>tt", function(neotest)
  neotest.run.run(vim.fn.expand("%"))
end, "Run File (Neotest)")

map("<leader>tT", function(neotest)
  neotest.run.run(vim.uv.cwd())
end, "Run All Test Files (Neotest)")

map("<leader>tr", function(neotest)
  neotest.run.run()
end, "Run Nearest (Neotest)")

map("<leader>tl", function(neotest)
  neotest.run.run_last()
end, "Run Last (Neotest)")

map("<leader>ts", function(neotest)
  neotest.summary.toggle()
end, "Toggle Summary (Neotest)")

map("<leader>to", function(neotest)
  neotest.output.open({ enter = true, auto_close = true })
end, "Show Output (Neotest)")

map("<leader>tO", function(neotest)
  neotest.output_panel.toggle()
end, "Toggle Output Panel (Neotest)")

map("<leader>tS", function(neotest)
  neotest.run.stop()
end, "Stop (Neotest)")

map("<leader>tw", function(neotest)
  neotest.watch.toggle(vim.fn.expand("%"))
end, "Toggle Watch (Neotest)")

return M
