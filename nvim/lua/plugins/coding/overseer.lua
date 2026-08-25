local overseer

local function setup_overseer()
  if overseer then
    return overseer
  end

  vim.pack.add({
    "https://github.com/stevearc/overseer.nvim",
  }, { confirm = false, load = true })

  overseer = require("overseer")
  overseer.setup({ dap = false })

  return overseer
end

local function normalize_diagnostics(task, result, parse_root)
  if not result.diagnostics then
    return
  end

  local diagnostics = {}
  for _, diagnostic in ipairs(result.diagnostics) do
    local keep = true
    local filename = diagnostic.filename
    if not filename and diagnostic.bufnr and diagnostic.bufnr ~= 0 then
      filename = vim.api.nvim_buf_get_name(diagnostic.bufnr)
      diagnostic.filename = filename
    end
    if type(filename) == "string" and vim.startswith(filename, "/") then
      local relative_path = vim.fs.relpath(parse_root, filename)
      if relative_path then
        local candidate = vim.fs.normalize(vim.fs.joinpath(task.cwd, relative_path))
        if vim.uv.fs_stat(candidate) then
          diagnostic.filename = candidate
          diagnostic.bufnr = vim.fn.bufadd(candidate)
        elseif not vim.uv.fs_stat(filename) then
          keep = false
        end
      end
    end

    if keep then
      if type(diagnostic.col) == "number" and diagnostic.col > 0 then
        diagnostic.col = diagnostic.col - 1
      end
      table.insert(diagnostics, diagnostic)
    end
  end
  result.diagnostics = diagnostics
end

local function run_build()
  local loaded_overseer = setup_overseer()
  local provider = require("overseer.template.project_build")
  local buffer_name = vim.api.nvim_buf_get_name(0)
  local dir

  if vim.bo.buftype == "" and buffer_name ~= "" then
    dir = vim.fs.dirname(buffer_name)
  else
    dir = vim.fn.getcwd()
  end
  dir = vim.fs.normalize(dir)

  local templates, errors = provider.discover({
    dir = dir,
    filetype = vim.bo.filetype,
  })

  if #templates == 0 then
    local message
    if #errors > 0 then
      message = table.concat(errors, "\n")
    else
      message = "No Go, Cargo, npm, or pnpm build found from " .. dir
    end
    vim.notify(message, vim.log.levels.WARN)
    return
  end

  local function start_template(template)
    if not template then
      return
    end

    local ok, err = pcall(function()
      local task_definition = template.builder({})
      local task = loaded_overseer.new_task(task_definition)
      local parse_root = vim.fs.normalize(vim.fn.getcwd())
      task:subscribe("on_preprocess_result", function(_, result)
        normalize_diagnostics(task, result, parse_root)
      end)
      task:start()
    end)
    if not ok then
      vim.notify("Failed to create build task: " .. tostring(err), vim.log.levels.ERROR)
    end
  end

  if #templates == 1 then
    start_template(templates[1])
    return
  end

  vim.ui.select(templates, {
    prompt = "Build task:",
    format_item = function(template)
      return template.name
    end,
  }, start_template)
end

vim.api.nvim_create_user_command("Build", run_build, {})

vim.keymap.set("n", "<leader>cb", run_build, { desc = "Build Project (Overseer)" })
