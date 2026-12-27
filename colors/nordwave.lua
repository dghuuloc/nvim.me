-- Name:         nordwave
-- Website:      https://github.com/nordtheme/vim

-- Set the theme environment
vim.cmd("highlight clear")

if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "nordwave"

-----------------------------------------------------------------------------------------------
-- ColorScheme Util
--- @param name string
--- @param val vim.api.keyset.highlight
local function hi(name, val)
  -- Force links
  -- val.force = true

  -- Reset all attributes
  if val.attr == "NONE" then
    val.bold = false
    val.italic = false
    val.underline = false
    val.undercurl = false
    val.reverse = false
    val.standout = false
    val.strikethrough = false

    val.cterm = {
      bold = false,
      italic = false,
      underline = false,
      reverse = false,
      standout = false,
      strikethrough = false,
    }
  end
  -- Delete custom attribute
  val.attr = nil
  -- Make sure that `cterm` attribute is not populated from `gui`
  val.cterm = val.cterm or {} ---@type vim.api.keyset.highlight
  -- Define global highlight
  vim.api.nvim_set_hl(0, name, val)
end

local function is_none(string)
  return string == "NONE" or string == "none"
end

local function hex_to_rgb(str)
    str = string.lower(str)
    return tonumber(str:sub(2, 3), 16), tonumber(str:sub(4, 5), 16), tonumber(str:sub(6, 7), 16)
end

local function rgb_to_hex(r, g, b)
    return '#' .. string.format('%02X', r) .. string.format('%02X', g) .. string.format('%02X', b)
end

---@param foreground string foreground color
---@param background string background color
---@param alpha number Number between 0 and 1. 0 results in bg, 1 results in fg.
local function blend(foreground, background, alpha)
  if is_none(foreground) or is_none(background) then
    return "NONE"
  end

  assert(type(alpha) == "number" and alpha >= 0 and alpha <= 1,
    "alpha must be a number between 0 and 1")

  local fg = { hex_to_rgb(foreground) }
  local bg = { hex_to_rgb(background) }

  local blend_channel = function(c_fg, c_bg)
    local ret = (alpha * c_fg + ((1 - alpha) * c_bg))
    return math.floor(math.min(math.max(0, ret), 255) + 0.5)
  end

  return rgb_to_hex(
    blend_channel(fg[1], bg[1]),
    blend_channel(fg[2], bg[2]),
    blend_channel(fg[3], bg[3])
  )
end

-----------------------------------------------------------------------------------------------
-- Palette
---@class BasePalette
local nord = {
  -- Nord Core: Polar Night
  nord0_gui  = "#2E3440",
  nord1_gui  = "#3B4252",
  nord2_gui  = "#434C5E",
  nord3_gui  = "#4C566A",
  nord3_gui_ = "#616E88",
  -- Nord Core: Snow Storm
  nord4_gui  = "#D8DEE9",
  nord5_gui  = "#E5E9F0",
  nord6_gui  = "#ECEFF4",
  -- Nord Core: Frost
  nord7_gui  = "#8FBCBB",
  nord8_gui  = "#88C0D0",
  nord9_gui  = "#81A1C1",
  nord10_gui = "#5E81AC",
  -- Nord Core: Aurora
  nord11_gui = "#BF616A",
  nord12_gui = "#D08770",
  nord13_gui = "#EBCB8B",
  nord14_gui = "#A3BE8C",
  nord15_gui = "#B48EAD",
  -- Extended Neutrals
  black0 = "#191D24",
  black1 = "#1E222A",
  black2 = "#222630",
  gray0  = "#242933",
  gray5 = "#60728A",
  white0_normal      = "#BBC3D4",
  white0_reduce_blue = "#C0C8D8",
  cyan_bright = "#9FC6C5",
  cyan_dim    = "#80B3B2",
  red_bright = "#C5727A",
  red_dim    = "#B74E58",
  orange_bright = "#D79784",
  orange_dim    = "#CB775D",
  yellow_bright = "#EFD49F",
  yellow_dim    = "#E7C173",
  green_bright = "#B1C89D",
  green_dim    = "#97B67C",
  magenta_bright = "#BE9DB8",
  magenta_dim    = "#A97EA1",
  -- Terminal
  nord1_term  = 0,
  nord3_term  = 8,
  nord5_term  = 7,
  nord6_term  = 15,
  nord7_term  = 14,
  nord8_term  = 6,
  nord9_term  = 4,
  nord10_term = 12,
  nord11_term = 1,
  nord12_term = 11,
  nord13_term = 3,
  nord14_term = 2,
  nord15_term = 5,

}

local defaults = {
  bold_keywords = false,
  italic_comments = true,
  bright_border = false,
  reduced_blue = true,
  cursorline = {
    bg = nord.black0,
    bold = false,
    bold_number = true,
    theme = 'dark',
    blend = 0.85,
  },
  visual = {
    bg = nord.black0,
    bold = false,
    bold_number = true,
    theme = 'dark',
    blend = 0.85,
  },
  diff_blend = 0.2,
}

-- Derived colors and semantic color aliases.
nord.white0 = defaults.reduced_blue
    and nord.white0_reduce_blue
    or nord.white0_normal

nord.grey0 = nord.gray0
nord.grey1 = nord.nord0_gui
nord.grey2 = nord.nord1_gui
nord.grey3 = nord.nord2_gui
nord.grey4 = nord.nord3_gui
nord.grey5 = nord.gray5

nord.bg = nord.gray0
nord.bg_dark = nord.black0
nord.bg_sidebar = nord.gray0
nord.bg_statusline = nord.black0
nord.bg_fold = nord.nord1_gui

nord.bg_cursorline = blend(
  defaults.cursorline.bg,
  nord.bg,
  defaults.cursorline.blend
)

nord.bg_visual = blend(
  defaults.visual.bg,
  nord.bg,
  defaults.visual.blend
)

nord.border_fg = defaults.bright_border
    and nord.white0
    or nord.black0
nord.border_bg = nord.bg

nord.fg = nord.white0
nord.fg_bright = nord.nord4_gui
nord.fg_dark = nord.white0
nord.fg_sidebar = nord.nord1_gui
nord.fg_fold = nord.fg
nord.fg_selected = nord.fg_bright

nord.bg_float = nord.black1
nord.fg_float = nord.fg
nord.bg_float_border = nord.bg_float
nord.fg_float_border = nord.border_fg

nord.bg_popup = nord.bg_float
nord.bg_selected = nord.nord1_gui
nord.fg_popup = nord.fg
nord.bg_popup_border = nord.bg
nord.fg_popup_border = nord.border_fg

nord.diff = {
  change0 = blend(nord.nord9_gui, nord.bg, 0.05),
  change1 = blend(nord.nord8_gui, nord.bg, defaults.diff_blend),
  add = blend(nord.nord14_gui, nord.bg, defaults.diff_blend),
  delete = blend(nord.nord11_gui, nord.bg, defaults.diff_blend),
}

nord.git = {
  add = nord.nord14_gui,
  delete = nord.nord11_gui,
  change = nord.nord9_gui,
}

nord.error = nord.red_bright
nord.warn = nord.nord13_gui
nord.warning = nord.warn
nord.hint = nord.green_bright
nord.info = nord.nord8_gui

nord.comment = nord.nord3_gui_

-- Apply terminal
vim.g.terminal_color_0  = nord.nord1_gui
vim.g.terminal_color_1  = nord.nord11_gui
vim.g.terminal_color_2  = nord.nord14_gui
vim.g.terminal_color_3  = nord.nord13_gui
vim.g.terminal_color_4  = nord.nord9_gui
vim.g.terminal_color_5  = nord.nord15_gui
vim.g.terminal_color_6  = nord.nord8_gui
vim.g.terminal_color_7  = nord.nord5_gui
vim.g.terminal_color_8  = nord.nord3_gui
vim.g.terminal_color_9  = nord.nord11_gui
vim.g.terminal_color_10 = nord.nord14_gui
vim.g.terminal_color_11 = nord.nord13_gui
vim.g.terminal_color_12 = nord.nord9_gui
vim.g.terminal_color_13 = nord.nord15_gui
vim.g.terminal_color_14 = nord.nord7_gui
vim.g.terminal_color_15 = nord.nord6_gui

-- Highlight Groups
hi("Normal", {
  fg = nord.fg_dark,     -- nord.nord4_gui
  bg = nord.bg_dark,     -- nord.nord0_gui
  -- ctermfg = "NONE",   -- "NONE"
  -- ctermbg = "NONE",   -- "NONE"
})

hi("Conceal", { bg = "NONE", ctermbg = "NONE", })
hi("Cursor", { fg = nord.nord0_gui, bg = nord.nord4_gui, ctermbg = "NONE" })
hi("lCursor", { link = "Cursor" })
hi("DiffText", { fg = nord.nord8_gui, bg = nord.nord2_gui, bold = true, ctermfg = nord.nord8_term, ctermbg = nord.nord1_term, cterm = { bold = true }, })
hi("ErrorMsg", { fg = nord.nord4_gui, bg = nord.nord11_gui, ctermfg = "NONE", ctermbg = nord.nord11_term, })
hi("IncSearch", { fg = nord.nord6_gui, bg = nord.nord10_gui, ctermfg = nord.nord6_term, ctermbg = nord.nord10_term, underline = true, cterm = { underline = true }, })
hi("ModeMsg", { fg = nord.nord4_gui, })
hi("NonText", { fg = nord.nord2_gui, ctermfg = nord.nord3_term, })
hi("PmenuSbar", { fg = nord.nord4_gui, bg = nord.nord2_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("StatusLine", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("StatusLineNC", { fg = nord.nord4_gui, bg = nord.nord3_gui, ctermfg = "NONE", ctermbg = nord.nord3_term, })
hi("TabLineFill", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("TabLineSel", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })
hi("TermCursor", { fg = nord.nord0_gui, bg = nord.nord8_gui })
hi("WinBar", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("WildMenu", { fg = nord.nord8_gui, bg = nord.nord1_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord1_term, })

hi("VertSplit", { fg = nord.nord2_gui, bg = nord.nord0_gui, ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("WinSeparator", { link = "VertSplit" })
hi("WinBarNC", { link = "WinBar" })
hi("DiffTextAdd", { link = "DiffText" })
hi("EndOfBuffer", { fg = nord.nord1_gui, ctermfg = nord.nord1_term, ctermbg = "NONE", })
hi("LineNrAbove", { link = "LineNr" })
hi("LineNrBelow", { link = "LineNr" })
hi("QuickFixLine", { link = "Search" })
hi("CursorLineSign", { link = "SignColumn" })
hi("CursorLineFold", { link = "FoldColumn" })
hi("CurSearch", { link = "Search" })
hi("PmenuKind",      { link = "Pmenu" })
hi("PmenuKindSel",   { link = "PmenuSel" })
hi("PmenuMatch",     { link = "Pmenu" })
hi("PmenuMatchSel",  { link = "PmenuSel" })
hi("PmenuExtra",     { link = "Pmenu" })
hi("PmenuExtraSel",  { link = "PmenuSel" })
hi("PreInsert",      { link = "Added" })
hi("ComplMatchIns",  { link = "Added", })
hi("ComplHint",      { link = "NonText" })
hi("ComplHintMore",  { link = "MoreMsg" })
hi("Substitute",     { link = "Search" })
hi("Whitespace",     { link = "NonText" })
hi("MsgSeparator",   { link = "StatusLine" })
hi("NormalFloat",    { fg = nord.fg_float, bg = nord.black1, })
hi("FloatBorder",    { fg = nord.fg_float_border, bg = nord.bg_float_border, })
hi("FloatTitle",     { link = "Title" })
hi("FloatFooter",    { link = "Title" })

hi("FloatShadow", { bg = nord.black0, blend = 50, })
hi("FloatShadowThrough", { bg = nord.black0, blend = 80, })
hi("RedrawDebugNormal", { bg = nord.nord0_gui, })
hi("RedrawDebugClear", { bg = nord.green_dim, })
hi("RedrawDebugComposed", { bg = nord.yellow_dim, })
hi("RedrawDebugRecompose", { bg = nord.cyan_dim, })
hi("Error", {fg = nord.nord4_gui, bg = nord.nord11_gui, ctermbg = nord.nord11_term, })
hi("Todo", { fg = nord.nord13_gui, bg = "NONE", ctermfg = nord.nord13_term, ctermbg = "NONE", })

hi("String", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("Character", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("Number", { fg = nord.nord15_gui, ctermfg = nord.nord15_term, })
hi("Boolean", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Float", { fg = nord.nord15_gui, ctermfg = nord.nord15_term, })
hi("Function", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("Conditional", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Repeat", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Label", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Operator", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("Keyword", { fg = nord.nord9_gui, ctermfg = nord.nord9_term,
  bold = defaults.bold_keywords, cterm = { bold = defaults.bold_keywords },
})
hi("Exception", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Include", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Define", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Macro", { link = "Define" })
hi("PreCondit", { link = "PreProc" })
hi("StorageClass", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Structure", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Typedef", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Tag", { fg = nord.nord4_gui, })
hi("SpecialChar", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("Delimiter", { fg = nord.nord6_gui, ctermfg = nord.nord6_term, })
hi("SpecialComment", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, italic = true, cterm = { italic = true }, })
hi("Debug", { fg = nord.magenta_bright, ctermfg = nord.nord15_term, })

hi("DiagnosticError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("DiagnosticWarn", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("DiagnosticInfo", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("DiagnosticHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })
hi("DiagnosticOk", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("DiagnosticUnderlineError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, undercurl = true, cterm = { underline = true, }, })
hi("DiagnosticUnderlineWarn", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, undercurl = true, cterm = { underline = true, }, })
hi("DiagnosticUnderlineInfo", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, undercurl = true, cterm = { underline = true, }, })
hi("DiagnosticUnderlineHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, undercurl = true, cterm = { underline = true, }, })
hi("DiagnosticUnderlineOk", { sp = nord.nord14_gui, undercurl = true, cterm = { underline = true }, })
hi("DiagnosticVirtualTextError", { link = "DiagnosticError" })
hi("DiagnosticVirtualTextWarn",  { link = "DiagnosticWarn" })
hi("DiagnosticVirtualTextInfo",  { link = "DiagnosticInfo" })
hi("DiagnosticVirtualTextHint",  { link = "DiagnosticHint" })
hi("DiagnosticVirtualTextOk",    { link = "DiagnosticOk" })
hi("DiagnosticFloatingError",    { link = "DiagnosticError" })
hi("DiagnosticFloatingWarn",     { link = "DiagnosticWarn" })
hi("DiagnosticFloatingInfo",     { link = "DiagnosticInfo" })
hi("DiagnosticFloatingHint",     { link = "DiagnosticHint" })
hi("DiagnosticFloatingOk",       { link = "DiagnosticOk" })
hi("DiagnosticSignError",        { link = "DiagnosticError" })
hi("DiagnosticSignWarn",         { link = "DiagnosticWarn" })
hi("DiagnosticSignInfo",         { link = "DiagnosticInfo" })
hi("DiagnosticSignHint",         { link = "DiagnosticHint" })
hi("DiagnosticSignOk",           { link = "DiagnosticOk" })
hi("DiagnosticDeprecated", { fg = nord.gray5, strikethrough = true, })

hi("DiagnosticUnnecessary", { link = "Comment" })
hi("LspInlayHint",          { link = "NonText" })
hi("SnippetTabstop",        { link = "Visual" })
hi("SnippetTabstopActive",  { link = "SnippetTabstop" })

hi("@markup.raw",       { link = "Comment" })
hi("@markup.link",      { link = "Identifier" })
hi("@markup.heading",   { link = "Title" })
hi("@markup.link.url",  { link = "Underlined" })
hi("@markup.underline", { link = "Underlined" })
hi("@comment.todo",     { link = "Todo" })

hi("@comment",     { link = "Comment" })
hi("@punctuation", { link = "Delimiter" })

hi("@constant",          { link = "Constant" })
hi("@constant.builtin",  { link = "Special" })
hi("@constant.macro",    { link = "Define" })
hi("@string",            { link = "String" })
hi("@string.escape",     { link = "SpecialChar" })
hi("@string.special",    { link = "SpecialChar" })
hi("@character",         { link = "Character" })
hi("@character.special", { link = "SpecialChar" })
hi("@number",            { link = "Number" })
hi("@boolean",           { link = "Boolean" })
hi("@number.float",      { link = "Float" })

hi("@function",                   { link = "Function" })
hi("@function.builtin",           { link = "Special" })
hi("@function.macro",             { link = "Macro" })
hi("@function.method",            { link = "Function" })
hi("@variable.parameter",         { link = "Identifier" })
hi("@variable.parameter.builtin", { link = "Special" })
hi("@variable.member",            { link = "Identifier" })
hi("@property",                   { link = "Identifier" })
hi("@attribute",                  { link = "Macro" })
hi("@attribute.builtin",          { link = "Special" })
hi("@constructor",                { link = "Special" })

hi("@keyword.conditional", { link = "Conditional" })
hi("@keyword.repeat",      { link = "Repeat" })
hi("@keyword.type",        { link = "Structure" })
hi("@label",               { link = "Label" })
hi("@operator",            { link = "Operator" })
hi("@keyword",             { link = "Keyword" })
hi("@keyword.exception",   { link = "Exception" })

hi("@variable",          { link = "Identifier" })
hi("@type",              { link = "Type" })
hi("@type.definition",   { link = "Typedef" })
hi("@module",            { link = "Identifier" })
hi("@keyword.import",    { link = "Include" })
hi("@keyword.directive", { link = "PreProc" })
hi("@keyword.debug",     { link = "Debug" })
hi("@tag",               { link = "Tag" })
hi("@tag.builtin",       { link = "Special" })

hi("@lsp.type.class",         { link = "Structure" })
hi("@lsp.type.comment",       { link = "Comment" })
hi("@lsp.type.decorator",     { link = "Function" })
hi("@lsp.type.enum",          { link = "Structure" })
hi("@lsp.type.enumMember",    { link = "Constant" })
hi("@lsp.type.function",      { link = "Function" })
hi("@lsp.type.interface",     { link = "Structure" })
hi("@lsp.type.macro",         { link = "Macro" })
hi("@lsp.type.method",        { link = "Function" })
hi("@lsp.type.namespace",     { link = "Structure" })
hi("@lsp.type.parameter",     { link = "Identifier" })
hi("@lsp.type.property",      { link = "Identifier" })
hi("@lsp.type.struct",        { link = "Structure" })
hi("@lsp.type.type",          { link = "Type" })
hi("@lsp.type.typeParameter", { link = "Typedef" })
hi("@lsp.type.variable",      { link = "Identifier" })

hi("ColorColumn", { fg = "NONE", bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term })
hi("CursorColumn", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("CursorLine", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("CursorLineNr", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("DiffAdd", { fg = nord.green_bright, bg = nord.black1, ctermfg = nord.nord14_term, ctermbg = nord.nord1_term, })
hi("DiffChange", { fg = nord.yellow_bright, bg = nord.black1, ctermfg = nord.nord13_term, ctermbg = nord.nord1_term, })
hi("DiffDelete", { fg = nord.red_bright, bg = nord.black1, ctermfg = nord.nord11_term, ctermbg = nord.nord1_term, })
hi("Directory", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, ctermbg = "NONE", })
hi("FoldColumn", { fg = nord.nord3_gui, bg = nord.nord0_gui, ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("Folded", { fg = nord.nord3_gui, bg = nord.nord1_gui, ctermfg = nord.nord3_term, ctermbg = nord.nord1_term, bold = true, cterm = { bold = true }, })
hi("LineNr", { fg = nord.nord3_gui, bg = "NONE", ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("MatchParen", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("MoreMsg", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("Pmenu", { fg = nord.nord4_gui, bg = nord.nord2_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE" })
hi("PmenuSel", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("PmenuThumb", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = "NONE", ctermbg = nord.nord3_term, })
hi("Question", { fg = nord.nord4_gui, ctermfg = "NONE", })
hi("Search", { fg = nord.nord1_gui, bg = nord.nord8_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord8_term, attr = "NONE", })
hi("SignColumn", { fg = nord.nord1_gui, bg = nord.nord0_gui, ctermfg = nord.nord1_term, ctermbg = "NONE", })
hi("SpecialKey", { fg = nord.nord3_gui, ctermfg = nord.nord3_term, })
hi("SpellBad", { fg = nord.nord11_gui, bg = nord.nord0_gui, sp = nord.nord11_gui, undercurl = true, ctermfg = nord.nord11_term, ctermbg = "NONE", cterm = { underline = true, }, })
hi("SpellCap", { fg = nord.nord13_gui, bg = nord.nord0_gui, sp = nord.nord13_gui, undercurl = true, ctermfg = nord.nord13_term, ctermbg = "NONE", cterm = { underline = true, }, })
hi("SpellLocal", { fg = nord.nord5_gui, bg = nord.nord0_gui, sp = nord.nord5_gui, undercurl = true, ctermfg = nord.nord5_term, ctermbg = "NONE", cterm = { underline = true, }, })
hi("SpellRare", { fg = nord.nord6_gui, bg = nord.nord0_gui, sp = nord.nord6_gui, undercurl = true, ctermfg = nord.nord6_term, ctermbg = "NONE", cterm = { underline = true, }, })
hi("StatusLineTerm", { link = "StatusLine" })
hi("StatusLineTermNC", { link = "StatusLineNC" })
hi("TabLine", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("Title", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })
hi("Visual", { bg = nord.nord2_gui, ctermbg = nord.nord1_term })
hi("WarningMsg", { fg = nord.nord0_gui, bg = nord.nord13_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord13_term, })
hi("Comment", { fg = nord.comment, ctermfg = nord.nord3_term, italic = defaults.italic_comments, cterm = { italic = defaults.italic_comments }, })
hi("Constant", { fg = nord.nord4_gui, ctermfg = "NONE", })
hi("Special", { fg = nord.nord4_gui, ctermfg = "NONE", })
hi("Identifier", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })
hi("Statement", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("PreProc", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("Type", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("Underline", { underline = true, cterm = { underline = true }, })
hi("Ignore", { fg = nord.nord3_gui, ctermfg = nord.nord3_term, })
hi("Added", { fg = nord.green_bright, ctermfg = nord.nord14_term, })
hi("Changed", { fg = nord.yellow_bright, ctermfg = nord.nord13_term, })
hi("Removed", { fg = nord.red_bright, ctermfg = nord.nord11_term, })

hi("Bold", { bold = true, cterm = { bold = true }, })
hi("Italic", { italic = true, cterm = { italic = true }, })
hi("Decorator", { fg = nord.nord12_gui, ctermfg = nord.nord12_term, })
hi("Annotation", { link = "Decorator" })
hi("Variable", { link = "Identifier" })
hi("VisualNOS", { bg = nord.nord2_gui, ctermbg = nord.nord1_term })
hi("healthError", { fg = nord.nord11_gui, bg = nord.nord1_gui, ctermfg = nord.nord11_term, ctermbg = nord.nord1_term, })
hi("healthSuccess", { fg = nord.nord14_gui, bg = nord.nord1_gui, ctermfg = nord.nord14_term, ctermbg = nord.nord1_term, })
hi("healthWarning", { fg = nord.nord13_gui, bg = nord.nord1_gui, ctermfg = nord.nord13_term, ctermbg = nord.nord1_term, })
hi("TermCursorNC", { bg = nord.nord1_gui, ctermbg = nord.nord1_term, })
hi("LspCodeLens", { fg = nord.nord3_gui_, ctermfg = nord.nord3_term, })
hi("LspReferenceText", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceRead", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceWrite", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspSignatureActiveParameter", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, underline = true, cterm = { underline = true, }, })

hi("NormalNC", { link = "Normal" })
hi("CursorIM", { link = "Cursor" })
hi("MsgArea", { link = "Normal" })

hi("PmenuBorder", { link = "FloatBorder" })
hi("PmenuShadow", { link = "FloatShadow" })

hi("ToolbarButton", { link = "PmenuSel" })
hi("ToolbarLine", { link = "Normal" })

hi("Underlined", { underline = true })

hi("@comment.documentation", { link = "Comment" })
hi("@comment.error", { link = "Error" })
hi("@comment.warning", { link = "WarningMsg" })
hi("@comment.note", { link = "SpecialComment" })

hi("@string.documentation", { link = "String" })
hi("@string.regexp", { link = "SpecialChar" })
hi("@string.special.symbol", { link = "Special" })
hi("@string.special.path", { link = "String" })
hi("@string.special.url", { link = "Underlined" })

hi("@variable.builtin", { link = "Special" })

hi("@function.call", { link = "Function" })
hi("@function.method.call", { link = "Function" })

hi("@type.builtin", { link = "Type" })

hi("@keyword.coroutine", { link = "Keyword" })
hi("@keyword.function", { link = "Keyword" })
hi("@keyword.operator", { link = "Operator" })
hi("@keyword.modifier", { link = "Keyword" })
hi("@keyword.return", { link = "Keyword" })
hi("@keyword.conditional.ternary", { link = "Conditional" })

hi("@punctuation.delimiter", { link = "Delimiter" })
hi("@punctuation.bracket", { link = "Delimiter" })
hi("@punctuation.special", { link = "Special" })

hi("@markup.strong", { bold = true })
hi("@markup.italic", { italic = true })
hi("@markup.strikethrough", { strikethrough = true })
hi("@markup.quote", { link = "Comment" })
hi("@markup.math", { link = "Special" })
hi("@markup.list", { link = "Delimiter" })
hi("@markup.raw.block", { link = "String" })

hi("@diff.plus", { link = "Added" })
hi("@diff.minus", { link = "Removed" })
hi("@diff.delta", { link = "Changed" })

hi("@injection.content", { link = "Normal" })
hi("@injection.language", { link = "Type" })

hi("@lsp.type.keyword", { link = "Keyword" })
hi("@lsp.type.number", { link = "Number" })
hi("@lsp.type.operator", { link = "Operator" })
hi("@lsp.type.string", { link = "String" })
hi("@lsp.type.modifier", { link = "StorageClass" })
hi("@lsp.type.event", { link = "Special" })
hi("@lsp.type.regexp", { link = "SpecialChar" })

-- Python
-- treesitter
hi("@keyword.type.python", { fg = nord.nord15_gui, ctermfg = nord.nord15_term,
  bold = defaults.bold_keywords, cterm = { bold = defaults.bold_keywords },
})
hi("@keyword.function.python", { link = "@keyword.type.python" })
hi("@keyword.conditional.python", { link = "@keyword.type.python" })
hi("@keyword.return.python", { link = "@keyword.type.python" })
hi("@keyword.exception.python", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("@number.python", { fg = nord.nord12_gui, ctermfg = nord.nord12_term, })
hi("@variable.python", { })

hi("@variable.parameter.python", {})
hi("@variable.builtin.python", {})

-- pyright / basedpyright / pylsp
hi("@lsp.type.decorator.python", { link = "Decorator" })

-- vim syntax fallback (no treesitter / no lsp)
-- ['pythonBuiltin']
-- ['pythonClass']
-- ['pythonConditional']
-- ['pythonDecorator']
-- ['pythonDecoratorName']
-- ['pythonEscape']
-- ['pythonException']
-- ['pythonExceptions'
-- ['pythonFunction']
-- ['pythonImport']
-- ['pythonInclude']
-- ['pythonNumber']
-- ['pythonOperator']
-- ['pythonRepeat']
-- ['pythonStatement']
-- ['pythonString']
-- ['pythonStrFormat']
-- ['pythonStrFormatting']
-- ['pythonStrInterpRegion']
-- ['pythonTodo']
