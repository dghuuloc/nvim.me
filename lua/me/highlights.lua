-- ============================================================================
-- Eirvoss
-- A refined, cool-toned colorscheme for Neovim.
-- ============================================================================

local c = require("util.color")

-- Check whether a color is NONE.
local function is_none(color)
  return type(color) == "string"
    and color:upper() == "NONE"
end

-- Generate an sRGB HEX color from OKLCH.
-- Applies gamut mapping when required.
local function oklch(spec)
  return c.generate_oklch(spec).hex
end

-- Blend foreground over background in linear sRGB.
--
-- Keeps the existing blend(foreground, alpha, background) interface
-- so the derived palette does not need to be rewritten.
local function blend(foreground, alpha, background)
  if is_none(foreground) or is_none(background) then
    return "NONE"
  end

  if type(alpha) == "string" then
    assert(alpha:match("^%x%x$"), "alpha must be a HEX byte (00-FF)")
    alpha = tonumber(alpha, 16) / 255
  end

  assert(
    type(alpha) == "number"
      and alpha == alpha
      and alpha >= 0
      and alpha <= 1,
    "alpha must be a number between 0 and 1"
  )

  return c.hex(c.blend(foreground, background, alpha))
end

-- Define global highlight engine.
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

  -- Chromatic Base
  -- red     = "#D78D92",
  -- orange  = "#CF976A",
  -- yellow  = "#ADA864",
  -- green   = "#7BB587",
  -- cyan    = "#57B6B6",
  -- blue    = "#6EACD7",
  -- violet  = "#9E9DDB",
  -- magenta = "#C590C0",

  red	    = "#DC7F87",
  orange	= "#DA9B6A",
  yellow	= "#D1BD79",
  green	  = "#88BF7C",
  cyan	  = "#50C5BE",
  blue	  = "#5CB9EC",
  violet	= "#A1A7EC",
  magenta	= "#C88EC3",

}

-- Signature colors: Mineral Veil
palette.glacial = oklch({ L = 0.6780, C = 0.0570, h = 241.0 })
palette.patina = oklch({ L = 0.6960, C = 0.0570, h = 174.0, })
palette.lichen = oklch({ L = 0.7020, C = 0.0530, h = 108.0, })
palette.heather = oklch({ L = 0.6797, C = 0.0610, h = 298.0, })

palette.red_bright = oklch({ L = 0.645478440, C = 0.104875322, h = 14.245856146, })
palette.red_dim = oklch({ L = 0.562184279, C = 0.136251673, h = 16.792837499, })
palette.orange_bright = oklch({ L = 0.734060538, C = 0.082365922, h = 37.222166518, })
palette.orange_dim = oklch({ L = 0.655179711, C = 0.112424987, h = 37.970706080, })
palette.yellow_bright = oklch({ L = 0.879879242, C = 0.074858073, h = 83.940125882, })
palette.yellow_dim = oklch({ L = 0.827574172, C = 0.106167717, h = 84.169466116, })
palette.green_bright = oklch({ L = 0.804147213, C = 0.063914729, h = 130.674088984, })
palette.green_dim = oklch({ L = 0.738403524, C = 0.086945525, h = 131.113192577, })
palette.magenta_bright = oklch({ L = 0.734098740, C = 0.053603052, h = 332.346961160, })
palette.magenta_dim = oklch({ L = 0.646473376, C = 0.071727083, h = 333.004731000, })
palette.cyan_bright = oklch({ L = 0.798126506, C = 0.041468921, h = 194.413920925, })
palette.cyan_dim = oklch({ L = 0.730702625, C = 0.053743403, h = 194.506203136, })
palette.blue_bright = oklch({L = 0.774643222098, C = 0.062248631023, h = 217.469016666673, })
palette.blue_dim = oklch({L = 0.594359321197, C = 0.077246154812, h = 254.027773660871, })

-- local result = c.optimize_oklch("#B48F86")
--
-- print(("\n%s"):format(name))
-- print("HEX:", result.hex)
-- print("Distance:", result.distance)
-- print("Exact:", result.exact)
--
-- print(string.format(
--   "L = %.12f, C = %.12f, h = %.12f",
--   result.L,
--   result.C,
--   result.h
-- ))


local derived = {
  -- Editor
  cursor_line = blend( palette.fg, 0.035, palette.bg),
  cursor_column = blend( palette.fg, 0.035, palette.bg),
  selection = blend( palette.blue, 0.22, palette.bg),
  -- keyword = oklch({ L = 0.682069208230, C = 0.047033781464, h = 33.984354113419 }),
  keyword = oklch({ L = 0.682069208230, C = 0.057033781464, h = 34.984354113419 }),
  -- keyword = oklch({ L = 0.680, C = 0.065, h = 35.0 }),
  number = oklch({ L = 0.665, C = 0.030, h = 40.0 }),

  -- visual = blend( palette.blue_dim, 0.30, palette.bg),
  visual = blend( palette.blue, 0.30, palette.bg),
  search = blend(palette.yellow, 0.24, palette.bg),
  inc_search = blend( palette.orange, 0.28, palette.bg),
  match = blend( palette.cyan, 0.18, palette.bg),

  -- Foreground
  fg_disabled = blend( palette.fg, 0.35, palette.bg),
  fg_nontext = blend( palette.fg, 0.20, palette.bg),
  fg_line_nr = blend( palette.fg, 0.30, palette.bg),
  fg_line_nr_active = blend( palette.fg, 0.65, palette.bg),

  -- Semantic backgrounds
  error_bg = blend( palette.red, 0.12, palette.bg),
  warning_bg = blend( palette.yellow, 0.12, palette.bg),
  info_bg = blend( palette.cyan, 0.12, palette.bg),
  hint_bg = blend(palette.blue, 0.12, palette.bg),
  success_bg = blend( palette.green, 0.12, palette.bg),

  -- Diff
  diff_add = blend( palette.green, 0.13, palette.bg),
  diff_change = blend( palette.blue, 0.13, palette.bg),
  diff_delete = blend( palette.red, 0.13, palette.bg),
}

-- Vim Syntax Highlights
hi("Keyword",                           { fg = derived.keyword })
hi("Statement",                         { fg = derived.keyword })
hi("Conditional",                       { fg = derived.keyword })
hi("Repeat",                            { fg = derived.keyword })
hi("StorageClass",                      { fg = derived.keyword })

hi("Function",                          { fg = palette.glacial })
hi("Type",                              { fg = palette.glacial })
hi("Structure",                         { fg = palette.glacial })

hi("Identifier",                        { fg = palette.fg })

hi("Constant",                          { fg = palette.orange })
hi("Number",                            { fg = palette.orange })
hi("Boolean",                           { fg = palette.orange })

hi("String",                            { fg = palette.lichen })
hi("Character",                         { fg = palette.lichen })
hi("SpecialChar",                       { fg = palette.patina })

hi("Operator",                          { fg = palette.fg_muted })
hi("Delimiter",                         { fg = palette.fg_subtle })

hi("Special",                           { fg = palette.patina })
hi("PreProc",                           { fg = palette.heather })
hi("Include",                           { fg = palette.heather })
hi("Define",                            { fg = palette.heather })
hi("Macro",                             { fg = palette.heather })

hi("SpecialComment",                    { fg = palette.fg_muted, italic = true, })
hi("Comment",                           { fg = palette.fg_subtle, italic = true })

hi("Todo",                              { fg = palette.yellow, bold = true, })
hi("Underlined",                        { underline = true })
hi("Ignore",                            { fg = palette.fg_subtle })
hi("Error",                             { fg = palette.red, bold = true, })

-- Editor highlight groups
hi("Normal",                            { bg = palette.bg, fg = palette.fg })
hi("NormalNC" ,                         { bg = palette.bg_sidebar, fg = palette.fg })
hi("NormalFloat" ,                      { bg = palette.bg, fg = palette.fg })
hi("FloatBorder" ,                      { fg = palette.border, bg = palette.bg_float, })
hi("EndOfBuffer" ,                      { fg = palette.bg_highlight, })
hi("Cursor" ,                           { fg = palette.bg, bg = palette.fg_bright, })
hi("CursorLine" ,                       { bg = derived.cursor_line, })
hi("CursorColumn" ,                     { bg = derived.cursor_column, })
hi("CursorLineNr",                      { fg = derived.fg_line_nr_active, bold = true, })
hi("LineNr",                            { fg = derived.fg_line_nr, })
hi("SignColumn" ,                       { fg = palette.fg_subtle, bg = palette.bg, })
hi("Visual" ,                           { bg = derived.visual, })
hi("Search",                            { fg = palette.fg_bright, bg = derived.search, })
hi("IncSearch",                         { bg = derived.inc_search, fg = palette.bg_dark, bold = true, })
hi("CurSearch",                         { fg = palette.bg, bg = palette.yellow, bold = true, })
hi("MatchParen",                        { bg = derived.match, fg = palette.cyan, bold = true, })
hi("WinSeparator" ,                     { fg = palette.border, })
hi("VertSplit" ,                        { fg = palette.border, })
hi("Pmenu" ,                            { fg = palette.fg, bg = palette.bg_float, })
hi("PmenuSel" ,                         { fg = palette.fg_bright, bg = derived.selection, bold = true, })
hi("PmenuExtra",                        { fg = derived.fg_disabled, })
hi("PmenuKind",                         { fg = derived.fg_disabled, })
hi("QuickFixLine",                      { bg = derived.selection, })
hi("PmenuSbar" ,                        { bg = palette.bg_surface, })
hi("PmenuThumb" ,                       { bg = palette.fg_subtle, })
hi("StatusLine" ,                       { fg = palette.fg, bg = palette.bg_surface, })
hi("StatusLineNC" ,                     { fg = palette.fg_subtle, bg = palette.bg_sidebar, })
hi("Folded" ,                           { fg = palette.fg_muted, bg = palette.bg_surface, })
hi("FoldColumn" ,                       { fg = palette.fg_subtle, bg = palette.bg, })
hi("TabLine" ,                          { fg = palette.fg_muted, bg = palette.bg_sidebar, })
hi("TabLineSel" ,                       { fg = palette.fg_bright, bg = palette.bg_surface, bold = true, })
hi("TabLineFill" ,                      { bg = palette.bg_dark, })
hi("NonText",                           { fg = derived.fg_nontext, })
hi("SpecialKey",                        { fg = derived.fg_nontext, })
hi("Title" ,                            { fg = palette.cyan, bold = true, })
hi("Directory" ,                        { fg = palette.glacial, bold = true, })
hi("Question" ,                         { fg = palette.green, })
hi("MoreMsg" ,                          { fg = palette.cyan, })
hi("WarningMsg" ,                       { fg = palette.yellow, })
hi("ErrorMsg" ,                         { fg = palette.red, bold = true, })
hi("MsgArea",                           { fg = palette.fg, bg = palette.bg_dark, })
hi("ModeMsg",                           { fg = palette.cyan, bold = true, })
hi("MsgSeparator",                      { fg = palette.border, })
hi("ColorColumn",                       { bg = palette.bg_surface })
hi("Conceal",                           { fg = palette.fg_subtle })
hi("Whitespace",                        { fg = derived.fg_nontext })
hi("CursorIM",                          { fg = palette.bg, bg = palette.fg_bright })
hi("FloatTitle",                        { fg = palette.glacial, bg = palette.bg_float, bold = true, })
hi("FloatFooter",                       { fg = palette.fg_subtle, bg = palette.bg_float, })
hi("SpellBad",                          { sp = palette.red, undercurl = true, })
hi("SpellCap",                          { sp = palette.yellow, undercurl = true, })
hi("SpellLocal",                        { sp = palette.cyan, undercurl = true, })
hi("SpellRare",                         { sp = palette.violet, undercurl = true, })
hi("DiffAdd",                           { bg = derived.diff_add, })
hi("DiffChange",                        { bg = derived.diff_change, })
hi("DiffDelete",                        { bg = derived.diff_delete, })
hi("WinBar",                            { fg = palette.fg, bg = palette.bg_surface, })
hi("WinBarNC",                          { fg = palette.fg_subtle, bg = palette.bg_sidebar, })

-- Diagnostics
-- Severity
hi("DiagnosticError",                   { fg = palette.red, underline = true, })
hi("DiagnosticWarn",                    { fg = palette.yellow, underline = true, })
hi("DiagnosticInfo",                    { fg = palette.cyan, underline = true, })
hi("DiagnosticHint",                    { fg = palette.blue, underline = true, })
hi("DiagnosticOk",                      { fg = palette.green, })

-- Signs
hi("DiagnosticSignError",               { fg = palette.red })
hi("DiagnosticSignWarn",                { fg = palette.yellow })
hi("DiagnosticSignInfo",                { fg = palette.cyan })
hi("DiagnosticSignHint",                { fg = palette.blue })
hi("DiagnosticSignOk",                  { fg = palette.green })

-- Virtual Text
hi("DiagnosticVirtualTextError",        { fg = palette.red_bright, bg = derived.error_bg, })
hi("DiagnosticVirtualTextWarn",         { fg = palette.yellow_bright, bg = derived.warning_bg, })
hi("DiagnosticVirtualTextInfo",         { fg = palette.cyan_bright, bg = derived.info_bg, })
hi("DiagnosticVirtualTextHint",         { fg = palette.blue_bright, bg = derived.hint_bg, })
hi("DiagnosticVirtualTextOk",           { fg = palette.green_bright, bg = derived.success_bg, })

-- Floating Diagnostics
hi("DiagnosticFloatingError",           { fg = palette.red })
hi("DiagnosticFloatingWarn",            { fg = palette.yellow })
hi("DiagnosticFloatingInfo",            { fg = palette.cyan })
hi("DiagnosticFloatingHint",            { fg = palette.blue })
hi("DiagnosticFloatingOk",              { fg = palette.green })

-- Underlines
hi("DiagnosticUnderlineError",          { sp = palette.red, undercurl = true, })
hi("DiagnosticUnderlineWarn",           { sp = palette.yellow, undercurl = true, })
hi("DiagnosticUnderlineInfo",           { sp = palette.cyan, undercurl = true, })
hi("DiagnosticUnderlineHint",           { sp = palette.blue, undercurl = true, })
hi("DiagnosticUnderlineOk",             { sp = palette.green, undercurl = true, })

-- Other
hi("DiagnosticUnnecessary",             { fg = derived.fg_disabled, })
hi("DiagnosticDeprecated",              { strikethrough = true, })

-- Treesitter
-- Keywords / Control flow
hi("@keyword",                          { link = "Keyword" })
hi("@keyword.function",                 { link = "Keyword" })
hi("@keyword.return",                   { link = "Keyword" })
hi("@keyword.operator",                 { link = "Keyword" })
hi("@keyword.conditional",              { link = "Keyword" })
hi("@keyword.conditional.ternary",      { link = "Keyword" })
hi("@keyword.storage",                  { link = "Keyword" })
hi("@keyword.repeat",                   { link = "Keyword" })
hi("@keyword.exception",                { link = "Keyword" })
hi("@keyword.import",                   { link = "Keyword" })

-- Functions
hi("@function",                         { fg = palette.glacial })
hi("@function.call",                    { fg = palette.glacial })
hi("@function.method",                  { fg = palette.glacial })
hi("@function.method.call",             { fg = palette.glacial })
hi("@function.builtin",                 { fg = palette.glacial })
hi("@function.macro",                   { fg = palette.glacial })

-- Types and Structures
hi("@type",                             { fg = palette.glacial })
hi("@type.builtin",                     { fg = palette.glacial })
hi("@type.definition",                  { fg = palette.glacial })
hi("@type.qualifier",                   { fg = palette.heather })
hi("@constructor",                      { fg = palette.glacial })
hi("@namespace",                        { fg = palette.glacial })
hi("@module",                           { fg = palette.glacial })
hi("@label",                            {})

-- Variables and Properties
hi("@variable",                         { fg = palette.fg })
hi("@parameter",                        { fg = palette.fg })
hi("@property",                         { fg = palette.fg })
hi("@field",                            { fg = palette.fg })
hi("@variable.builtin",                 { fg = palette.fg })
hi("@variable.parameter",               { fg = palette.fg })
hi("@variable.parameter.builtin",       { fg = palette.fg })
hi("@variable.member",                  { fg = palette.fg })
hi("@variable.local",                   { fg = palette.fg })

-- Constants and Numbers
hi("@constant",                         { fg = palette.fg })
hi("@constant.builtin",                 { fg = derived.number })
hi("@constant.macro",                   { fg = palette.orange })
hi("@boolean",                          { fg = derived.number })
hi("@number",                           { fg = derived.number })
hi("@number.float",                     { fg = derived.number })

-- Strings
hi("@string",                           { fg = palette.lichen })
hi("@string.documentation",             { fg = palette.lichen })
hi("@string.escape",                    { fg = palette.patina })
hi("@string.regex",                     { fg = palette.patina })
hi("@string.special",                   { fg = palette.patina })
hi("@string.special.url",               { fg = palette.glacial, underline = true, })

hi("@character",                        { fg = palette.lichen })
hi("@character.special",                { fg = palette.patina })

-- Operators and Punctuation
hi("@operator",                         { fg = palette.fg_muted })
hi("@punctuation.delimiter",            { fg = palette.fg_subtle })
hi("@punctuation.bracket",              { fg = palette.fg_muted })
hi("@punctuation.special",              { fg = palette.patina })

-- Comments
hi("@comment",                          { fg = palette.fg_subtle, italic = true, })
hi("@comment.documentation",            { fg = palette.fg_subtle, italic = true, })
hi("@comment.todo",                     { fg = palette.yellow, bold = true, })
hi("@comment.error",                    { })
hi("@comment.warning",                  { })
hi("@comment.note",                     { })

-- Attributes and Tags
hi("@attribute",                        { fg = palette.patina })
hi("@tag",                              { fg = palette.patina })
hi("@tag.builtin",                      { fg = palette.patina })
hi("@tag.attribute",                    { fg = palette.fg_muted })
hi("@tag.delimiter",                    { fg = palette.fg_subtle })

-- Markup
hi("@markup",                           { fg = palette.fg })
hi("@markup.heading",                   { fg = palette.glacial, bold = true })
hi("@markup.heading.1",                 { fg = palette.glacial, bold = true })
hi("@markup.heading.2",                 { fg = palette.patina, bold = true })
hi("@markup.heading.3",                 { fg = palette.fg_bright, bold = true })
hi("@markup.strong",                    { fg = palette.fg_bright, bold = true, })
hi("@markup.italic",                    { fg = palette.fg, italic = true, })
hi("@markup.strikethrough",             { fg = palette.fg_subtle, strikethrough = true, })
hi("@markup.underline",                 { underline = true })
hi("@markup.link",                      { fg = palette.glacial, underline = true, })
hi("@markup.link.url",                  { fg = palette.patina, underline = true, })
hi("@markup.raw",                       { fg = palette.lichen })
hi("@markup.raw.block",                 { fg = palette.lichen })
hi("@markup.quote",                     { fg = palette.fg_muted, italic = true, })
hi("@markup.list",                      { fg = palette.patina })

-- Diff
hi("@diff.plus",                        { fg = palette.green })
hi("@diff.minus",                       { fg = palette.red })
hi("@diff.delta",                       { fg = palette.blue })

-- Lsp Semantic Tokens
-- Types
hi("@lsp.type.function",                              { }) -- fg = palette.glacial
-- hi("@lsp.type.class",                                 { fg = palette.glacial })
-- hi("@lsp.type.struct",                                { fg = palette.glacial })
-- hi("@lsp.type.type",                                  { fg = palette.glacial })
-- hi("@lsp.type.typeParameter",                         { fg = palette.glacial })
hi("@lsp.type.boolean",                               { link = "@boolean" })
hi("@lsp.type.builtinType",                           { link = "@type.builtin" })
hi("@lsp.type.comment",                               { link = "@comment" })
hi("@lsp.type.enum",                                  { link = "@type" })
hi("@lsp.type.enumMember",                            { link = "@constant" })
hi("@lsp.type.escapeSequence",                        { link = "@string.escape" })
hi("@lsp.type.formatSpecifier",                       { link = "@punctuation.special" })
-- hi("@lsp.type.interface", { fg = spec.syntax.builtin3 }),
hi("@lsp.type.keyword",                               { link = "@keyword" })
hi("@lsp.type.namespace",                             { link = "@module" })
hi("@lsp.type.number",                                { link = "@number" })
hi("@lsp.type.operator",                              { link = "@operator" })
hi("@lsp.type.parameter",                             { link = "@parameter" })
hi("@lsp.type.property",                              { link = "@property" })
hi("@lsp.type.selfKeyword",                           { link = "@variable.builtin" })
hi("@lsp.type.typeAlias",                             { link = "@type.definition" })
hi("@lsp.type.unresolvedReference",                   { link = "@error" })
hi("@lsp.type.variable",                              {}) -- use treesitter styles for regular variables
hi("@lsp.typemod.class.defaultLibrary",               { link = "@type.builtin" })
hi("@lsp.typemod.enum.defaultLibrary",                { link = "@type.builtin" })
hi("@lsp.typemod.enumMember.defaultLibrary",          { link = "@constant.builtin" })
hi("@lsp.typemod.function.defaultLibrary",            { link = "@function.builtin" })
-- hi("@lsp.typemod.keyword.async",                      { link = "@keyword.coroutine" })
hi("@lsp.typemod.macro.defaultLibrary",               { link = "@function.builtin" })
hi("@lsp.typemod.method.defaultLibrary",              { link = "@function.builtin" })
hi("@lsp.typemod.operator.injected",                  { link = "@operator" })
hi("@lsp.typemod.string.injected",                    { link = "@string" })
hi("@lsp.typemod.type.defaultLibrary",                { link = "@type.builtin" })
hi("@lsp.typemod.variable.defaultLibrary",            {}) -- { link = "@variable.builtin" }
hi("@lsp.typemod.variable.injected",                  { link = "@variable" })
hi("@lsp.typemod.variable.globalScope",               { link = "Macro" })
hi("@lsp.mod.defaultLibrary",                         {})

-- Modifiers
hi("@lsp.mod.deprecated",                             { strikethrough = true, })
hi("@lsp.typemod.variable.readonly",                  { italic = true, })
hi("@lsp.typemod.property.readonly",                  { italic = true, })
hi("@lsp.typemod.class.abstract",                     { italic = true, })

