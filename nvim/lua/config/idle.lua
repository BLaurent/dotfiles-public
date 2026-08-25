local M = {}

local queue = {}
local pending = {}
local completed = {}
local sequence = 0
local busy = false
local cooling_down = false

local function notify_error(name, err)
  vim.schedule(function()
    vim.notify(
      ("Idle task %q failed:\n%s"):format(name, err),
      vim.log.levels.ERROR,
      { title = "Idle task" }
    )
  end)
end

local function remove_queued(name)
  for index, job in ipairs(queue) do
    if job.name == name then
      table.remove(queue, index)
      return job
    end
  end
end

local function execute(job)
  pending[job.name] = nil
  completed[job.name] = true
  busy = true

  local ok, err = xpcall(job.callback, debug.traceback)
  if not ok then
    notify_error(job.name, err)
  end

  busy = false
  cooling_down = true
  vim.defer_fn(function()
    cooling_down = false
  end, 100)

  return ok
end

---@param name string
---@param callback function
---@param priority? integer
---@return boolean queued
function M.enqueue(name, callback, priority)
  if completed[name] or pending[name] then
    return false
  end

  sequence = sequence + 1
  local job = {
    name = name,
    callback = callback,
    priority = priority or 50,
    sequence = sequence,
  }

  pending[name] = job
  queue[#queue + 1] = job
  table.sort(queue, function(left, right)
    if left.priority == right.priority then
      return left.sequence < right.sequence
    end
    return left.priority < right.priority
  end)

  return true
end

---@param name string
---@param callback? function
---@return boolean ran
function M.run_now(name, callback)
  if completed[name] then
    return false
  end

  local job = remove_queued(name) or pending[name]
  if not job and callback then
    job = { name = name, callback = callback }
  end
  if not job then
    return false
  end

  return execute(job)
end

---@return boolean ran
function M.run_next()
  if busy or cooling_down or #queue == 0 then
    return false
  end
  return execute(table.remove(queue, 1))
end

---@param name string
---@return boolean
function M.is_completed(name)
  return completed[name] == true
end

---@param name string
---@return boolean
function M.is_pending(name)
  return pending[name] ~= nil
end

vim.api.nvim_create_autocmd("SafeState", {
  group = vim.api.nvim_create_augroup("IdleWorkQueue", { clear = true }),
  callback = function()
    M.run_next()
  end,
  desc = "Run one queued task while Neovim is waiting for input",
})

return M
