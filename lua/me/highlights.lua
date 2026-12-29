-- ============================================================================
-- Eirvoss
-- A refined, cool-toned colorscheme for Neovim.
-- ============================================================================

-- ============================================================================
-- 1. Configuration
-- 2. Color Utilities
-- 3. Base Palette
-- 4. Derived Palette
-- 5. Highlight Utilities
-- 6. Editor Highlights
-- 7. Vim Syntax Highlights
-- 8. Treesitter Highlights
-- 9. LSP Semantic Tokens
-- 10. Diagnostics
-- 11. Git / Diff
-- 12. Terminal Colors
-- 13. Plugin Integrations
-- 14. Apply Highlights
-- ============================================================================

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

-- Define global highlight engine
local function hi(name, val)
  vim.api.nvim_set_hl(0, name, val)
end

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
  -- pink         = "#D0879A",
}

local derived = {
  -- Foreground variants
  white0_normal = blend(palette.fg, 0.78, palette.bg),
  white0_reduce_blue = blend(palette.fg, 0.78, palette.bg_float),
  -- Cyan / Teal variants
  cyan_bright = blend(palette.teal, 0.85, palette.fg_bright),
  cyan_dim = blend(palette.teal, 0.85, palette.bg_float),
  -- Red variants
  red_bright = blend(palette.red, 0.85, palette.fg_bright),
  red_dim = blend(palette.red, 0.85, palette.bg_float),
  -- Orange variants
  orange_bright = blend(palette.orange, 0.85, palette.fg_bright),
  orange_dim = blend(palette.orange, 0.85, palette.bg_float),
  -- Yellow variants
  yellow_bright = blend(palette.yellow, 0.85, palette.fg_bright),
  yellow_dim = blend(palette.yellow, 0.85, palette.bg_float),
  -- Green variants
  green_bright = blend(palette.green, 0.85, palette.fg_bright),
  green_dim = blend(palette.green, 0.85, palette.bg_float),
  -- Purple / Magenta variants
  magenta_bright = blend(palette.purple, 0.85, palette.fg_bright),
  magenta_dim = blend(palette.purple, 0.85, palette.bg_float),
  -- Editor
  cursor_line = blend( palette.fg, 0.035, palette.bg),
  cursor_column = blend( palette.fg, 0.035, palette.bg),
  selection = blend( palette.blue, 0.22, palette.bg),
  visual = blend( palette.blue_dark, 0.30, palette.bg),
  search = blend(palette.yellow, 0.24, palette.bg),
  inc_search = blend( palette.orange, 0.28, palette.bg),
  match = blend( palette.teal, 0.18, palette.bg),
  directory = blend(palette.blue, 0.75, palette.fg),
  -- Foreground
  fg_disabled = blend( palette.fg, 0.35, palette.bg),
  fg_nontext = blend( palette.fg, 0.20, palette.bg),
  fg_line_nr = blend( palette.fg, 0.30, palette.bg),
  fg_line_nr_active = blend( palette.fg, 0.65, palette.bg),
  -- Semantic backgrounds
  error_bg = blend( palette.red, 0.14, palette.bg),
  warning_bg = blend( palette.yellow, 0.14, palette.bg),
  info_bg = blend( palette.teal, 0.14, palette.bg),
  success_bg = blend( palette.green, 0.14, palette.bg),
  -- Diff
  diff_add = blend( palette.green, 0.13, palette.bg),
  diff_change = blend( palette.blue, 0.13, palette.bg),
  diff_delete = blend( palette.red, 0.13, palette.bg),
}

-- Traditional syntax groups
hi("Statement", { fg = palette.purple })
hi("Comment", { fg = palette.fg_subtle, italic = true })
hi("Conditional", { fg = palette.purple })
hi("Repeat", { fg = palette.purple })
hi("Keyword", { fg = palette.purple })
hi("Function", { fg = palette.blue })
-- hi("Type", { fg = palette.yellow })
hi("Type", { fg = palette.blue })
hi("StorageClass", { fg = palette.purple })
-- hi("Structure", { fg = palette.yellow })
hi("Structure", { fg = palette.blue })
hi("Identifier", { fg = palette.fg })
hi("Constant", { fg = palette.teal })
hi("String", { fg = palette.green })
hi("Character", { fg = palette.green })
hi("Number", { fg = palette.orange })
hi("Boolean", { fg = palette.purple })
hi("Operator", { fg = palette.fg_muted })
hi("Delimiter", { fg = palette.fg_muted })
hi("Special", { fg = palette.cyan })
hi("PreProc", { fg = palette.purple })
hi("Include", { fg = palette.purple })
hi("Macro", { fg = palette.orange })
hi("Todo", { fg = palette.yellow, bold = true, })
hi("Define", { fg = palette.purple })
hi("SpecialChar", { fg = palette.cyan })
hi("SpecialComment", { fg = palette.fg_muted, italic = true, })
hi("Underlined", { underline = true })
hi("Ignore", { fg = palette.fg_subtle })
hi("Error", { fg = palette.red, bold = true, })

-- Editor highlight groups
-- hi("Normal", { bg = "#242933", })
-- hi("Normal", { bg ="#191D24", })
hi("Normal", { bg = palette.bg, fg = palette.fg })
hi("NormalNC" , { fg = palette.fg, bg = palette.bg_sidebar, })
hi("NormalFloat" , { fg = palette.fg, bg = palette.bg_float, })
hi("FloatBorder" , { fg = palette.border, bg = palette.bg_float, })
hi("EndOfBuffer" , { fg = palette.bg_highlight, })
hi("Cursor" , { fg = palette.bg, bg = palette.fg_bright, })
hi("CursorLine" , { bg = derived.cursor_line, })
hi("CursorColumn" , { bg = derived.cursor_column, })
hi("CursorLineNr", { fg = derived.fg_line_nr_active, bold = true, })
hi("LineNr", { fg = derived.fg_line_nr, })
hi("SignColumn" , { fg = palette.fg_subtle, bg = palette.bg, })
hi("Visual" , { bg = derived.visual, })
hi("Search", { fg = palette.fg_bright, bg = derived.search, })
hi("IncSearch", { fg = palette.bg, bg = palette.orange, bold = true, })
hi("CurSearch", { fg = palette.bg, bg = palette.yellow, bold = true, })
hi("MatchParen" , { fg = palette.cyan, bold = true, underline = true, })
hi("WinSeparator" , { fg = palette.border, })
hi("VertSplit" , { fg = palette.border, })
hi("Pmenu" , { fg = palette.fg, bg = palette.bg_float, })
hi("PmenuSel" , { fg = palette.fg_bright, bg = palette.bg_highlight, bold = true, })
hi("PmenuSbar" , { bg = palette.bg_surface, })
hi("PmenuThumb" , { bg = palette.fg_subtle, })
hi("StatusLine" , { fg = palette.fg, bg = palette.bg_surface, })
hi("StatusLineNC" , { fg = palette.fg_subtle, bg = palette.bg_sidebar, })
hi("Folded" , { fg = palette.fg_muted, bg = palette.bg_surface, })
hi("FoldColumn" , { fg = palette.fg_subtle, bg = palette.bg, })
hi("TabLine" , { fg = palette.fg_muted, bg = palette.bg_sidebar, })
hi("TabLineSel" , { fg = palette.fg_bright, bg = palette.bg_surface, bold = true, })
hi("TabLineFill" , { bg = palette.bg_dark, })
hi("NonText", { fg = derived.fg_nontext, })
hi("SpecialKey", { fg = derived.fg_nontext, })
hi("Title" , { fg = palette.cyan, bold = true, })
hi("Directory" , { fg = derived.directory, bold = true, })
hi("Question" , { fg = palette.green, })
hi("MoreMsg" , { fg = palette.teal, })
hi("WarningMsg" , { fg = palette.yellow, })
hi("ErrorMsg" , { fg = palette.red, bold = true, })
hi("MsgArea", { fg = palette.fg, bg = palette.bg_dark, })
hi("ModeMsg", { fg = palette.cyan, bold = true, })
hi("MsgSeparator", { fg = palette.border, })

-- Diagnostics
hi("DiagnosticError", { fg = palette.red, underline = true, })
hi("DiagnosticWarn", { fg = palette.yellow, underline = true, })
hi("DiagnosticInfo", { fg = palette.teal, underline = true, })
hi("DiagnosticHint", { fg = palette.blue, underline = true, })
-- Diff
hi("DiffAdd", { bg = derived.diff_add, })
hi("DiffChange", { bg = derived.diff_change, })
hi("DiffDelete", { bg = derived.diff_delete, })
-- Window bars
hi("WinBar", { fg = palette.fg, bg = palette.bg_surface, })
hi("WinBarNC", { fg = palette.fg_subtle, bg = palette.bg_sidebar, })

-- Keywords
hi("@keyword",  { fg = palette.purple })
hi("@keyword.function",  { fg = palette.purple })
hi("@keyword.return",  { fg = palette.purple })
hi("@conditional",  { fg = palette.purple })
hi("@repeat",  { fg = palette.purple })
hi("@exception",  { fg = palette.purple })
hi("@comment", { fg = palette.fg_subtle, italic = true })
-- Functions
hi("@function",  { fg = palette.blue })
hi("@function.call",  { fg = palette.blue })
hi("@function.method",  { fg = palette.blue })
hi("@function.method.call",  { fg = palette.blue })
hi("@constructor",  { fg = palette.blue })
-- Types
hi("@type", { fg = palette.blue })
hi("@type.builtin", { fg = palette.teal })
hi("@type.definition", { fg = palette.blue })
hi("@attribute",  { fg = palette.orange })
hi("@namespace",  { fg = palette.blue_dark })
-- Variables
hi("@variable",  { fg = palette.fg })
hi("@variable.builtin",  { fg = palette.teal })
hi("@variable.parameter",  { fg = palette.fg_muted })
hi("@property",  { fg = palette.cyan })
hi("@field",  { fg = palette.cyan })
-- Constants
hi("@constant",  { fg = palette.teal })
hi("@constant.builtin",  { fg = palette.purple })
hi("@boolean",  { fg = palette.purple })
-- Literals
hi("@string",  { fg = palette.green })
hi("@string.documentation",  { fg = palette.fg_muted })
hi("@string.escape",  { fg = palette.orange })
hi("@character",  { fg = palette.green })
hi("@number",  { fg = palette.orange })
hi("@number.float",  { fg = palette.orange })
-- Operators and punctuation
hi("@operator",  { fg = palette.fg_muted })
hi("@punctuation.delimiter",  { fg = palette.fg_muted })
hi("@punctuation.bracket",  { fg = palette.fg_muted })
hi("@punctuation.special",  { fg = palette.cyan })
-- Tags / markup
hi("@tag",  { fg = palette.blue })
hi("@tag.attribute",  { fg = palette.teal })
hi("@tag.delimiter",  { fg = palette.fg_muted })
-- Other
hi("@label",  { fg = palette.orange })
hi("@include",  { fg = palette.purple })
hi("@text.reference",  { fg = palette.cyan })

hi("@lsp.type.class", { fg = palette.blue })
