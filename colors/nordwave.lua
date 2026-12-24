-- Name:         nord
-- Website:      https://github.com/nordtheme/vim

if vim.fn.has("nvim") ~= 1 then
  error("nord.lua requires Neovim")
end

-- ---------------------------------------------------------------------------
-- Initialization
-- ---------------------------------------------------------------------------
-- Set the theme environment
vim.cmd("highlight clear")

if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "nordwave"

-- ---------------------------------------------------------------------------
-- Color Utilities
-- ---------------------------------------------------------------------------
local function hex_to_rgb(hex)
  hex = hex:gsub("#", "")

  return {
    tonumber(hex:sub(1, 2), 16),
    tonumber(hex:sub(3, 4), 16),
    tonumber(hex:sub(5, 6), 16),
  }
end

local function blend_color(foreground, background, alpha)
  local fg = hex_to_rgb(foreground)
  local bg = hex_to_rgb(background)

  local function blend_channel(i)
    local value = alpha * fg[i] + (1 - alpha) * bg[i]
    return math.floor(math.min(math.max(value, 0), 255) + 0.5)
  end

  return string.format(
    "#%02X%02X%02X",
    blend_channel(1),
    blend_channel(2),
    blend_channel(3)
  )
end

local function is_enabled(value, default)
  if value == nil then
    value = default
  end

  return value == true or value == 1
end

local italic_default =
  vim.fn.has("gui_running") == 1 or vim.env.TERM_ITALICS == "true"

local config = {
  -- General
  contrast = is_enabled(vim.g.nord_contrast, false),
  cursorline_transparent = is_enabled(vim.g.nord_cursorline_transparent, false),

  -- Editor
  cursor_line_number_background =
    is_enabled(vim.g.nord_cursor_line_number_background, true),

  uniform_status_lines =
    is_enabled(vim.g.nord_uniform_status_lines, true),

  bold_vertical_split_line =
    is_enabled(vim.g.nord_bold_vertical_split_line, false),

  -- Attributes
  bold = is_enabled(vim.g.nord_bold, true),
  italic = is_enabled(vim.g.nord_italic, italic_default),
  underline = is_enabled(vim.g.nord_underline, true),

  -- Syntax
  italicize_comments =
    is_enabled(vim.g.nord_italicize_comments, false),

  -- Diff
  uniform_diff_background =
    is_enabled(vim.g.nord_uniform_diff_background, true),
}

-- ---------------------------------------------------------------------------
-- Palette
-- ---------------------------------------------------------------------------
---@class BasePalette
local nord = {
  -- -------------------------------------------------------------------------
  -- Nord Core: Polar Night
  -- -------------------------------------------------------------------------
  nord0_gui  = "#2E3440",
  nord1_gui  = "#3B4252",
  nord2_gui  = "#434C5E",
  nord3_gui  = "#4C566A",

  nord3_gui_ = "#616E88",

  -- -------------------------------------------------------------------------
  -- Nord Core: Snow Storm
  -- -------------------------------------------------------------------------
  nord4_gui  = "#D8DEE9",
  nord5_gui  = "#E5E9F0",
  nord6_gui  = "#ECEFF4",

  -- -------------------------------------------------------------------------
  -- Nord Core: Frost
  -- -------------------------------------------------------------------------
  nord7_gui  = "#8FBCBB",
  nord8_gui  = "#88C0D0",
  nord9_gui  = "#81A1C1",
  nord10_gui = "#5E81AC",

  -- -------------------------------------------------------------------------
  -- Nord Core: Aurora
  -- -------------------------------------------------------------------------
  nord11_gui = "#BF616A",
  nord12_gui = "#D08770",
  nord13_gui = "#EBCB8B",
  nord14_gui = "#A3BE8C",
  nord15_gui = "#B48EAD",

  -- -------------------------------------------------------------------------
  -- Extended Neutrals
  -- -------------------------------------------------------------------------
  -- Extended dark backgrounds
  black0 = "#191D24",
  black1 = "#1E222A",
  black2 = "#222630",
  gray0  = "#242933",

  -- Extended light blue/gray
  gray5 = "#60728A",

  -- Extended foreground
  white0_normal      = "#BBC3D4",
  white0_reduce_blue = "#C0C8D8",

  -- Aurora extended variants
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

  -- -------------------------------------------------------------------------
  -- Terminal
  -- -------------------------------------------------------------------------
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

-- Blend Colors
local blend = {
  red       = blend_color(nord.nord11_gui, nord.nord0_gui, 0.1),
  yellow    = blend_color(nord.nord13_gui, nord.nord0_gui, 0.1),
  green     = blend_color(nord.nord14_gui, nord.nord0_gui, 0.1),
  turquoise = blend_color(nord.nord8_gui, nord.nord0_gui, 0.1),
  blue      = blend_color(nord.nord10_gui, nord.nord0_gui, 0.2),
  bluec1    = blend_color(nord.nord10_gui, nord.nord0_gui, 0.3),
  comment   = blend_color(nord.nord3_gui_, nord.nord0_gui, 0.9),
  float     = blend_color(nord.nord1_gui, nord.nord0_gui, 0.7),
}

local special = {
  sea = '#8EBDBC',
  light_blue = '#7AA1BE',
  none = "NONE",
}

-- ---------------------------------------------------------------------------
-- Derived Colors
-- ---------------------------------------------------------------------------
-- Enable contrast sidebars, floating windows and popup menus.
if config.contrast then
  nord.sidebar = nord.nord1_gui
  nord.float = nord.nord1_gui
else
  nord.sidebar = nord.nord0_gui
  nord.float = nord.nord0_gui
end

local group = vim.api.nvim_create_augroup("nord", {
  clear = true,
})

vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    if vim.g.colors_name ~= "nord" then
      vim.api.nvim_del_augroup_by_id(group)
    end
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = group,
  command = "setlocal winhighlight=Normal:NormalFloat,SignColumn:NormalFloat",
})

-- CursorLine background.
if config.cursorline_transparent then
  nord.cursorlinefg = nord.nord0_gui
else
  nord.cursorlinefg = nord.nord1_gui
end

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

--- @param name string
--- @param val vim.api.keyset.highlight
local function hi(name, val)
  -- Force links
  val.force = true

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

-- ---------------------------------------------------------------------------
-- Theme
-- ---------------------------------------------------------------------------
-- Attributes
if config.bold then
  hi("Bold", { bold = true, cterm = { bold = true }, })
end

if config.italic then
  hi("Italic", { italic = true, cterm = { italic = true }, })
end

hi("Underline", { underline = config.underline, cterm = { underline = config.underline }, })

--- Editor
hi("Normal", { fg = nord.nord4_gui, bg = nord.nord0_gui, ctermfg = "NONE", ctermbg = "NONE", })
hi("NormalFloat", {  fg = nord.nord4_gui, bg = nord.float, })
hi("FloatBorder", { fg = nord.nord4_gui, bg = nord.float, })
hi("ColorColumn", { fg = "NONE", bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term })
hi("Cursor", { fg = nord.nord0_gui, bg = nord.nord4_gui, ctermbg = "NONE" })
hi("Title", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })
hi("CursorLine", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("Error", {fg = nord.nord4_gui, bg = nord.nord11_gui, ctermbg = nord.nord11_term, })
hi("LineNr", { fg = nord.nord3_gui, bg = "NONE", ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("MatchParen", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("NonText", { fg = nord.nord2_gui, ctermfg = nord.nord3_term, })
hi("Pmenu", { fg = nord.nord4_gui, bg = nord.nord2_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE" })
hi("PmenuSbar", { fg = nord.nord4_gui, bg = nord.nord2_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("PmenuSel", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("PmenuThumb", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = "NONE", ctermbg = nord.nord3_term, })
hi("SpecialKey", { fg = nord.nord3_gui, ctermfg = nord.nord3_term, })

-- Spell
hi("SpellBad", { fg = nord.nord11_gui, bg = nord.nord0_gui, sp = nord.nord11_gui, undercurl = true, ctermfg = nord.nord11_term, ctermbg = "NONE", cterm = { underline = config.underline, }, })
hi("SpellCap", { fg = nord.nord13_gui, bg = nord.nord0_gui, sp = nord.nord13_gui, undercurl = true, ctermfg = nord.nord13_term, ctermbg = "NONE", cterm = { underline = config.underline, }, })
hi("SpellLocal", { fg = nord.nord5_gui, bg = nord.nord0_gui, sp = nord.nord5_gui, undercurl = true, ctermfg = nord.nord5_term, ctermbg = "NONE", cterm = { underline = config.underline, }, })
hi("SpellRare", { fg = nord.nord6_gui, bg = nord.nord0_gui, sp = nord.nord6_gui, undercurl = true, ctermfg = nord.nord6_term, ctermbg = "NONE", cterm = { underline = config.underline, }, })

-- Visual
hi("Visual", { bg = nord.nord2_gui, ctermbg = nord.nord1_term })
hi("VisualNOS", { bg = nord.nord2_gui, ctermbg = nord.nord1_term })

-- Neovim Support
hi("healthError", { fg = nord.nord11_gui, bg = nord.nord1_gui, ctermfg = nord.nord11_term, ctermbg = nord.nord1_term, })
hi("healthSuccess", { fg = nord.nord14_gui, bg = nord.nord1_gui, ctermfg = nord.nord14_term, ctermbg = nord.nord1_term, })
hi("healthWarning", { fg = nord.nord13_gui, bg = nord.nord1_gui, ctermfg = nord.nord13_term, ctermbg = nord.nord1_term, })
hi("TermCursorNC", { bg = nord.nord1_gui, ctermbg = nord.nord1_term, })

-- Neovim Diagnostics API
hi("DiagnosticWarn", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("DiagnosticError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("DiagnosticInfo", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("DiagnosticHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })
hi("DiagnosticUnderlineWarn", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, undercurl = true, cterm = { underline = config.underline, }, })
hi("DiagnosticUnderlineError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, undercurl = true, cterm = { underline = config.underline, }, })
hi("DiagnosticUnderlineInfo", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, undercurl = true, cterm = { underline = config.underline, }, })
hi("DiagnosticUnderlineHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, undercurl = true, cterm = { underline = config.underline, }, })

-- Neovim DocumentHighlight
hi("LspCodeLens", { fg = nord.nord3_gui_, ctermfg = nord.nord3_term, })
hi("LspReferenceText", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceRead", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceWrite", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspSignatureActiveParameter", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, underline = config.underline, cterm = { underline = config.underline, }, })

-- Gutter
hi("CursorColumn", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
hi("CursorLineNr", {
  fg = nord.nord4_gui,
  bg = config.cursor_line_number_background and nord.nord1_gui or "NONE",
  ctermfg = "NONE",
  ctermbg = config.cursor_line_number_background and nord.nord1_term or "NONE",
})

hi("Folded", { fg = nord.nord3_gui, bg = nord.nord1_gui, ctermfg = nord.nord3_term, ctermbg = nord.nord1_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("FoldColumn", { fg = nord.nord3_gui, bg = nord.nord0_gui, ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("SignColumn", { fg = nord.nord1_gui, bg = nord.nord0_gui, ctermfg = nord.nord1_term, ctermbg = "NONE", })

-- Navigation
hi("Directory", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, ctermbg = "NONE", })

-- Prompt / Status
hi("EndOfBuffer", { fg = nord.nord1_gui, ctermfg = nord.nord1_term, ctermbg = "NONE", })
hi("ErrorMsg", { fg = nord.nord4_gui, bg = nord.nord11_gui, ctermfg = "NONE", ctermbg = nord.nord11_term, })
hi("ModeMsg", { fg = nord.nord4_gui, })
hi("MoreMsg", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("Question", { fg = nord.nord4_gui, ctermfg = "NONE", })

local statusline_nc_bg = config.uniform_status_lines and nord.nord3_gui or nord.nord1_gui
local statusline_nc_ctermbg = config.uniform_status_lines and nord.nord3_term or nord.nord1_term

hi("StatusLine", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("StatusLineNC", { fg = nord.nord4_gui, bg = statusline_nc_bg, ctermfg = "NONE", ctermbg = statusline_nc_ctermbg, })
hi("StatusLineTerm", { link = "StatusLine" })
hi("StatusLineTermNC", { link = "StatusLineNC" })

hi("WarningMsg", { fg = nord.nord0_gui, bg = nord.nord13_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord13_term, })
hi("WildMenu", { fg = nord.nord8_gui, bg = nord.nord1_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord1_term, })

-- Search
hi("IncSearch", { fg = nord.nord6_gui, bg = nord.nord10_gui, ctermfg = nord.nord6_term, ctermbg = nord.nord10_term, underline = config.underline, cterm = { underline = config.underline }, })
hi("Search", { fg = nord.nord1_gui, bg = nord.nord8_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord8_term, attr = "NONE", })

-- Tabs
hi("TabLine", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("TabLineFill", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("TabLineSel", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })

hi("VertSplit", {
  fg = nord.nord2_gui,
  bg = config.bold_vertical_split_line and nord.nord1_gui or nord.nord0_gui,
  ctermfg = nord.nord3_term,
  ctermbg = config.bold_vertical_split_line and nord.nord1_term or "NONE",
})

-- Language Base Groups
-- Syntax
hi("Boolean", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Character", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("Comment", { fg = nord.nord3_gui_, ctermfg = nord.nord3_term, italic = config.italicize_comments, cterm = { italic = config.italicize_comments }, })
hi("Conceal", { bg = "NONE", ctermbg = "NONE", })
hi("Conditional", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Constant", { fg = nord.nord4_gui, ctermfg = "NONE", })
hi("Decorator", { fg = nord.nord12_gui, ctermfg = nord.nord12_term, })
hi("Define", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Delimiter", { fg = nord.nord6_gui, ctermfg = nord.nord6_term, })
hi("Exception", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Float", { fg = nord.nord15_gui, ctermfg = nord.nord15_term, })
hi("Function", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("Identifier", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })
hi("Include", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Keyword", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Label", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Number", { fg = nord.nord15_gui, ctermfg = nord.nord15_term, })
hi("Operator", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("PreProc", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("Repeat", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Special", { fg = nord.nord4_gui, ctermfg = "NONE", })
hi("SpecialChar", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("SpecialComment", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, italic = config.italicize_comments, cterm = { italic = config.italicize_comments }, })
hi("Statement", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("StorageClass", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("String", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("Structure", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })
hi("Tag", { fg = nord.nord4_gui, })
hi("Todo", { fg = nord.nord13_gui, bg = "NONE", ctermfg = nord.nord13_term, ctermbg = "NONE", })
hi("Type", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, attr = "NONE", })
hi("Typedef", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })

-- Syntax Links
hi("Annotation", { link = "Decorator" })
hi("Macro", { link = "Define" })
hi("PreCondit", { link = "PreProc" })
hi("Variable", { link = "Identifier" })

-- AsciiDoc
hi("asciidocAttributeEntry", { fg = nord.nord10_gui, ctermfg = nord.nord10_term })
hi("asciidocAttributeList", { fg = nord.nord10_gui, ctermfg = nord.nord10_term })
hi("asciidocAttributeRef", { fg = nord.nord10_gui, ctermfg = nord.nord10_term })
hi("asciidocHLabel", { fg = nord.nord9_gui, ctermfg = nord.nord9_term })
hi("asciidocListingBlock", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("asciidocMacroAttributes", { fg = nord.nord8_gui, ctermfg = nord.nord8_term })
hi("asciidocOneLineTitle", { fg = nord.nord8_gui, ctermfg = nord.nord8_term })
hi("asciidocPassthroughBlock", { fg = nord.nord9_gui, ctermfg = nord.nord9_term })
hi("asciidocQuotedMonospaced", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("asciidocTriplePlusPassthrough", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- AsciiDoc Links
hi("asciidocAdmonition", { link = "Keyword" })
hi("asciidocBackslash", { link = "Keyword" })
hi("asciidocMacro", { link = "Keyword" })
hi("asciidocQuotedBold", { link = "Bold" })
hi("asciidocQuotedEmphasized", { link = "Italic" })
hi("asciidocQuotedMonospaced2", { link = "asciidocQuotedMonospaced" })
hi("asciidocQuotedUnconstrainedBold", { link = "asciidocQuotedBold" })
hi("asciidocQuotedUnconstrainedEmphasized", { link = "asciidocQuotedEmphasized" })
hi("asciidocURL", { link = "markdownLinkText" })

-- C
hi("cIncluded", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- C Links
hi("cOperator", { link = "Operator" })
hi("cPreCondit", { link = "PreCondit" })
hi("cConstant", { link = "Type" })

-- CMake
hi("cmakeGeneratorExpression", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })

-- C# Links
hi("csPreCondit", { link = "PreCondit" })
hi("csType", { link = "Type" })
hi("csXmlTag", { link = "SpecialComment" })

-- CSS
hi("cssAttributeSelector", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("cssDefinition", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, attr = "NONE", })
hi("cssIdentifier", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, underline = config.underline, cterm = { underline = config.underline }, })
hi("cssStringQ", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })

-- CSS Links
hi("cssAttr", { link = "Keyword" })
hi("cssBraces", { link = "Delimiter" })
hi("cssClassName", { link = "cssDefinition" })
hi("cssColor", { link = "Number" })
hi("cssProp", { link = "cssDefinition" })
hi("cssPseudoClass", { link = "cssDefinition" })
hi("cssPseudoClassId", { link = "cssPseudoClass" })
hi("cssVendor", { link = "Keyword" })

-- DOSINI
hi("dosiniHeader", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })

-- DOSINI Links
hi("dosiniLabel", { link = "Type" })

-- Desktop
hi("dtExecKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("dtBooleanKey", { link = "dtExecKey" })
hi("dtLocaleKey", { link = "dtExecKey" })
hi("dtNumericKey", { link = "dtExecKey" })
hi("dtTypeKey", { link = "dtExecKey" })

-- Desktop Links
hi("dtDelim", { link = "Delimiter" })
hi("dtLocaleValue", { link = "Keyword" })
hi("dtTypeValue", { link = "Keyword" })

-- Diff
if config.uniform_diff_background == false then
  hi("DiffAdd", { fg = nord.nord14_gui, bg = nord.nord0_gui, ctermfg = nord.nord14_term, ctermbg = "NONE", reverse = true, cterm = { reverse = true }, })
  hi("DiffChange", { fg = nord.nord13_gui, bg = nord.nord0_gui, ctermfg = nord.nord13_term, ctermbg = "NONE", reverse = true, cterm = { reverse = true }, })
  hi("DiffDelete", { fg = nord.nord11_gui, bg = nord.nord0_gui, ctermfg = nord.nord11_term, ctermbg = "NONE", reverse = true, cterm = { reverse = true }, })
  hi("DiffText", { fg = nord.nord9_gui, bg = nord.nord0_gui, ctermfg = nord.nord9_term, ctermbg = "NONE", reverse = true, cterm = { reverse = true }, })
else
  hi("DiffAdd", { fg = nord.nord14_gui, bg = nord.nord1_gui, ctermfg = nord.nord14_term, ctermbg = nord.nord1_term, })
  hi("DiffChange", { fg = nord.nord13_gui, bg = nord.nord1_gui, ctermfg = nord.nord13_term, ctermbg = nord.nord1_term, })
  hi("DiffDelete", { fg = nord.nord11_gui, bg = nord.nord1_gui, ctermfg = nord.nord11_term, ctermbg = nord.nord1_term, })
  hi("DiffText", { fg = nord.nord9_gui, bg = nord.nord1_gui, ctermfg = nord.nord9_term, ctermbg = nord.nord1_term, })
end

-- Diff Links
-- Legacy groups for official git.vim and diff.vim syntax
hi("diffAdded", { link = "DiffAdd" })
hi("diffChanged", { link = "DiffChange" })
hi("diffRemoved", { link = "DiffDelete" })

-- Elixir
hi("elixirModuleDeclaration", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("elixirAlias", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("elixirAtom", { fg = nord.nord6_gui, ctermfg = nord.nord6_term, bold = config.bold, cterm = { bold = config.bold }, })

-- Git
hi("gitconfigVariable", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })

-- Help
hi("helpBar", { fg = nord.nord3_gui, ctermfg = nord.nord3_term })
hi("helpHyperTextJump", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, underline = config.underline, cterm = { underline = config.underline }, })

-- HTML
hi("htmlArg", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("htmlLink", { fg = nord.nord4_gui, attr = "NONE", sp = "NONE", })

-- HTML Links
hi("htmlBold", { link = "Bold" })
hi("htmlEndTag", { link = "htmlTag" })
hi("htmlItalic", { link = "Italic" })
hi("htmlH1", { link = "markdownH1" })
hi("htmlH2", { link = "markdownH1" })
hi("htmlH3", { link = "markdownH1" })
hi("htmlH4", { link = "markdownH1" })
hi("htmlH5", { link = "markdownH1" })
hi("htmlH6", { link = "markdownH1" })
hi("htmlSpecialChar", { link = "SpecialChar" })
hi("htmlTag", { link = "Keyword" })
hi("htmlTagN", { link = "htmlTag" })

-- Java
hi("javaDocTags", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- Java Links
hi("javaCommentTitle", { link = "Comment" })
hi("javaScriptBraces", { link = "Delimiter" })
hi("javaScriptIdentifier", { link = "Keyword" })
hi("javaScriptNumber", { link = "Number" })

-- JSON
hi("jsonKeyword", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- LESS
hi("lessClass", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- LESS Links
hi("lessAmpersand", { link = "Keyword" })
hi("lessCssAttribute", { link = "Delimiter" })
hi("lessFunction", { link = "Function" })
hi("cssSelectorOp", { link = "Keyword" })

-- Lisp Links
hi("lispAtomBarSymbol", { link = "SpecialChar" })
hi("lispAtomList", { link = "SpecialChar" })
hi("lispAtomMark", { link = "Keyword" })
hi("lispBarSymbol", { link = "SpecialChar" })
hi("lispFunc", { link = "Function" })

-- Markdown
hi("markdownBlockquote", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownCode", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownCodeDelimiter", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownFootnote", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownId", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownIdDeclaration", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("markdownH1", { fg = nord.nord8_gui, ctermfg = nord.nord8_term })
hi("markdownLinkText", { fg = nord.nord8_gui, ctermfg = nord.nord8_term })
hi("markdownUrl", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })

hi("markdownBold", { link = "Bold" })
hi("markdownBoldDelimiter", { link = "Keyword" })
hi("markdownFootnoteDefinition", { link = "markdownFootnote" })
hi("markdownH2", { link = "markdownH1" })
hi("markdownH3", { link = "markdownH1" })
hi("markdownH4", { link = "markdownH1" })
hi("markdownH5", { link = "markdownH1" })
hi("markdownH6", { link = "markdownH1" })
hi("markdownIdDelimiter", { link = "Keyword" })
hi("markdownItalic", { link = "Italic" })
hi("markdownItalicDelimiter", { link = "Keyword" })
hi("markdownLinkDelimiter", { link = "Keyword" })
hi("markdownLinkTextDelimiter", { link = "Keyword" })
hi("markdownListMarker", { link = "Keyword" })
hi("markdownRule", { link = "Keyword" })
hi("markdownHeadingDelimiter", { link = "Keyword" })

-- Rust
hi("rustAttribute", { fg = nord.nord10_gui, ctermfg = nord.nord10_term })
hi("rustEnum", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustMacro", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustModPath", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("rustPanic", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustTrait", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, italic = config.italic, cterm = { italic = config.italic }, })

hi("rustCommentLineDoc", { link = "Comment" })
hi("rustDerive", { link = "rustAttribute" })
hi("rustEnumVariant", { link = "rustEnum" })
hi("rustEscape", { link = "SpecialChar" })
hi("rustQuestionMark", { link = "Keyword" })

-- Sass
hi("sassClass", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("sassId", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, underline = config.underline, cterm = { underline = config.underline }, })

hi("sassAmpersand", { link = "Keyword" })
hi("sassClassChar", { link = "Delimiter" })
hi("sassControl", { link = "Keyword" })
hi("sassControlLine", { link = "Keyword" })
hi("sassExtend", { link = "Keyword" })
hi("sassFor", { link = "Keyword" })
hi("sassFunctionDecl", { link = "Keyword" })
hi("sassFunctionName", { link = "Function" })
hi("sassidChar", { link = "sassId" })
hi("sassInclude", { link = "SpecialChar" })
hi("sassMixinName", { link = "Function" })
hi("sassMixing", { link = "SpecialChar" })
hi("sassReturn", { link = "Keyword" })

-- Shell Links
hi("shCmdParenRegion", { link = "Delimiter" })
hi("shCmdSubRegion", { link = "Delimiter" })
hi("shDerefSimple", { link = "Identifier" })
hi("shDerefVar", { link = "Identifier" })

-- Vim
hi("vimAugroup", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("vimMapRhs", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("vimNotation", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

hi("vimFunc", { link = "Function" })
hi("vimFunction", { link = "Function" })
hi("vimUserFunc", { link = "Function" })

-- XML
hi("xmlAttrib", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("xmlCdataStart", { fg = nord.nord3_gui_, ctermfg = nord.nord3_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("xmlNamespace", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

hi("xmlAttribPunct", { link = "Delimiter" })
hi("xmlCdata", { link = "Comment" })
hi("xmlCdataCdata", { link = "xmlCdataStart" })
hi("xmlCdataEnd", { link = "xmlCdataStart" })
hi("xmlEndTag", { link = "xmlTagName" })
hi("xmlProcessingDelim", { link = "Keyword" })
hi("xmlTagName", { link = "Keyword" })

-- YAML
hi("yamlBlockMappingKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

hi("yamlBool", { link = "Keyword" })
hi("yamlDocumentStart", { link = "Keyword" })

-- Gitsigns
hi("GitSignsCurrentLineBlame", { link = "Comment" })

-- Tree-sitter
hi("@attribute", { link = "Annotation" })
hi("@constant.builtin", { link = "Constant" })
hi("@constructor", { link = "Function" })
hi("@markup.italic", { link = "Italic" })
hi("@function.builtin", { link = "Function" })
hi("@function.macro", { link = "Function" })
hi("@string.regexp", { link = "SpecialChar" })
hi("@markup.strong", { link = "Bold" })
hi("@module", { link = "Structure" })
hi("@tag.delimiter", { link = "Delimiter" })
hi("@markup.underline", { link = "Underline" })
hi("@variable", { link = "Variable" })
hi("@variable.builtin", { link = "Keyword" })

--Markdown plasticboy/vim-markdown
hi("mkdCode", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("mkdFootnote", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("mkdRule", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })
hi("mkdLineBreak", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })

hi("mkdBold", { link = "Bold" })
hi("mkdItalic", { link = "Italic" })
hi("mkdString", { link = "Keyword" })
hi("mkdCodeStart", { link = "mkdCode" })
hi("mkdCodeEnd", { link = "mkdCode" })
hi("mkdBlockquote", { link = "Comment" })
hi("mkdListItem", { link = "Keyword" })
hi("mkdListItemLine", { link = "Normal" })
hi("mkdFootnotes", { link = "mkdFootnote" })
hi("mkdLink", { link = "markdownLinkText" })
hi("mkdURL", { link = "markdownUrl" })
hi("mkdInlineURL", { link = "mkdURL" })
hi("mkdID", { link = "Identifier" })
hi("mkdLinkDef", { link = "mkdLink" })
hi("mkdLinkDefTarget", { link = "mkdURL" })
hi("mkdLinkTitle", { link = "mkdInlineURL" })
hi("mkdDelimiter", { link = "Keyword" })

-- ---------------------------------------------------------------------------
-- Neovim
-- ---------------------------------------------------------------------------
-- Neovim diagnostics
hi("DiagnosticOk", { fg = nord.nord14_gui, bg = blend.green, bold = true, })
hi("DiagnosticWarn", { fg = nord.nord13_gui, bg = blend.yellow, bold = true, })
hi("DiagnosticError", { fg = nord.nord11_gui, bg = blend.red, bold = true, })

-- ---------------------------------------------------------------------------
-- LSP Semantic Tokens
-- ---------------------------------------------------------------------------
hi("@lsp.type.class", { link = "@type", })
hi("@lsp.type.comment", { link = "@comment", })
hi("@lsp.type.decorator", { link = "@attribute", })
hi("@lsp.type.enum", { link = "@constant", })
hi("@lsp.type.enumMember", { link = "@constant", })
hi("@lsp.type.field", { link = "@variable.member", })
hi("@lsp.type.function", { link = "@function", })
hi("@lsp.type.interface", { link = "@type", })
hi("@lsp.type.keyword", { link = "@keyword", })
hi("@lsp.type.method", { link = "@function.method", })
hi("@lsp.type.namespace", { link = "@module", })
hi("@lsp.type.parameter", { link = "@variable.parameter", })
hi("@lsp.type.property", { link = "@property", })
hi("@lsp.type.struct", { link = "@type", })
hi("@lsp.type.type", { link = "@type", })
hi("@lsp.type.typeParameter", { fg = nord.nord13_gui, })
hi("@lsp.type.variable", { link = "@variable", })

-- Modifiers
hi("@lsp.mod.declaration", {})
hi("@lsp.mod.defaultLibrary", { fg = nord.nord8_gui, })
hi("@lsp.mod.readonly", { fg = nord.nord8_gui, })
hi("@lsp.mod.deprecated", { strikethrough = true, })
hi("@lsp.mod.async", { fg = special.sea, })

-- Type modifiers
hi("@lsp.typemod.method.defaultLibrary", { link = "@function.builtin", })
hi("@lsp.typemod.function.defaultLibrary", { link = "@function.builtin", })
hi("@lsp.typemod.operator.injected", { link = "@operator", })
hi("@lsp.typemod.string.injected", { link = "@string", })
hi("@lsp.typemod.variable.defaultLibrary", { link = "@variable.builtin", })
hi("@lsp.typemod.variable.injected", { link = "@variable", })

-- Docker
hi("@property.dockerfile", { fg = nord.nord8_gui, })

-- ---------------------------------------------------------------------------
-- HTTP
-- ---------------------------------------------------------------------------
-- Tree-sitter
hi("@constant.http", { fg = nord.nord13_gui, bold = true, })
hi("@field.http", { fg = nord.nord14_gui, bold = true, })
hi("@keyword.http", { fg = nord.nord14_gui, bold = true, })
hi("@operator.http", { fg = nord.nord14_gui, underline = true, })
hi("@parameter.http", { fg = nord.nord14_gui, bold = true, })
hi("@variable.parameter.http", { fg = nord.nord14_gui, bold = true, })
hi("@punctuation.delimiter.http", { fg = nord.nord14_gui, bold = true, })
hi("@string.special.url.http", { fg = nord.nord14_gui, underline = true, })
hi("@variable.member.http", { fg = nord.nord14_gui, underline = true, })
hi("@type.http", { fg = nord.nord14_gui, underline = true, })
hi("@string.http", { fg = nord.nord14_gui, underline = true, })
hi("@text.uri.http", { fg = nord.nord14_gui, underline = true, })
hi("@markup.link.url.http", { fg = nord.nord14_gui, underline = true, })
hi("@variable.http", { fg = nord.nord14_gui, underline = true, })

-- HTTP response
hi("httpResult200", { fg = nord.nord14_gui, })
hi("httpResult300", { fg = nord.nord15_gui, })
hi("httpResult400", { fg = nord.nord12_gui, })
hi("httpResult500", { fg = nord.nord11_gui, })
hi("httpResultComment", { fg = nord.nord3_gui_, })
hi("httpResultDate", { fg = nord.nord3_gui_, italic = true, })
hi("httpResultDateField", { fg = nord.nord9_gui, })
hi("httpResultField", { fg = nord.nord9_gui, bold = true, })
hi("httpResultHeader", { fg = nord.nord8_gui, bold = true, })
hi("httpResultNumber", { fg = nord.nord15_gui, })
hi("httpResultPath", { fg = nord.nord14_gui, })
hi("httpResultString", { fg = nord.nord14_gui, })
hi("httpResultTitle", { fg = nord.nord13_gui, bold = true, })

-- ---------------------------------------------------------------------------
-- SQL
-- ---------------------------------------------------------------------------
hi("@type.builtin.sql", { fg = special.sea, })
hi("@type.sql", { fg = nord.nord8_gui, })
hi("@type.qualifier.sql", { fg = nord.nord9_gui, })
hi("@keyword.operator.sql", { fg = nord.nord9_gui, })
hi("@keyword.sql", { fg = nord.nord9_gui, })
hi("@comment.sql", { link = "Comment", })
hi("@spell.sql", { fg = nord.nord3_gui_, italic = true, })
hi("@field.sql", { fg = nord.nord15_gui, })
hi("@variable.member.sql", { fg = nord.nord15_gui, })
hi("@attribute.sql", { fg = nord.nord15_gui, })

-- ---------------------------------------------------------------------------
-- TypeScript
-- ---------------------------------------------------------------------------
-- TSX
hi("@tag.delimiter.tsx", { fg = nord.nord9_gui })
hi("@tsxCloseTag", { fg = nord.nord9_gui })

-- AngularLS
hi("typescriptObjectLiteral", { fg = nord.nord4_gui })
hi("typescriptArrowFuncArg", { fg = nord.nord4_gui })
hi("typescriptArrowFunc", { fg = nord.nord13_gui })

-- TypeScript syntax
hi("typescriptAliasDeclaration", { fg = nord.nord4_gui })
hi("typescriptAmbientDeclaration", { fg = nord.nord9_gui })
hi("typescriptArray", { fg = nord.nord4_gui })
hi("typescriptAssign", { fg = nord.nord13_gui })
hi("typescriptBinaryOp", { fg = nord.nord13_gui })
hi("typescriptBraces", { fg = nord.nord8_gui })
hi("typescriptBrackets", { fg = nord.nord9_gui })
hi("typescriptBlock", { fg = nord.nord13_gui, bold = true })
hi("typescriptCall", { fg = nord.nord4_gui })
hi("typescriptCase", { fg = nord.nord9_gui })
hi("typescriptClassBlock", { fg = nord.nord4_gui })
hi("typescriptConditional", { fg = nord.nord9_gui })
hi("typescriptConditionalType", { fg = nord.nord13_gui })
hi("typescriptDefault", { fg = nord.nord9_gui })
hi("typescriptDotNotation", { fg = nord.nord13_gui })
hi("typescriptEnum", { fg = nord.nord4_gui })
hi("typescriptEnumKeyword", { fg = nord.nord9_gui })
hi("typescriptExceptions", { fg = nord.nord9_gui })
hi("typescriptExport", { fg = nord.nord9_gui })
hi("typescriptFuncImpl", { fg = nord.nord9_gui })
hi("typescriptFuncKeyword", { fg = nord.nord9_gui })
hi("typescriptFuncName", { fg = nord.nord8_gui })
hi("typescriptFuncTypeArrow", { fg = nord.nord13_gui })
hi("typescriptGlobal", { fg = nord.nord9_gui })
hi("typescriptIdentifier", { fg = nord.nord13_gui })
hi("typescriptIdentifierName", { fg = nord.nord10_gui })
hi("typescriptImport", { fg = nord.nord9_gui })
hi("typescriptInterfaceKeyword", { fg = nord.nord9_gui })
hi("typescriptInterfaceName", { fg = nord.nord4_gui })
hi("typescriptMappedIn", { fg = nord.nord9_gui })
hi("typescriptMathStaticProp", { fg = nord.nord13_gui })
hi("typescriptMember", { fg = nord.nord10_gui })
hi("typescriptMemberOptionality", { fg = nord.nord13_gui })
hi("typescriptMethodAccessor", { fg = nord.nord10_gui })
hi("typescriptModule", { fg = nord.nord9_gui })
hi("typescriptObjectColon", { fg = nord.nord13_gui })
hi("typescriptObjectLabel", { fg = nord.nord4_gui })
hi("typescriptObjectType", { fg = nord.nord4_gui })
hi("typescriptOperator", { fg = nord.nord9_gui })
hi("typescriptParens", { fg = nord.nord8_gui })
hi("typescriptPredefinedType", { fg = nord.nord8_gui })
hi("typescriptProp", { fg = nord.nord8_gui })
hi("typescriptProperty", { fg = nord.nord8_gui })
hi("typescriptStatementKeyword", { fg = nord.nord9_gui })
hi("typescriptTemplate", { fg = nord.nord14_gui })
hi("typescriptTemplateSB", { fg = nord.nord13_gui })
hi("typescriptTry", { fg = nord.nord9_gui })
hi("typescriptTypeAnnotation", { fg = nord.nord13_gui })
hi("typescriptTypeArguments", { fg = nord.nord9_gui })
hi("typescriptTypeBracket", { fg = nord.nord9_gui })
hi("typescriptTypeBrackets", { fg = nord.nord9_gui })
hi("typescriptTypeParameter", { fg = nord.nord13_gui })
hi("typescriptTypeParameters", { fg = nord.nord13_gui })
hi("typescriptTypeReference", { fg = special.sea })
hi("typescriptUnaryOp", { fg = nord.nord13_gui })
hi("typescriptVariable", { fg = nord.nord9_gui })
hi("typescriptVariableDeclaration", { fg = nord.nord4_gui })

-- LSP / Tree-sitter
hi("@constructor.typescript", { fg = nord.nord10_gui })
hi("@function.method.call.typescript", { fg = nord.nord9_gui })
hi("@function.method.typescript", { fg = special.sea })
hi("@keyword.conditional.ternary.typescript", { fg = nord.nord4_gui })
hi("@keyword.operator.typescript", { fg = nord.nord9_gui })

hi("@lsp.mod.declaration.typescript", { fg = special.sea })
hi("@lsp.mod.defaultLibrary.typescript", { fg = nord.nord8_gui })
hi("@lsp.mod.readonly.typescript", { fg = nord.nord8_gui })

hi("@lsp.type.class.typescript", { fg = special.sea })
hi("@lsp.type.enumMember.typescript", { fg = nord.nord13_gui })
hi("@lsp.type.interface.typescript", { fg = special.sea })
hi("@lsp.type.member.typescript", { fg = nord.nord8_gui })
hi("@lsp.type.namespace.typescript", { fg = nord.nord15_gui })
hi("@lsp.type.parameter.typescript", { fg = nord.nord4_gui })
hi("@lsp.type.property.typescript", { fg = nord.nord4_gui })
hi("@lsp.type.type.typescript", { fg = special.sea })
hi("@lsp.type.typeParameter.typescript", { fg = nord.nord13_gui })
hi("@lsp.type.variable.typescript", { fg = nord.nord4_gui })

hi("@lsp.typemod.class.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.enumMember.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.enumMember.readonly.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.declaration.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.local.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.interface.declaration.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.member.declaration.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.member.defaultLibrary.typescript", { fg = special.sea })
hi("@lsp.typemod.namespace.declaration.typescript", { fg = nord.nord15_gui })
hi("@lsp.typemod.parameter.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.property.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.property.defaultLibrary.typescript", { fg = nord.nord13_gui })
hi("@lsp.typemod.property.readonly.typescript", { fg = nord.nord8_gui })
hi("@lsp.typemod.type.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.typeParameter.declaration.typescript", { fg = nord.nord13_gui })
hi("@lsp.typemod.variable.declaration.typescript", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.defaultLibrary.typescript", { fg = nord.nord9_gui })
hi("@lsp.typemod.member.async.typescript", { fg = special.sea })
hi("@lsp.mod.async.typescript", { fg = special.sea })
hi("@lsp.typemod.variable.readonly.typescript", { fg = nord.nord8_gui })

hi("@punctuation.delimiter.typescript", { fg = nord.nord9_gui })
hi("@punctuation.special.typescript", { fg = nord.nord13_gui })
hi("@punctuation.bracket.typescript", { fg = nord.nord8_gui })
hi("@string.typescript", { fg = nord.nord14_gui })
hi("@type.builtin.typescript", { fg = nord.nord8_gui })
hi("@type.qualifier.typescript", { fg = nord.nord9_gui })
hi("@variable.builtin.typescript", { fg = nord.nord9_gui })
hi("@variable.member.typescript", { fg = nord.nord4_gui })
hi("@variable.typescript", { fg = nord.nord4_gui })
hi("@operator.typescript", { fg = nord.nord13_gui })
hi("@constant.typescript", { fg = nord.nord4_gui })
hi("@function.call.typescript", { fg = nord.nord8_gui })
hi("@type.typescript", { fg = nord.nord4_gui })

-- ---------------------------------------------------------------------------
-- JavaScript
-- ---------------------------------------------------------------------------
-- JSX
hi("@tag.builtin.javascript", { fg = nord.nord8_gui })
hi("@tag.javascript", { fg = nord.nord8_gui })
hi("@tag.delimiter.javascript", { fg = nord.nord9_gui })
hi("@tag.attribute.javascript", { fg = special.sea })

hi("@lsp.type.parameter.javascriptreact", { fg = special.sea })
hi("@variable.parameter.javascript", { fg = nord.nord4_gui })
hi("@lsp.mod.declaration.javascriptreact", { fg = nord.nord4_gui })
hi("@lsp.typemod.parameter.declaration.javascriptreact", { fg = nord.nord4_gui })

-- Vim syntax / ESLint
hi("javaScriptException", { fg = nord.nord9_gui })
hi("javaScriptConditional", { fg = nord.nord9_gui })
hi("javaScriptFunction", { fg = nord.nord9_gui })
hi("javaScriptReserved", { fg = nord.nord9_gui })
hi("javaScriptIdentifier", { fg = nord.nord4_gui })

-- Tree-sitter
hi("@conditional.ternary.javascript", { fg = nord.nord13_gui })
hi("@keyword.conditional.ternary.javascript", { fg = nord.nord13_gui })
hi("@constructor.javascript", { fg = nord.nord10_gui })
hi("@function.call.javascript", { fg = nord.nord8_gui })
hi("@function.method.call.javascript", { fg = nord.nord9_gui })
hi("@keyword.coroutine.javascript", { fg = nord.nord13_gui })
hi("@keyword.return.javascript", { fg = nord.nord9_gui })
hi("@lsp.mod.declaration.javascript", { fg = nord.nord8_gui })
hi("@lsp.mod.defaultLibrary.javascript", { fg = nord.nord10_gui })
hi("@lsp.mod.local.javascript", { fg = nord.nord4_gui })
hi("@lsp.mod.readonly.javascript", { fg = nord.nord8_gui })

hi("@lsp.type.class.javascript", { fg = nord.nord13_gui })
hi("@lsp.type.function.javascript", { fg = nord.nord8_gui })
hi("@lsp.type.member.javascript", { fg = nord.nord8_gui })
hi("@lsp.type.property.javascript", { fg = nord.nord4_gui })
hi("@lsp.type.variable.javascript", { fg = nord.nord4_gui })

hi("@lsp.typemod.class.declaration.javascript", { fg = nord.nord13_gui })
hi("@lsp.typemod.function.declaration.javascript", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.defaultLibrary.javascript", { fg = special.sea })
hi("@lsp.typemod.function.local.javascript", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.readonly.javascript", { fg = nord.nord8_gui })
hi("@lsp.typemod.member.defaultLibrary.javascript", { fg = special.sea })
hi("@lsp.typemod.parameter.declaration.javascript", { fg = nord.nord4_gui })
hi("@lsp.typemod.property.declaration.javascript", { fg = nord.nord4_gui })
hi("@lsp.typemod.property.defaultLibrary.javascript", { fg = nord.nord15_gui })
hi("@lsp.typemod.property.readonly.javascript", { fg = nord.nord8_gui })
hi("@lsp.typemod.variable.declaration.javascript", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.defaultLibrary.javascript", { fg = nord.nord10_gui })
hi("@lsp.typemod.variable.local.javascript", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.readonly.javascript", { fg = nord.nord8_gui })

hi("@method.call.javascript", { fg = nord.nord9_gui })
hi("@parameter.javascript", { fg = nord.nord4_gui })
hi("@preproc.javascript", { fg = nord.nord13_gui })
hi("@keyword.directive.javascript", { fg = nord.nord13_gui })
hi("@property.javascript", { fg = nord.nord9_gui })
hi("@punctuation.special.javascript", { fg = nord.nord13_gui })
hi("@type.javascript", { fg = nord.nord4_gui })
hi("@variable.builtin.javascript", { fg = nord.nord9_gui })
hi("@variable.javascript", { fg = nord.nord4_gui })
hi("@variable.member.javascript", { fg = nord.nord4_gui })

-- ---------------------------------------------------------------------------
-- Python
-- ---------------------------------------------------------------------------
-- Tree-sitter
hi("@attribute.python", { fg = special.sea })
hi("@attribute.builtin.python", { fg = special.sea })
hi("@boolean.python", { fg = nord.nord9_gui })
hi("@comment.python", { link = "Comment" })
hi("@constant.builtin.python", { fg = nord.nord8_gui })
hi("@constant.python", { fg = special.sea })
hi("@constructor.python", { fg = nord.nord8_gui })
hi("@function.builtin.python", { fg = special.sea })
hi("@function.call.python", { fg = nord.nord8_gui })
hi("@function.method.call.python", { fg = nord.nord8_gui })
hi("@function.method.python", { fg = nord.nord8_gui })
hi("@function.python", { fg = nord.nord8_gui })

hi("@keyword.conditional.python", { fg = nord.nord9_gui })
hi("@keyword.conditional.ternary.python", { fg = nord.nord9_gui })
hi("@keyword.coroutine.python", { fg = special.sea })
hi("@keyword.exception.python", { fg = nord.nord9_gui })
hi("@keyword.function.python", { fg = nord.nord9_gui })
hi("@keyword.import.python", { fg = nord.nord9_gui })
hi("@keyword.operator.python", { fg = nord.nord9_gui })
hi("@keyword.python", { fg = nord.nord9_gui })
hi("@keyword.repeat.python", { fg = nord.nord9_gui })
hi("@keyword.return.python", { fg = nord.nord9_gui })
hi("@keyword.type.python", { fg = nord.nord9_gui })

hi("@module.builtin.python", { fg = nord.nord4_gui })
hi("@module.python", { fg = nord.nord4_gui })
hi("@number.python", { fg = nord.nord15_gui })
hi("@number.float.python", { fg = nord.nord15_gui })
hi("@operator.python", { fg = nord.nord13_gui })
hi("@property.python", { fg = nord.nord4_gui })

hi("@punctuation.bracket.python", { fg = nord.nord8_gui })
hi("@punctuation.delimiter.python", { fg = nord.nord4_gui })
hi("@punctuation.special.python", { fg = nord.nord13_gui })

hi("@string.documentation.python", { fg = blend.comment })
hi("@string.escape.python", { fg = nord.nord13_gui })
hi("@string.python", { fg = nord.nord14_gui })
hi("@string.regexp.python", { fg = nord.nord13_gui })

hi("@type.builtin.python", { fg = nord.nord8_gui })
hi("@type.definition.python", { fg = special.sea, bold = true })
hi("@type.python", { fg = special.sea, bold = true })

hi("@variable.builtin.python", { fg = nord.nord9_gui })
hi("@variable.member.python", { fg = nord.nord4_gui })
hi("@variable.parameter.python", { fg = nord.nord4_gui })
hi("@variable.python", { fg = nord.nord4_gui })

-- LSP: Pyright / BasedPyright / Pylsp
hi("@lsp.mod.async.python", { fg = special.sea })
hi("@lsp.mod.builtin.python", { fg = nord.nord8_gui })
hi("@lsp.mod.declaration.python", { fg = nord.nord4_gui })
hi("@lsp.mod.defaultLibrary.python", { fg = nord.nord8_gui })
hi("@lsp.mod.definition.python", { fg = nord.nord4_gui })
hi("@lsp.mod.readonly.python", { fg = nord.nord8_gui })

hi("@lsp.type.class.python", { fg = special.sea, bold = true })
hi("@lsp.type.decorator.python", { fg = special.sea })
hi("@lsp.type.enum.python", { fg = special.sea, bold = true })
hi("@lsp.type.enumMember.python", { fg = special.sea })
hi("@lsp.type.function.python", { fg = nord.nord8_gui })
hi("@lsp.type.keyword.python", { fg = nord.nord9_gui })
hi("@lsp.type.method.python", { fg = nord.nord8_gui })
hi("@lsp.type.namespace.python", { fg = nord.nord4_gui })
hi("@lsp.type.operator.python", { fg = nord.nord13_gui })
hi("@lsp.type.parameter.python", { fg = nord.nord4_gui })
hi("@lsp.type.property.python", { fg = nord.nord4_gui })
hi("@lsp.type.selfParameter.python", { fg = nord.nord9_gui })
hi("@lsp.type.clsParameter.python", { fg = nord.nord9_gui })
hi("@lsp.type.type.python", { fg = special.sea, bold = true })
hi("@lsp.type.typeParameter.python", { fg = nord.nord13_gui })
hi("@lsp.type.variable.python", { fg = nord.nord4_gui })

hi("@lsp.typemod.class.builtin.python", { fg = nord.nord8_gui })
hi("@lsp.typemod.class.defaultLibrary.python", { fg = nord.nord8_gui })
hi("@lsp.typemod.class.definition.python", { fg = special.sea, bold = true })

hi("@lsp.typemod.function.builtin.python", { fg = special.sea })
hi("@lsp.typemod.function.declaration.python", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.defaultLibrary.python", { fg = special.sea })
hi("@lsp.typemod.function.definition.python", { fg = nord.nord8_gui })

hi("@lsp.typemod.method.declaration.python", { fg = nord.nord8_gui })
hi("@lsp.typemod.method.defaultLibrary.python", { fg = special.sea })
hi("@lsp.typemod.method.definition.python", { fg = nord.nord8_gui })

hi("@lsp.typemod.parameter.declaration.python", { fg = nord.nord4_gui })
hi("@lsp.typemod.parameter.definition.python", { fg = nord.nord4_gui })

hi("@lsp.typemod.property.declaration.python", { fg = nord.nord4_gui })
hi("@lsp.typemod.property.readonly.python", { fg = nord.nord8_gui })

hi("@lsp.typemod.variable.definition.python", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.declaration.python", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.defaultLibrary.python", { fg = nord.nord9_gui })
hi("@lsp.typemod.variable.readonly.python", { fg = nord.nord8_gui })
hi("@lsp.typemod.variable.typeHint.python", { fg = special.sea, bold = true })
hi("@lsp.typemod.variable.typeHintComment.python", { fg = special.sea, bold = true })

hi("@lsp.typemod.typeParameter.definition.python", { fg = nord.nord13_gui })
hi("@lsp.typemod.namespace.definition.python", { fg = nord.nord4_gui })
hi("@lsp.typemod.decorator.defaultLibrary.python", { fg = special.sea })

-- Vim syntax fallback (no Tree-sitter / no LSP)
hi("pythonBuiltin", { fg = special.sea })
hi("pythonClass", { fg = special.sea, bold = true })
hi("pythonConditional", { fg = nord.nord9_gui })
hi("pythonDecorator", { fg = special.sea })
hi("pythonDecoratorName", { fg = special.sea })
hi("pythonEscape", { fg = nord.nord13_gui })
hi("pythonException", { fg = nord.nord9_gui })
hi("pythonExceptions", { fg = nord.nord11_gui })
hi("pythonFunction", { fg = nord.nord8_gui })
hi("pythonImport", { fg = nord.nord9_gui })
hi("pythonInclude", { fg = nord.nord9_gui })
hi("pythonNumber", { fg = nord.nord15_gui })
hi("pythonOperator", { fg = nord.nord9_gui })
hi("pythonRepeat", { fg = nord.nord9_gui })
hi("pythonStatement", { fg = nord.nord9_gui })
hi("pythonString", { fg = nord.nord14_gui })
hi("pythonStrFormat", { fg = nord.nord13_gui })
hi("pythonStrFormatting", { fg = nord.nord13_gui })
hi("pythonStrInterpRegion", { fg = nord.nord13_gui })
hi("pythonTodo", { fg = nord.nord12_gui, bold = true })

-- ---------------------------------------------------------------------------
-- Go Modules
-- ---------------------------------------------------------------------------
-- go.mod
hi("@text.uri.gomod", { fg = nord.nord14_gui })
hi("@markup.link.url.gomod", { fg = nord.nord14_gui })
hi("@comment.gomod", { link = "Comment" })
hi("@keyword.gomod", { fg = nord.nord9_gui, bold = true })
hi("@string.gomod", { fg = nord.nord13_gui, bold = true })
hi("@string.special.url.gomod", { fg = nord.nord14_gui, bold = true })

-- go.sum
hi("@string.special.gosum", { fg = nord.nord13_gui, bold = true })
hi("@string.special.url.gosum", { fg = nord.nord14_gui, bold = true })
hi("@string.special.symbol.gosum", { fg = nord.nord14_gui, bold = true })
hi("@symbol.gosum", { fg = special.sea })
hi("@attribute.gosum", { fg = nord.nord15_gui })
hi("@punctuation.delimiter.gosum", { fg = nord.nord4_gui })
hi("@number.gosum", { fg = nord.nord13_gui, bold = true })
hi("@keyword.gosum", { fg = nord.nord13_gui, bold = true })

-- ---------------------------------------------------------------------------
-- Go
-- ---------------------------------------------------------------------------

-- Tree-sitter
hi("@comment.documentation.go", { fg = special.sea })
hi("@constant.builtin.go", { fg = nord.nord8_gui })
hi("@constant.go", { link = "Constant" })

hi("@field.go", { fg = nord.nord4_gui })
hi("@variable.member.go", { fg = nord.nord4_gui })

hi("@function.call.go", { fg = nord.nord8_gui })
hi("@function.method.call.go", { fg = nord.nord8_gui })
hi("@function.method.go", { fg = nord.nord8_gui })
hi("@method.call.go", { fg = nord.nord9_gui })
hi("@method.go", { fg = nord.nord8_gui })

hi("@keyword.function.go", { fg = nord.nord9_gui })

hi("@module.go", { fg = nord.nord4_gui })
hi("@namespace.go", {})
hi("@property.go", { fg = nord.nord8_gui })

hi("@punctuation.bracket.go", { fg = nord.nord8_gui })

hi("@string.escape.go", { fg = nord.nord13_gui })
hi("@string.go", { fg = nord.nord14_gui })

hi("@type.builtin.go", { fg = special.light_blue })
hi("@type.definition.go", { fg = nord.nord4_gui })
hi("@type.go", { fg = special.light_blue })

hi("@variable.go", { fg = nord.nord4_gui })
hi("@variable.parameter.go", { fg = nord.nord4_gui })


-- LSP semantic tokens
hi("@lsp.keyword.go", { fg = nord.nord9_gui })

hi("@lsp.mod.defaultLibrary.go", { fg = nord.nord8_gui })
hi("@lsp.mod.definition.go", { fg = nord.nord4_gui })
hi("@lsp.mod.readonly.go", { fg = nord.nord8_gui })
hi("@lsp.mod.signature.go", { fg = nord.nord8_gui })

hi("@lsp.type.function.go", { fg = nord.nord8_gui })
hi("@lsp.type.keyword.go", { fg = nord.nord9_gui })
hi("@lsp.type.method.go", { fg = nord.nord8_gui })
hi("@lsp.type.namespace.go", {})
hi("@lsp.type.operator.go", { fg = nord.nord13_gui })
hi("@lsp.type.string.go", { fg = nord.nord14_gui })
hi("@lsp.type.type.go", { fg = nord.nord4_gui })
hi("@lsp.type.typeParameter.go", { fg = nord.nord13_gui })
hi("@lsp.type.variable.go", { fg = nord.nord4_gui })

hi("@lsp.typemod.function.definition.go", { fg = nord.nord8_gui })
hi("@lsp.typemod.method.definition.go", { fg = nord.nord8_gui })
hi("@lsp.typemod.method.signature.go", { fg = nord.nord8_gui })
hi("@lsp.typemod.parameter.definition.go", { fg = nord.nord4_gui })
hi("@lsp.typemod.type.defaultLibrary.go", { fg = nord.nord8_gui })
hi("@lsp.typemod.type.definition.go", { fg = nord.nord4_gui })
hi("@lsp.typemod.typeParameter.definition.go", { fg = nord.nord13_gui })
hi("@lsp.typemod.variable.defaultLibrary.go", { fg = nord.nord9_gui })
hi("@lsp.typemod.variable.definition.go", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.readonly.go", { fg = nord.nord8_gui })


-- Vim syntax fallback
hi("goBlock", { fg = nord.nord8_gui })
hi("goConditional", { fg = nord.nord9_gui })
hi("goConst", { fg = nord.nord13_gui })
hi("goImport", { fg = special.sea })
hi("goImportString", { fg = nord.nord14_gui })
hi("goParen", { fg = nord.nord4_gui })

-- ---------------------------------------------------------------------------
-- Zsh
-- ---------------------------------------------------------------------------
hi("zshDeref", { fg = special.sea })
hi("zshTypes", { fg = nord.nord4_gui })

-- ---------------------------------------------------------------------------
-- Lua
-- ---------------------------------------------------------------------------
-- Tree-sitter
hi("@variable.lua", { fg = nord.nord4_gui })
hi("@variable.member.lua", { fg = special.sea })
hi("@constant.lua", { fg = special.sea })

hi("@field.lua", { fg = nord.nord4_gui })

hi("@punctuation.delimiter.lua", { fg = nord.nord4_gui })
hi("@punctuation.bracket.lua", { fg = nord.nord8_gui })

hi("@function.call.lua", { fg = nord.nord8_gui })
hi("@constructor.lua", { fg = nord.nord8_gui })


-- LSP semantic tokens
hi("@lsp.type.variable.lua", { fg = nord.nord8_gui })
hi("@lsp.type.property.lua", { fg = nord.nord4_gui })
hi("@lsp.type.method.lua", { fg = nord.nord8_gui })

hi("@lsp.mod.defaultLibrary.lua", { fg = special.sea })
hi("@lsp.mod.declaration.lua", { fg = nord.nord4_gui })
hi("@lsp.mod.global.lua", { fg = special.sea })

hi("@lsp.typemod.variable.declaration.lua", { fg = nord.nord4_gui })
hi("@lsp.typemod.variable.defaultLibrary.lua", { fg = special.sea })
hi("@lsp.typemod.variable.global.lua", { fg = special.sea })

hi("@lsp.typemod.function.declaration.lua", { fg = nord.nord8_gui })
hi("@lsp.typemod.function.global.lua", { fg = special.sea })

-- ---------------------------------------------------------------------------
-- Requirements
-- ---------------------------------------------------------------------------
hi("@comment.requirements", { link = "Comment" })
hi("@string.special.path.requirements", { fg = nord.nord8_gui })
hi("@operator.requirements", { fg = nord.nord13_gui })
hi("@punctuation.delimiter.requirements", { fg = nord.nord9_gui })
hi("@number.requirements", { fg = nord.nord15_gui })
hi("@keyword.requirements", { fg = nord.nord9_gui })

-- ---------------------------------------------------------------------------
-- HTML
-- ---------------------------------------------------------------------------
-- Vim syntax
hi("htmlScriptTag", { fg = nord.nord9_gui })
hi("htmlHead", { fg = nord.nord9_gui })
hi("htmlTag", { fg = nord.nord9_gui })
hi("htmlEndTag", { fg = nord.nord9_gui })
hi("htmlTagName", { fg = nord.nord9_gui })
hi("htmlSpecialTagName", { fg = nord.nord9_gui })

-- Tree-sitter
hi("@constant.html", { fg = nord.nord6_gui })
hi("@operator.html", { fg = nord.nord13_gui })
hi("@string.html", { fg = nord.nord14_gui })
hi("@string.special.url.html", { fg = nord.nord13_gui })
hi("@tag.attribute.html", { fg = special.sea, bold = true })
hi("@tag.delimiter.html", { link = "@tag.html" })
hi("@tag.html", { fg = nord.nord9_gui })
hi("@text.html", { fg = nord.nord4_gui })
hi("@text.uri.html", { fg = nord.nord14_gui })
hi("@markup.link.url.html", { fg = nord.nord14_gui })

-- ---------------------------------------------------------------------------
-- CSS
-- ---------------------------------------------------------------------------
-- Vim syntax
hi("cssColor", { fg = nord.nord9_gui })
hi("cssCommonAttr", { fg = nord.nord9_gui })
hi("cssFlexibleBoxAttr", { fg = nord.nord9_gui })
hi("cssFontAttr", { fg = nord.nord9_gui })
hi("cssFunction", { fg = nord.nord8_gui })
hi("cssMediaAttr", { fg = nord.nord9_gui })
hi("cssMultiColumnAttr", { fg = nord.nord9_gui })
hi("cssPositioningAttr", { fg = nord.nord9_gui })
hi("cssPseudoClassId", { fg = nord.nord13_gui })
hi("cssTextAttr", { fg = nord.nord9_gui })
hi("cssTransitionAttr", { fg = nord.nord9_gui })
hi("cssUIAttr", { fg = nord.nord9_gui })

-- Additional syntax groups
hi("cssDefinition", { fg = nord.nord12_gui })
hi("cssAttrRegion", { fg = nord.nord14_gui })
hi("cssNoise", { fg = nord.nord11_gui })

-- Tree-sitter
hi("@attribute.css", { fg = nord.nord13_gui })
hi("@property.css", { fg = nord.nord4_gui, bold = true })
hi("@punctuation.bracket.css", { fg = nord.nord9_gui })
hi("@punctuation.delimiter.css", { fg = nord.nord13_gui })
hi("@tag.css", { fg = nord.nord9_gui })
hi("@type.css", { fg = nord.nord8_gui })
hi("@variable.css", { fg = special.sea })
hi("@function.css", { fg = nord.nord8_gui })
hi("@string.css", { fg = nord.nord14_gui })
hi("@tag.attribute.css", { fg = nord.nord13_gui })

-- ---------------------------------------------------------------------------
-- Vimdoc
-- ---------------------------------------------------------------------------
hi("@text.literal.vimdoc", { fg = nord.nord8_gui })
hi("@markup.raw.vimdoc", { fg = nord.nord8_gui })

hi("@text.literal.block.vimdoc", { fg = nord.nord8_gui, bold = true })
hi("@markup.raw.block.vimdoc", { fg = nord.nord8_gui, bold = true })

hi("@text.title.1.vimdoc", { fg = nord.nord9_gui })
hi("@text.title.2.vimdoc", { fg = nord.nord9_gui })
hi("@text.title.3.vimdoc", { fg = nord.nord9_gui })
hi("@text.title.4.vimdoc", { fg = nord.nord8_gui })

hi("@markup.heading.1.vimdoc", { fg = nord.nord9_gui })
hi("@markup.heading.2.vimdoc", { fg = nord.nord9_gui })
hi("@markup.heading.3.vimdoc", { fg = nord.nord9_gui })
hi("@markup.heading.4.vimdoc", { fg = nord.nord8_gui })

hi("@text.reference.vimdoc", { fg = nord.nord8_gui })
hi("@markup.link.vimdoc", { fg = nord.nord8_gui })

hi("@text.uri.vimdoc", { fg = nord.nord14_gui, underline = true, sp = nord.nord14_gui, })
hi("@markup.link.url.vimdoc", { fg = nord.nord14_gui, underline = true, sp = nord.nord14_gui, })
hi("@label.vimdoc", { fg = nord.nord13_gui })
hi("@parameter.vimdoc", { fg = nord.nord8_gui })
hi("@variable.parameter.vimdoc", { fg = nord.nord8_gui })
hi("@conceal.vimdoc", { fg = nord.nord0_gui })

-- ---------------------------------------------------------------------------
-- Git Config
-- ---------------------------------------------------------------------------
hi("@property.git_config", { fg = nord.nord8_gui })
hi("@type.git_config", { fg = nord.nord9_gui })
hi("@string.git_config", { fg = nord.nord14_gui })
hi("@operator.git_config", { fg = nord.nord13_gui })

-- ---------------------------------------------------------------------------
-- Git Ignore
-- ---------------------------------------------------------------------------
hi("@string.special.path.gitignore", { link = "Comment" })
hi("@punctuation.delimiter.gitignore", { link = "Comment" })

-- ---------------------------------------------------------------------------
-- Bash
-- ---------------------------------------------------------------------------
hi("@variable.bash", { fg = nord.nord4_gui })
hi("@variable.parameter.bash", { fg = nord.nord8_gui, bold = true })
hi("@parameter.bash", { fg = nord.nord8_gui })
hi("@operator.bash", { fg = special.sea })
hi("@constant.bash", { fg = nord.nord4_gui })

hi("@string.regex.bash", { fg = nord.nord13_gui })
hi("@string.regexp.bash", { fg = special.sea })

hi("@function.call.bash", { fg = special.sea })
hi("@function.builtin.bash", { fg = special.sea })

hi("@punctuation.special.bash", { fg = nord.nord8_gui })
hi("@punctuation.delimiter.bash", { fg = nord.nord8_gui })

-- ---------------------------------------------------------------------------
-- Markdown
-- ---------------------------------------------------------------------------
-- Labels and URLs
hi("@_label.markdown", { fg = special.sea, bold = true })
hi("@_url.markdown_inline", { fg = nord.nord14_gui })
hi("@label.markdown", { fg = special.sea, bold = true })

-- LSP
hi("@lsp.type.class.markdown", { fg = nord.nord8_gui, bg = nord.nord0_gui, bold = true, })

-- Headings
hi("@markup.heading", { fg = nord.nord8_gui, sp = nord.nord9_gui, bold = true, })
hi("@text.title.markdown", { fg = nord.nord4_gui })

-- Inline formatting
hi("@markup.italic.markdown_inline", { fg = nord.nord9_gui, italic = true, })
hi("@markup.strong.markdown_inline", { fg = nord.nord8_gui, bold = true, })
hi("@text.emphasis.markdown_inline", { fg = nord.nord9_gui, italic = true, })
hi("@text.strong.markdown_inline", { fg = special.sea, bold = true, })
hi("@text.strike.markdown_inline", { fg = nord.nord9_gui, strikethrough = true, })
hi("@markup.strikethrough.markdown_inline", { fg = nord.nord9_gui, strikethrough = true, })

-- Links
hi("@markup.link.label.markdown_inline", { fg = nord.nord8_gui })
hi("@markup.link.markdown_inline", { fg = nord.nord4_gui })
hi("@markup.link.url.markdown_inline", { link = "Underlined" })
hi("@text.reference.markdown", { fg = nord.nord14_gui, italic = true, })
hi("@markup.link.markdown", { fg = nord.nord14_gui, italic = true, })
hi("@text.reference.markdown_inline", { fg = nord.nord8_gui })
hi("@text.uri.markdown_inline", { link = "Underlined" })
hi("markdownUrl", { link = "Underlined" })

-- Lists
hi("@markup.list.markdown", { fg = nord.nord13_gui })

-- Raw / code blocks
hi("@markup.raw.block.markdown", { fg = nord.nord14_gui })
hi("@markup.raw.markdown_inline", { fg = nord.nord8_gui })
hi("@text.literal.block.markdown", { fg = nord.nord14_gui })
hi("@text.literal.markdown", { fg = nord.nord13_gui })
hi("@markup.raw.markdown", { fg = nord.nord13_gui })
hi("@text.literal.markdown_inline", { fg = nord.nord14_gui })

-- Quotes
hi("@text.quote.markdown", { fg = nord.nord3_gui })
hi("@markup.quote.markdown", { fg = nord.nord3_gui })

-- Conceal and spell
hi("@conceal.markdown_inline", { fg = nord.nord13_gui })
hi("@nospell.markdown_inline", { fg = nord.nord14_gui })

-- Punctuation
hi("@punctuation.bracket.markdown_inline", { fg = nord.nord4_gui })
hi("@punctuation.delimiter.markdown", { fg = nord.nord13_gui })
hi("@punctuation.delimiter.markdown_inline", { fg = nord.nord13_gui })
hi("@punctuation.special.markdown", { fg = nord.nord13_gui })

-- Checked / unchecked task lists
hi("@text.todo.checked.markdown", { fg = nord.nord14_gui })
hi("@markup.list.checked.markdown", { fg = nord.nord14_gui })

hi("@text.todo.unchecked.markdown", { fg = nord.nord13_gui })
hi("@markup.list.unchecked.markdown", { fg = nord.nord13_gui })

-- ---------------------------------------------------------------------------
-- XML
-- ---------------------------------------------------------------------------
hi("@tag.xml", { fg = nord.nord14_gui })
hi("@string.xml", { fg = nord.nord14_gui })
hi("@tag.attribute.xml", { fg = nord.nord13_gui })
hi("@tag.delimiter.xml", { fg = special.sea })
hi("@punctuation.delimiter.xml", { fg = nord.nord14_gui })

-- ---------------------------------------------------------------------------
-- YAML
-- ---------------------------------------------------------------------------
-- Tree-sitter
hi("@field.yaml", { fg = nord.nord13_gui })
hi("@variable.member.yaml", { fg = nord.nord13_gui })
hi("@type.yaml", { fg = nord.nord4_gui, bold = true })
hi("@number.yaml", { fg = nord.nord15_gui })
hi("@property.yaml", { fg = special.sea })
hi("@string.yaml", { fg = nord.nord14_gui })
hi("@comment.yaml", { link = "Comment" })
hi("@label.yaml", { fg = nord.nord13_gui })
hi("@spell.yaml", { fg = nord.nord3_gui })

hi("@punctuation.delimiter.yaml", { fg = nord.nord13_gui })
hi("@punctuation.special.yaml", { fg = nord.nord8_gui, bold = true })
hi("@constant.builtin.yaml", { fg = nord.nord9_gui })

-- Vim syntax / Tree-sitter compatibility
hi("yamlBool", { fg = nord.nord9_gui })
hi("yamlDocumentStart", { fg = nord.nord9_gui })
hi("yamlKey", { fg = nord.nord13_gui })
hi("yamlTSField", { fg = nord.nord11_gui })
hi("yamlTSPunctSpecial", { fg = nord.nord11_gui })
hi("yamlTSString", { fg = nord.nord14_gui })
hi("yamlPlainScalar", { fg = nord.nord14_gui })
hi("yamlBlockMappingKey", { fg = special.sea })

-- ---------------------------------------------------------------------------
-- JSON
-- ---------------------------------------------------------------------------
-- Tree-sitter
hi("@label.json", { fg = nord.nord14_gui })
hi("@property.json", { fg = special.sea })
hi("@string.json", { fg = nord.nord14_gui })
hi("@string.escape.json", { fg = nord.nord13_gui })
hi("@conceal.json", { fg = nord.nord4_gui, bold = true })
hi("@number.json", { fg = nord.nord15_gui })
hi("@punctuation.delimiter.json", { fg = nord.nord4_gui })
hi("@punctuation.bracket.json", { fg = nord.nord4_gui })

-- jsonls
hi("jsonKeyword", { fg = nord.nord14_gui, bold = true })
hi("jsonString", { fg = nord.nord14_gui, bold = true })
hi("jsonQuote", { fg = nord.nord4_gui })

-- ---------------------------------------------------------------------------
-- TOML
-- ---------------------------------------------------------------------------
hi("@comment.toml", { link = "Comment" })
hi("@type.toml", { fg = special.sea })
hi("@property.toml", { fg = nord.nord4_gui })
hi("@number.toml", { fg = nord.nord15_gui })
hi("@string.special.toml", { fg = nord.nord13_gui })
hi("@string.toml", { fg = nord.nord14_gui })
hi("@operator.toml", { fg = nord.nord13_gui })
hi("@punctuation.bracket.toml", { fg = nord.nord4_gui })
