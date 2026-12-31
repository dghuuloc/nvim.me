-- ============================================================================
-- Eirvoss Color Inspector
--
-- Inspect HEX and OKLCH values.
--
-- Run:
--   :luafile scripts/inspect_color.lua
-- ============================================================================

local dev = dofile("scripts/_common.lua")
local c = dev.color

-- Configuration --------------------------------------------------------------

local targets = {
  blue_base = "#6EACD7",
  blue_dim = "#5E81AC",
  blue_bright = "#88C0D0",

  glacial = "#789DB8",
  patina = "#78A99A",
  lichen = "#A2A27C",
  heather = "#9C91BA",
}

local names = {
  "blue_base",
  "blue_dim",
  "blue_bright",
  "glacial",
  "patina",
  "lichen",
  "heather",
}

-- Processing -----------------------------------------------------------------

dev.header("EIRVOSS COLOR INSPECTOR")

dev.each(targets, names, function(name, hex)
  local result = dev.run(name, function()
    return c.to_oklch(dev.normalize_hex(hex))
  end)

  if not result then
    return
  end

  dev.section(name)

  print("HEX: " .. hex)
  print(dev.format_oklch(result))
end)
