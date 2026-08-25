local overseer = require("overseer")

local GO_ERRORFORMAT = [[%-G# %.%#,%A%f:%l:%c: %m,%A%f:%l: %m,%C%*\s%m,%-G%.%#]]
local CARGO_ERRORFORMAT = [[%Eerror: %\%%(aborting %\|could not compile%\)%\@!%m,]]
  .. [[%Eerror[E%n]: %m,]]
  .. [[%Inote: %m,]]
  .. [[%Wwarning: %\%%(%.%# warning%\)%\@!%m,]]
  .. [[%C %#--> %f:%l:%c,]]
  .. [[%E  left:%m,%C right:%m %f:%l:%c,%Z,]]
  .. [[%.%#panicked at \'%m\'\, %f:%l:%c]]

local M = { name = "project_build" }

local function path_exists(path)
  return vim.uv.fs_stat(path) ~= nil
end

local function ancestor_dirs(start_dir)
  local dirs = {}
  local dir = start_dir

  while true do
    table.insert(dirs, dir)
    if path_exists(vim.fs.joinpath(dir, ".git")) then
      break
    end

    local parent = vim.fs.dirname(dir)
    if not parent or parent == dir then
      break
    end
    dir = parent
  end

  return dirs
end

local function decode_package(path, errors)
  local ok, result = pcall(vim.fn.readfile, path)
  if not ok then
    table.insert(errors, "Cannot decode " .. path .. ": " .. tostring(result))
    return nil
  end

  ok, result = pcall(vim.json.decode, table.concat(result, "\n"))
  if not ok then
    table.insert(errors, "Cannot decode " .. path .. ": " .. tostring(result))
    return nil
  end

  if type(result) ~= "table" then
    return nil
  end
  return result
end

local function task_components(parser)
  return {
    "default",
    { "unique", replace = true },
    parser,
    { "on_result_diagnostics", remove_on_restart = true },
    "on_result_diagnostics_trouble",
  }
end

local function build_template(name, cwd, cmd, parser)
  return {
    name = name,
    tags = { overseer.TAG.BUILD },
    params = {},
    builder = function()
      return {
        name = name,
        cmd = cmd,
        cwd = cwd,
        components = task_components(parser),
      }
    end,
  }
end

local function add_go_template(search_dir, templates, errors)
  local manifest = vim.fs.find("go.mod", { path = search_dir, upward = true, type = "file" })[1]
  if not manifest then
    return
  end

  local cwd = vim.fs.normalize(vim.fs.dirname(manifest))
  if vim.fn.executable("go") == 0 then
    table.insert(errors, 'Command "go" is not executable for ' .. cwd)
    return
  end

  local name = "Build Go [" .. cwd .. "]"
  table.insert(
    templates,
    build_template(
      name,
      cwd,
      { "go", "build", "./..." },
      { "on_output_parse", errorformat = GO_ERRORFORMAT }
    )
  )
end

local function add_cargo_template(search_dir, templates, errors)
  local manifest = vim.fs.find("Cargo.toml", { path = search_dir, upward = true, type = "file" })[1]
  if not manifest then
    return
  end

  local cwd = vim.fs.normalize(vim.fs.dirname(manifest))
  if vim.fn.executable("cargo") == 0 then
    table.insert(errors, 'Command "cargo" is not executable for ' .. cwd)
    return
  end

  local name = "Build Cargo [" .. cwd .. "]"
  table.insert(
    templates,
    build_template(
      name,
      cwd,
      { "cargo", "build" },
      { "on_output_parse", errorformat = CARGO_ERRORFORMAT }
    )
  )
end

local function find_package(dirs, errors)
  for index, dir in ipairs(dirs) do
    local path = vim.fs.joinpath(dir, "package.json")
    if path_exists(path) then
      local package = decode_package(path, errors)
      if
        package
        and type(package.scripts) == "table"
        and type(package.scripts.build) == "string"
        and package.scripts.build ~= ""
      then
        return package, index
      end
    end
  end
end

local function package_manager(dirs, package_dir_index, package, package_cwd, errors)
  for index = package_dir_index, #dirs do
    local dir = dirs[index]
    local current_package = package
    if index ~= package_dir_index then
      local path = vim.fs.joinpath(dir, "package.json")
      current_package = path_exists(path) and decode_package(path, errors) or nil
    end

    local declared_manager = current_package and current_package.packageManager
    if type(declared_manager) == "string" and declared_manager ~= "" then
      if vim.startswith(declared_manager, "pnpm@") then
        return "pnpm"
      end
      if vim.startswith(declared_manager, "npm@") then
        return "npm"
      end

      table.insert(
        errors,
        'Unsupported packageManager "' .. declared_manager .. '" for ' .. package_cwd
      )
      return nil
    end

    if path_exists(vim.fs.joinpath(dir, "pnpm-lock.yaml")) then
      return "pnpm"
    end
    if path_exists(vim.fs.joinpath(dir, "package-lock.json")) then
      return "npm"
    end
  end

  return "npm"
end

local function add_typescript_template(search_dir, templates, errors)
  local dirs = ancestor_dirs(search_dir)
  local package, package_dir_index = find_package(dirs, errors)
  if not package then
    return
  end

  local cwd = dirs[package_dir_index]
  local manager = package_manager(dirs, package_dir_index, package, cwd, errors)
  if not manager then
    return
  end
  if vim.fn.executable(manager) == 0 then
    table.insert(errors, 'Command "' .. manager .. '" is not executable for ' .. cwd)
    return
  end

  local package_name = type(package.name) == "string" and package.name ~= "" and package.name
    or vim.fs.basename(cwd)
  local name = "Build " .. manager .. " (" .. package_name .. ") [" .. cwd .. "]"
  table.insert(
    templates,
    build_template(
      name,
      cwd,
      { manager, "run", "build" },
      { "on_output_parse", problem_matcher = "$tsc" }
    )
  )
end

function M.discover(search)
  local search_dir = vim.fs.normalize(vim.fn.fnamemodify(search.dir, ":p"))
  local templates = {}
  local errors = {}

  add_go_template(search_dir, templates, errors)
  add_cargo_template(search_dir, templates, errors)
  add_typescript_template(search_dir, templates, errors)

  return templates, errors
end

function M.generator(search)
  local templates = M.discover(search)
  return templates
end

return M
