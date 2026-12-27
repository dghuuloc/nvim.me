-- highlight utils
-- Check whether a color is NONE.
local function is_none(str)
  return type(str) == "string"
    and (str:upper() == "NONE")
end

-- Convert HEX color to RGB.
---@param c string #RRGGBB
local function hex_to_rgb(c)
  assert(
    type(c) == "string"
      and c:match("^#%x%x%x%x%x%x$"),
    "color must be a valid HEX color (#RRGGBB)"
  )
  c = string.lower(c)
  return {
    tonumber(c:sub(2, 3), 16),
    tonumber(c:sub(4, 5), 16),
    tonumber(c:sub(6, 7), 16)
  }
end

-- Blend foreground and background colors.
---@param foreground string Foreground HEX color
---@param alpha number|string Alpha between 0 and 1, or HEX alpha (00-FF)
---@param background string Background HEX color
local function blend(foreground, alpha, background)
  if is_none(foreground) or is_none(background) then
    return "NONE"
  end

  if type(alpha) == "string" then
    assert(alpha:match("^%x%x$"), "alpha must be a HEX byte (00-FF)")
    alpha = tonumber(alpha, 16) / 0xff
  end

  assert(
    type(alpha) == "number" and alpha >= 0 and alpha <= 1,
    "alpha must be a number between 0 and 1"
  )

  local fg = { hex_to_rgb(foreground) }
  local bg = { hex_to_rgb(background) }

  local function blend_channel(i)
    local ret = alpha * fg[i] + (1 - alpha) * bg[i]
    return math.floor(math.min(math.max(0, ret), 255) + 0.5)
  end

  return string.format(
    "#%02x%02x%02x",
    blend_channel(1),
    blend_channel(2),
    blend_channel(3)
  )
end

-- Resolve Neovim color name to HEX.
---@param name string
local function get_color_hex(name)
  local rgb = vim.api.nvim_get_color_by_name(name)
  assert(rgb >= 0, "Invalid color name: " .. name)

  return string.format("#%06x", rgb)
end

-- Define global highlight engine
local function hi(name, val)
  vim.api.nvim_set_hl(0, name, val)
end


