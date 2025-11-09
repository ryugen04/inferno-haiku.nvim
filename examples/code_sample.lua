-- Lua code example
local M = {}

function M.setup(config)
  return config
end

function M.test()
  print("test")
end

function M.another_function()
  local x = 1
  local y = 2
  return x + y
end

-- This is a comment line
local function private()
  return nil
end

return M
