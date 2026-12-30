-- ============================================================================
-- Eirvoss
-- A refined, cool-toned colorscheme for Neovim.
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

-- Define global highlight engine
local function hi(name, val)
  vim.api.nvim_set_hl(0, name, val)
end

local palette = {
  -- Background
  bg_dark      = "#151A22",
  bg           = "#1B2029",
  bg_sidebar   = "#202733",
  bg_surface   = "#252D39",
  bg_float     = "#303A49",
  bg_highlight = "#394455",
  border       = "#465366",
  -- Foreground
  fg_subtle    = "#7E899B",
  fg_muted     = "#AAB4C3",
  fg           = "#D8DEE9",
  fg_bright    = "#ECEFF4",

  -- Signature: Mineral Veil
  glacial      = "#789DB8",
  patina       = "#78A99A",
  lichen       = "#A2A27C",
  heather      = "#9C91BA",

  blue_bright  = "#88C0D0",
  blue         = "#81A1C1",
  blue_dim     = "#5E81AC",

  cyan_bright  = "#9FC6C5",
  cyan         = "#8FBCBB",
  cyan_dim     = "#80B3B2",

  red_bright   = "#C5727A",
  red          = "#BF616A",
  red_dim      = "#B74E58",

  orange_bright = "#D79784",
  orange        = "#D08770",
  orange_dim    = "#CB775D",

  yellow_bright = "#EFD49F",
  yellow        = "#EBCB8B",
  yellow_dim    = "#E7C173",

  green_bright  = "#B1C89D",
  green         = "#A3BE8C",
  green_dim     = "#97B67C",

  magenta_bright = "#BE9DB8",
  magenta        = "#B48EAD",
  magenta_dim    = "#A97EA1",

  pink           = "#D0879A",
}

local derived = {
  -- Editor
  cursor_line = blend( palette.fg, 0.035, palette.bg),
  cursor_column = blend( palette.fg, 0.035, palette.bg),
  selection = blend( palette.blue, 0.22, palette.bg),
  visual = blend( palette.blue_dim, 0.30, palette.bg),
  search = blend(palette.yellow, 0.24, palette.bg),
  inc_search = blend( palette.orange, 0.28, palette.bg),
  match = blend( palette.cyan, 0.18, palette.bg),
  -- Foreground
  fg_disabled = blend( palette.fg, 0.35, palette.bg),
  fg_nontext = blend( palette.fg, 0.20, palette.bg),
  fg_line_nr = blend( palette.fg, 0.30, palette.bg),
  fg_line_nr_active = blend( palette.fg, 0.65, palette.bg),
  -- Semantic backgrounds
  error_bg = blend( palette.red, 0.14, palette.bg),
  warning_bg = blend( palette.yellow, 0.14, palette.bg),
  info_bg = blend( palette.cyan, 0.14, palette.bg),
  success_bg = blend( palette.green, 0.14, palette.bg),
  -- Diff
  diff_add = blend( palette.green, 0.13, palette.bg),
  diff_change = blend( palette.blue, 0.13, palette.bg),
  diff_delete = blend( palette.red, 0.13, palette.bg),
}

-- Vim Syntax Highlights
hi("Statement", { fg = palette.heather })
hi("Conditional", { fg = palette.heather })
hi("Repeat", { fg = palette.heather })
hi("Keyword", { fg = palette.heather })
hi("StorageClass", { fg = palette.heather })
hi("Function", { fg = palette.glacial })
hi("Type", { fg = palette.glacial })
hi("Structure", { fg = palette.glacial })
hi("Identifier", { fg = palette.fg })
hi("Constant", { fg = palette.orange_dim })
hi("Number", { fg = palette.orange_dim })
hi("Boolean", { fg = palette.orange_dim })
hi("String", { fg = palette.lichen })
hi("Character", { fg = palette.lichen })
hi("Operator", { fg = palette.fg_muted })
hi("Delimiter", { fg = palette.fg_muted })
hi("Special", { fg = palette.cyan })
hi("PreProc", { fg = palette.heather })
hi("Include", { fg = palette.heather })
hi("Define", { fg = palette.heather })
hi("Macro", { fg = palette.orange_dim })
hi("SpecialChar", { fg = palette.lichen })
hi("SpecialComment", { fg = palette.fg_muted, italic = true, })

hi("Comment", { fg = palette.fg_subtle, italic = true })
hi("Todo", { fg = palette.yellow, bold = true, })
hi("Underlined", { underline = true })
hi("Ignore", { fg = palette.fg_subtle })
hi("Error", { fg = palette.red, bold = true, })

-- Editor highlight groups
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
hi("IncSearch", { bg = derived.inc_search, fg = palette.bg_dark, bold = true, })
hi("CurSearch", { fg = palette.bg, bg = palette.yellow, bold = true, })
hi("MatchParen", { bg = derived.match, fg = palette.cyan, bold = true, })
hi("WinSeparator" , { fg = palette.border, })
hi("VertSplit" , { fg = palette.border, })
hi("Pmenu" , { fg = palette.fg, bg = palette.bg_float, })
hi("PmenuSel" , { fg = palette.fg_bright, bg = derived.selection, bold = true, })
hi("PmenuExtra", { fg = derived.fg_disabled, })
hi("PmenuKind", { fg = derived.fg_disabled, })
hi("QuickFixLine", { bg = derived.selection, })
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
hi("Directory" , { fg = palette.glacial, bold = true, })
hi("Question" , { fg = palette.green, })
hi("MoreMsg" , { fg = palette.cyan, })
hi("WarningMsg" , { fg = palette.yellow, })
hi("ErrorMsg" , { fg = palette.red, bold = true, })
hi("MsgArea", { fg = palette.fg, bg = palette.bg_dark, })
hi("ModeMsg", { fg = palette.cyan, bold = true, })
hi("MsgSeparator", { fg = palette.border, })

-- Diagnostics
hi("DiagnosticError", { fg = palette.red, underline = true, })
hi("DiagnosticWarn", { fg = palette.yellow, underline = true, })
hi("DiagnosticInfo", { fg = palette.cyan, underline = true, })
hi("DiagnosticHint", { fg = palette.blue, underline = true, })
hi("DiagnosticVirtualTextError", { fg = palette.red_bright, bg = derived.error_bg, })
hi("DiagnosticVirtualTextWarn", { fg = palette.yellow_bright, bg = derived.warning_bg, })
hi("DiagnosticVirtualTextInfo", { fg = palette.cyan_bright, bg = derived.info_bg, })
hi("DiagnosticVirtualTextHint", { fg = palette.blue_bright, })
hi("DiagnosticVirtualTextOk", { fg = palette.green_bright, bg = derived.success_bg, })
hi("DiagnosticUnnecessary", { fg = derived.fg_disabled, })
-- Diff
hi("DiffAdd", { bg = derived.diff_add, })
hi("DiffChange", { bg = derived.diff_change, })
hi("DiffDelete", { bg = derived.diff_delete, })
-- Window bars
hi("WinBar", { fg = palette.fg, bg = palette.bg_surface, })
hi("WinBarNC", { fg = palette.fg_subtle, bg = palette.bg_sidebar, })

-- Syntax Highlights
-- Keywords / Control flow
hi("@keyword",                  { fg = palette.heather })
hi("@keyword.function",         { fg = palette.heather })
hi("@keyword.return",           { fg = palette.heather })
hi("@keyword.operator",         { fg = palette.heather })
hi("@keyword.conditional",      { fg = palette.heather })
hi("@keyword.repeat",           { fg = palette.heather })
hi("@keyword.exception",        { fg = palette.heather })
hi("@keyword.import",           { fg = palette.heather })

-- Functions
hi("@function",                 { fg = palette.glacial })
hi("@function.call",            { fg = palette.glacial })
hi("@function.method",          { fg = palette.glacial })
hi("@function.method.call",     { fg = palette.glacial })
hi("@function.builtin",         { fg = palette.glacial })
hi("@function.macro",           { fg = palette.glacial })

-- Types / Structures
hi("@type",                     { fg = palette.glacial })
hi("@type.builtin",             { fg = palette.glacial })
hi("@type.definition",          { fg = palette.glacial })
hi("@type.qualifier",           { fg = palette.glacial })
hi("@constructor",              { fg = palette.glacial })
hi("@attribute",                { fg = palette.patina })
hi("@namespace",                { fg = palette.glacial })
hi("@module",                   { fg = palette.glacial })

-- Variables / Identifiers
hi("@variable",                 { fg = palette.fg })
hi("@variable.builtin",         { fg = palette.fg })
hi("@variable.parameter",       { fg = palette.fg })
hi("@variable.member",          { fg = palette.fg })
hi("@variable.local",           { fg = palette.fg })
hi("@property",                 { fg = palette.fg })
hi("@field",                    { fg = palette.fg })
hi("@parameter",                { fg = palette.fg })

-- Constants / Numbers
hi("@constant",                 { fg = palette.orange_dim })
hi("@constant.builtin",         { fg = palette.orange_dim })
hi("@constant.macro",           { fg = palette.orange_dim })
hi("@boolean",                  { fg = palette.orange_dim })
hi("@number",                   { fg = palette.orange_dim })
hi("@number.float",             { fg = palette.orange_dim })

-- Strings
hi("@string",                   { fg = palette.lichen })
hi("@string.documentation",     { fg = palette.lichen })
hi("@string.escape",            { fg = palette.lichen })
hi("@string.special",           { fg = palette.lichen })
hi("@character",                { fg = palette.lichen })

-- Operators / Punctuation
hi("@operator",                 { fg = palette.fg_muted })
hi("@punctuation.delimiter",    { fg = palette.fg_muted })
hi("@punctuation.bracket",      { fg = palette.fg_muted })
hi("@punctuation.special",      { fg = palette.patina })

-- Comments
hi("@comment",                  { fg = palette.fg_subtle, italic = true })
hi("@comment.todo",             { fg = palette.yellow, bold = true })
hi("@comment.documentation",    { fg = palette.fg_subtle, italic = true })

-- Tags / Markup
hi("@tag",                      { fg = palette.patina })
hi("@tag.attribute",            { fg = palette.fg })
hi("@tag.delimiter",            { fg = palette.fg_muted })

-- Lsp Semantic Tokens
-- Types / Structures
hi("@lsp.type.class",           { fg = palette.glacial })
hi("@lsp.type.enum",            { fg = palette.glacial })
hi("@lsp.type.interface",       { fg = palette.glacial })
hi("@lsp.type.struct",          { fg = palette.glacial })
hi("@lsp.type.type",            { fg = palette.glacial })

hi("@lsp.type.function",        { fg = palette.glacial })
hi("@lsp.type.method",          { fg = palette.glacial })
hi("@lsp.type.property",        { fg = palette.fg })
hi("@lsp.type.parameter",       { fg = palette.fg })
hi("@lsp.type.variable",        { fg = palette.fg })
