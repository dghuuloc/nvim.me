
-- ============================================================================
-- Eirvoss Development Tools
-- Shared utilities
--
-- Internal module for scripts/*.lua
-- ============================================================================

local root = vim.fn.getcwd()

package.path = root .. "/lua/?.lua;"
  .. root .. "/lua/?/init.lua;"
  .. root .. "/scripts/?.lua;"
  .. package.path

local M = {}

M.root = root
M.color = require("util.color")

-- ---------------------------------------------------------------------------
-- Output
-- ---------------------------------------------------------------------------

function M.header(title)
  print("")
  print(string.rep("=", 80))
  print(title)
  print(string.rep("=", 80))
end

function M.section(title)
  print("")
  print(title)
  print(string.rep("-", 80))
end

function M.summary(items)
  M.section("SUMMARY")

  for name, value in pairs(items) do
    print(string.format("%-20s %s", name .. ":", tostring(value)))
  end

  print(string.rep("=", 80))
end

function M.run(name, callback)
  local ok, result = pcall(callback)

  if not ok then
    print(string.format("[ERROR] %s: %s", name, tostring(result)))
    return nil
  end

  return result
end

-- ---------------------------------------------------------------------------
-- Formatting
-- ---------------------------------------------------------------------------

function M.format_oklch(result, precision)
  precision = precision or 12

  return string.format(
    "L = %." .. precision .. "f, C = %." .. precision .. "f, h = %." .. precision .. "f",
    result.L,
    result.C,
    result.h
  )
end

function M.format_rgb(rgb, precision)
  precision = precision or 9

  return string.format(
    "R = %." .. precision .. "f, G = %." .. precision .. "f, B = %." .. precision .. "f",
    rgb.r,
    rgb.g,
    rgb.b
  )
end

function M.normalize_hex(hex)
  assert(type(hex) == "string", "HEX must be a string")

  hex = hex:upper()

  if hex:sub(1, 1) ~= "#" then
    hex = "#" .. hex
  end

  assert(
    hex:match("^#%x%x%x%x%x%x$"),
    "Expected a 6-digit HEX color"
  )

  return hex
end

-- ---------------------------------------------------------------------------
-- Ordered iteration
-- ---------------------------------------------------------------------------

function M.each(targets, names, callback)
  for _, name in ipairs(names) do
    local value = targets[name]

    if value ~= nil then
      callback(name, value)
    end
  end
end

return M
