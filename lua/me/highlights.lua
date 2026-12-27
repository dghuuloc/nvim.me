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

  local fg = hex_to_rgb(foreground)
  local bg = hex_to_rgb(background)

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

-- Find the closest alpha for a target color.
---@param foreground string
---@param background string
---@param target string
---@return number
local function find_blend_alpha(foreground, background, target)
  local target_rgb = hex_to_rgb(target)

  local best_alpha = 0
  local best_error = math.huge

  for i = 0, 100000 do
    local alpha = i / 100000
    local result = hex_to_rgb(blend(foreground, alpha, background))

    local error = 0

    for channel = 1, 3 do
      error = error + (result[channel] - target_rgb[channel]) ^ 2
    end

    if error < best_error then
      best_error = error
      best_alpha = alpha
    end

    if error == 0 then
      break
    end
  end

  return best_alpha, best_error
end


-- Define global highlight engine
local function hi(name, val)
  vim.api.nvim_set_hl(0, name, val)
end

local c = {

  -- colors
  red = get_color_hex("LightCoral"),	           -- #F08080
  green = get_color_hex("NvimLightGreen"),       -- #B3F6C0
  yellow = get_color_hex("NvimLightYellow"),     -- #FCE094
  magenta = get_color_hex("NvimLightMagenta"),   -- #FFCAFF
  orange = get_color_hex("LightSalmon"),         -- #FFA07A
  blue = get_color_hex("LightSkyBlue"),          -- #87CEFA
  cyan = get_color_hex("NvimLightCyan"),         -- #8CF8F7

  red1 = "#F08080",
  green1 = "#B3F6C0",
  yellow1 = "#FCE094",
  magenta1 = "#FFCAFF",
  orange1 = "#FFA07A",
  blue1 = "#87CEFA",
  cyan1 = "#8CF8F7",


  -- Blacks/grays
  black = get_color_hex("NvimDarkGray1"),
  gray0 = get_color_hex("NvimDarkGray2"),
  gray1 = get_color_hex("NvimDarkGray3"),
  gray2 = get_color_hex("NvimDarkGray4"),
  -- gray3 = blend("#FFFFFF", 0.03294, M.gray2),

  -- Whites.
  white0 = get_color_hex("NvimLightGray1"),
  white1 = get_color_hex("NvimLightGray2"),
  white2 = get_color_hex("NvimLightGray3"),
  white3 = get_color_hex("NvimLightGray4"),
}

c.fg = c.white0
c.bg = c.gray0
c.bg_dark = c.black
c.bg_float = blend(c.bg, 0.55, c.bg_dark)
c.fg_dim = blend(c.white2, 0.65, c.bg_dark)
c.bg_highlight = c.gray1

c.diff = {
  add = blend(c.green, 0.2, c.bg_dark),
  delete = blend(c.red, 0.2, c.bg_dark),
  change = blend(c.blue, 0.2, c.bg_dark),
  text = blue,
}

-- local M = {
--     -- Backgrounds.
--     bg = "#171C24",
--     bg_dark = "#12171E",
--     bg_float = "#202733",
--     bg_highlight = "#293442",
--     bg_selection = "#354456",
--
--     -- Foregrounds.
--     fg = "#DCE3EA",
--     fg_secondary = "#AAB7C4",
--     fg_muted = "#788797",
--
--     -- Accents.
--     red = "#E78383",
--     orange = "#E8A477",
--     yellow = "#D9C184",
--     green = "#91BFA5",
--     cyan = "#80C3C5",
--     blue = "#88AEDD",
--     purple = "#B5A0D5",
--     pink = "#D69CB8",
-- }

-- local palette = {
--     bg         = "#1B2029",
--     bg_dark    = "#171C24",
--     bg_surface = "#242933",
--     bg_float   = "#2E3440",
--     bg_overlay = "#3B4252",
--
--     fg_muted   = "#AAB3C5",
--
-- }


local palette = {
  -- Polar Night: Background
  bg_dark      = "#151A22",
  bg           = "#1B2029",
  bg_sidebar   = "#202733",
  bg_surface   = "#252D39",
  bg_float     = "#303A49",
  bg_highlight = "#394455",
  border       = "#465366",

  -- Snow Storm: Foreground
  fg_subtle    = "#7E899B",
  fg_muted     = "#AAB4C3",
  fg           = "#D8DEE9",
  fg_bright    = "#ECEFF4",

  -- Frost: Accent
  teal         = "#8FBCBB",
  cyan         = "#88C0D0",
  blue         = "#81A1C1",
  blue_dark    = "#5E81AC",

  -- Aurora: Semantic
  red          = "#BF616A",
  orange       = "#D08770",
  yellow       = "#EBCB8B",
  green        = "#A3BE8C",
  purple       = "#B48EAD",
}


-- hi("Normal", { bg = "#242933", })
-- hi("Normal", { bg ="#191D24", })
hi("Normal", { bg ="#1B2029", })
-- hi("Normal", { bg = M.bg, })

hi("NormalFloat", { fg = c.fg, bg = c.bg })
hi("FloatBorder", { fg = c.fg, bg = c.bg })
hi("Visual", { bg = c.bg_highlight, })
-- hi("Statement", { fg = palette.red1, bold = false })

-- Syntax tweaks.
-- hi("MatchParen", { bg = palette.bg, underline = true })
-- hi("Statement", { fg = palette.orange, bold = false })
-- hi("Comment", { italic = true })
-- hi("Title", { fg = palette.yellow, bold = true })
-- hi("Constant", { bold = true })
-- hi("Number", { fg = palette.magenta })
-- hi("Boolean", { link = "Constant" })
-- hi("Type", { fg = palette.yellow })
-- hi("PreProc", { link = "Function" })
--
-- ["@module"] = { italic = true, fg = P.fg })
-- ["@keyword.directive"] = { fg = P.red })
-- ["@keyword.import"] = { link = "@keyword.directive" })
-- ["@boolean"] = { link = "Number" })
-- ["@string.special.url.gdscript"] = { underline = false })



-- local alpha, error = find_blend_alpha(
--   "#FFFFFF",
--   "#4F5258",
--   "#55585E"
-- )

-- print(alpha, error)
-- print(blend("#FFFFFF", alpha, "#4F5258"))

