
-- ============================================================================
-- Eirvoss Color Optimizer
--
-- Find OKLCH coordinates from target HEX colors.
--
-- Run:
--   :luafile scripts/optimize_colors.lua
-- ============================================================================

local dev = dofile("scripts/_common.lua")
local c = dev.color

-- Configuration --------------------------------------------------------------

local targets = {
  blue0 = "#5E81AC",
  blue1 = "#81A1C1",
  blue2 = "#88C0D0",
}

local names = {
  "blue0",
  "blue1",
  "blue2",
}

local options = {}

local precision = 12

-- Processing -----------------------------------------------------------------

dev.header("EIRVOSS COLOR OPTIMIZER")

local stats = {
  processed = 0,
  exact = 0,
  inexact = 0,
  failed = 0,
}

dev.each(targets, names, function(name, hex)
  local result = dev.run(name, function()
    return c.optimize_oklch(dev.normalize_hex(hex), options)
  end)

  if not result then
    stats.failed = stats.failed + 1
    return
  end

  stats.processed = stats.processed + 1

  if result.exact then
    stats.exact = stats.exact + 1
  else
    stats.inexact = stats.inexact + 1
  end

  dev.section(name)

  print("Target:   " .. hex)
  print("HEX:      " .. result.hex)
  print("Distance: " .. tostring(result.distance))
  print("Exact:    " .. tostring(result.exact))

  print("")
  print(string.format(
    "palette.%s = oklch({",
    name
  ))

  print(string.format(
    "  L = %." .. precision .. "f,",
    result.L
  ))

  print(string.format(
    "  C = %." .. precision .. "f,",
    result.C
  ))

  print(string.format(
    "  h = %." .. precision .. "f,",
    result.h
  ))

  print("})")
end)

-- Summary --------------------------------------------------------------------

dev.summary({
  Processed = stats.processed,
  Exact = stats.exact,
  Inexact = stats.inexact,
  Failed = stats.failed,
})
