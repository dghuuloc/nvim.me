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

vim.g.colors_name = "nord"

-- ---------------------------------------------------------------------------
-- Palette
-- ---------------------------------------------------------------------------
local nord = {
  -- Polar Night
  nord0_gui  = "#2E3440",
  nord1_gui  = "#3B4252",
  nord2_gui  = "#434C5E",
  nord3_gui  = "#4C566A",
  nord3_gui_ = "#616E88",

  --snow_storm
  nord4_gui  = "#D8DEE9",
  nord5_gui  = "#E5E9F0",
  nord6_gui  = "#ECEFF4",

  -- frost
  nord7_gui  = "#8FBCBB",
  nord8_gui  = "#88C0D0",
  nord9_gui  = "#81A1C1",
  nord10_gui = "#5E81AC",

  --aurora
  nord11_gui = "#BF616A",
  nord12_gui = "#D08770",
  nord13_gui = "#EBCB8B",
  nord14_gui = "#A3BE8C",
  nord15_gui = "#B48EAD",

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

-- Configuration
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
-- Derived Colors
-- ---------------------------------------------------------------------------

-- Enable contrast sidebars, floating windows and popup menus.
if config.contrast then
  nord.sidebar = nord.nord1_gui
  nord.float = nord.nord1_gui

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

  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = { "packer", "qf" },
    command = "setlocal winhighlight=Normal:NormalFloat,SignColumn:NormalFloat",
  })

else
  nord.sidebar = nord.nord0_gui
  nord.float = nord.nord0_gui
end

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

local italic_default =
  vim.fn.has("gui_running") == 1 or vim.env.TERM_ITALICS == "true"

local function is_enabled(value, default)
  if value == nil then
    value = default
  end

  return value ~= 0 and value ~= false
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
hi("ColorColumn", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term })
hi("Cursor", { fg = nord.nord0_gui, bg = nord.nord4_gui, ctermbg = "NONE" })
hi("CursorLine", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("Error", {fg = nord.nord4_gui, bg = nord.nord11_gui, ctermbg = nord.nord11_term, })
hi("iCursor", { fg = nord.nord0_gui, bg = nord.nord4_gui, ctermbg = "NONE", })
hi("LineNr", { fg = nord.nord3_gui, bg = "NONE", ctermfg = nord.nord3_term, ctermbg = "NONE", })
hi("MatchParen", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, })
hi("NonText", { fg = nord.nord2_gui, ctermfg = nord.nord3_term, })
hi("Normal", { fg = nord.nord4_gui, bg = nord.nord0_gui, ctermfg = "NONE", ctermbg = "NONE", })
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
hi("LspReferenceText", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceRead", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("LspReferenceWrite", { bg = nord.nord3_gui, ctermbg = nord.nord3_term, })

-- Neovim LspSignatureHelp
hi("LspSignatureActiveParameter", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, underline = config.underline, cterm = { underline = config.underline, }, })

-- Gutter
hi("CursorColumn", { bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, })
if config.cursor_line_number_background == false then
  hi("CursorLineNr", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })
else
  hi("CursorLineNr", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
end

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

if config.uniform_status_lines == false then
  hi("StatusLine", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })
  hi("StatusLineNC", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
  hi("StatusLineTerm", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })
  hi("StatusLineTermNC", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
else
  hi("StatusLine", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })
  hi("StatusLineNC", { fg = nord.nord4_gui, bg = nord.nord3_gui, ctermfg = "NONE", ctermbg = nord.nord3_term, attr = "NONE", })
  hi("StatusLineTerm", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })
  hi("StatusLineTermNC", { fg = nord.nord4_gui, bg = nord.nord3_gui, ctermfg = "NONE", ctermbg = nord.nord3_term, attr = "NONE", })
end

hi("WarningMsg", { fg = nord.nord0_gui, bg = nord.nord13_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord13_term, })
hi("WildMenu", { fg = nord.nord8_gui, bg = nord.nord1_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord1_term, })

-- Search
hi("IncSearch", { fg = nord.nord6_gui, bg = nord.nord10_gui, ctermfg = nord.nord6_term, ctermbg = nord.nord10_term, underline = config.underline, cterm = { underline = config.underline }, })
hi("Search", { fg = nord.nord1_gui, bg = nord.nord8_gui, ctermfg = nord.nord1_term, ctermbg = nord.nord8_term, attr = "NONE", })

-- Tabs
hi("TabLine", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("TabLineFill", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermfg = "NONE", ctermbg = nord.nord1_term, attr = "NONE", })
hi("TabLineSel", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, attr = "NONE", })

-- Window
hi("Title", { fg = nord.nord4_gui, ctermfg = "NONE", attr = "NONE", })

if config.bold_vertical_split_line == false then
  hi("VertSplit", { fg = nord.nord2_gui, bg = nord.nord0_gui, ctermfg = nord.nord3_term, ctermbg = "NONE", attr = "NONE", })
else
  hi("VertSplit", { fg = nord.nord2_gui, bg = nord.nord1_gui, ctermfg = nord.nord3_term, ctermbg = nord.nord1_term, attr = "NONE", })
end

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
hi("asciidocAttributeRef", { link = "markdownH1" })
hi("asciidocBackslash", { link = "Keyword" })
hi("asciidocMacro", { link = "Keyword" })
hi("asciidocQuotedBold", { link = "Bold" })
hi("asciidocQuotedEmphasized", { link = "Italic" })
hi("asciidocQuotedMonospaced2", { link = "asciidocQuotedMonospaced" })
hi("asciidocQuotedUnconstrainedBold", { link = "asciidocQuotedBold" })
hi("asciidocQuotedUnconstrainedEmphasized", { link = "asciidocQuotedEmphasized" })
hi("asciidocURL", { link = "markdownLinkText" })

-- AWK
hi("awkCharClass", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("awkPatterns", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, bold = config.bold, cterm = { bold = config.bold }, })

-- AWK Links
hi("awkArrayElement", { link = "Identifier" })
hi("awkBoolLogic", { link = "Keyword" })
hi("awkBrktRegExp", { link = "SpecialChar" })
hi("awkComma", { link = "Delimiter" })
hi("awkExpression", { link = "Keyword" })
hi("awkFieldVars", { link = "Identifier" })
hi("awkLineSkip", { link = "Keyword" })
hi("awkOperator", { link = "Operator" })
hi("awkRegExp", { link = "SpecialChar" })
hi("awkSearch", { link = "Keyword" })
hi("awkSemicolon", { link = "Delimiter" })
hi("awkSpecialCharacter", { link = "SpecialChar" })
hi("awkSpecialPrintf", { link = "SpecialChar" })
hi("awkVariables", { link = "Identifier" })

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
hi("dtBooleanKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("dtExecKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("dtLocaleKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("dtNumericKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("dtTypeKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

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

-- Go
hi("goBuiltins", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("goConstants", { link = "Keyword" })

-- Go
hi("gomodVersion", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("gomodGoVersion", { fg = nord.nord8_gui, ctermfg = nord.nord8_term })

-- Help
hi("helpBar", { fg = nord.nord3_gui, ctermfg = nord.nord3_term })
hi("helpHyperTextJump", {
  fg = nord.nord8_gui,
  ctermfg = nord.nord8_term,
  underline = config.underline,
  cterm = { underline = config.underline },
})

-- HTML
hi("htmlArg", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("htmlLink", {
  fg = nord.nord4_gui,
  attr = "NONE",
  sp = "NONE",
})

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

-- Lua Links
hi("luaFunc", { link = "Function" })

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

-- Markdown Links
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

-- Perl
hi("perlPackageDecl", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- PHP
hi("phpClasses", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("phpDocTags", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- PHP Links
hi("phpDocCustomTags", { link = "phpDocTags" })
hi("phpMemberSelector", { link = "Keyword" })

-- POD
hi("podCmdText", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("podVerbatimLine", { fg = nord.nord4_gui, ctermfg = "NONE", })

-- POD Links
hi("podFormat", { link = "Keyword" })

-- Python Links
hi("pythonBuiltin", { link = "Type" })
hi("pythonEscape", { link = "SpecialChar" })

-- Ruby
hi("rubyConstant", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("rubySymbol", { fg = nord.nord6_gui, ctermfg = nord.nord6_term, bold = config.bold, cterm = { bold = config.bold }, })

-- Ruby Links
hi("rubyAttribute", { link = "Identifier" })
hi("rubyBlockParameterList", { link = "Operator" })
hi("rubyInterpolationDelimiter", { link = "Keyword" })
hi("rubyKeywordAsMethod", { link = "Function" })
hi("rubyLocalVariableOrMethod", { link = "Function" })
hi("rubyPseudoVariable", { link = "Keyword" })
hi("rubyRegexp", { link = "SpecialChar" })

-- Rust
hi("rustAttribute", { fg = nord.nord10_gui, ctermfg = nord.nord10_term })
hi("rustEnum", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustMacro", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustModPath", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("rustPanic", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("rustTrait", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, italic = config.italic, cterm = { italic = config.italic }, })

-- Rust Links
hi("rustCommentLineDoc", { link = "Comment" })
hi("rustDerive", { link = "rustAttribute" })
hi("rustEnumVariant", { link = "rustEnum" })
hi("rustEscape", { link = "SpecialChar" })
hi("rustQuestionMark", { link = "Keyword" })

-- Sass
hi("sassClass", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("sassId", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, underline = config.underline, cterm = { underline = config.underline }, })

-- Sass Links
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

-- SQL Links
hi("sqlKeyword", { link = "Keyword" })
hi("sqlSpecial", { link = "Keyword" })

-- Vim
hi("vimAugroup", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("vimMapRhs", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("vimNotation", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- Vim Links
hi("vimFunc", { link = "Function" })
hi("vimFunction", { link = "Function" })
hi("vimUserFunc", { link = "Function" })

-- XML
hi("xmlAttrib", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })
hi("xmlCdataStart", { fg = nord.nord3_gui_bright, ctermfg = nord.nord3_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("xmlNamespace", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- XML Links
hi("xmlAttribPunct", { link = "Delimiter" })
hi("xmlCdata", { link = "Comment" })
hi("xmlCdataCdata", { link = "xmlCdataStart" })
hi("xmlCdataEnd", { link = "xmlCdataStart" })
hi("xmlEndTag", { link = "xmlTagName" })
hi("xmlProcessingDelim", { link = "Keyword" })
hi("xmlTagName", { link = "Keyword" })

-- YAML
hi("yamlBlockMappingKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term })

-- YAML Links
hi("yamlBool", { link = "Keyword" })
hi("yamlDocumentStart", { link = "Keyword" })

--[[
  ALE
  w0rp/ale
]]
hi("ALEWarningSign", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("ALEErrorSign", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("ALEWarning", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, undercurl = true, cterm = { underline = config.underline }, })
hi("ALEError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, undercurl = true, cterm = { underline = config.underline }, })

--[[
  Coc
  neoclide/coc.nvim
]]
hi("CocWarningHighlight", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, undercurl = true, cterm = { underline = config.underline }, })
hi("CocErrorHighlight", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, undercurl = true, cterm = { underline = config.underline }, })
hi("CocWarningSign", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("CocErrorSign", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("CocInfoSign", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("CocHintSign", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })

-- Neovim
if vim.fn.has("nvim") == 1 then
  -- LSP
  hi("LspCodeLens", { fg = nord.nord3_gui_bright, ctermfg = nord.nord3_term, })

  if vim.fn.has("nvim-0.5") == 1 then
    hi("LspDiagnosticsDefaultWarning", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
    hi("LspDiagnosticsDefaultError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
    hi("LspDiagnosticsDefaultInformation", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
    hi("LspDiagnosticsDefaultHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })
    hi("LspDiagnosticsUnderlineWarning", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, undercurl = true, cterm = { underline = config.underline }, })
    hi("LspDiagnosticsUnderlineError", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, undercurl = true, cterm = { underline = config.underline }, })
    hi("LspDiagnosticsUnderlineInformation", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, undercurl = true, cterm = { underline = config.underline }, })
    hi("LspDiagnosticsUnderlineHint", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, undercurl = true, cterm = { underline = config.underline }, })
  end

  -- Gitsigns
  hi("GitSignsCurrentLineBlame", { link = "Comment" })
end

--[[
  GitGutter
  airblade/vim-gitgutter
]]
hi("GitGutterAdd", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("GitGutterChange", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("GitGutterChangeDelete", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("GitGutterDelete", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })

--[[
  Signify
  mhinz/vim-signify
]]
hi("SignifySignAdd", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })
hi("SignifySignChange", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("SignifySignChangeDelete", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("SignifySignDelete", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })

--[[
  Sneak
  justinmk/vim-sneak
]]
hi("Sneak", { link = "Search" })

--[[
  fugitive.vim
  tpope/vim-fugitive
]]
hi("gitcommitDiscardedFile", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("gitcommitUntrackedFile", { fg = nord.nord11_gui, ctermfg = nord.nord11_term, })
hi("gitcommitSelectedFile", { fg = nord.nord14_gui, ctermfg = nord.nord14_term, })

--[[
  jedi-vim
  davidhalter/jedi-vim
]]
hi("jediFunction", { fg = nord.nord4_gui, bg = nord.nord3_gui, ctermbg = nord.nord3_term, })
hi("jediFat", { fg = nord.nord8_gui, bg = nord.nord3_gui, ctermfg = nord.nord8_term, ctermbg = nord.nord3_term, underline = config.underline, bold = config.bold, cterm = { underline = config.underline, bold = config.bold, }, })

--[[
  NERDTree
  scrooloose/nerdtree
]]
hi("NERDTreeExecFile", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("NERDTreeDirSlash", { link = "Keyword" })
hi("NERDTreeHelp", { link = "Comment" })

--[[
  CtrlP
  ctrlpvim/ctrlp.vim
]]
hi("CtrlPMatch", { link = "Keyword" })
hi("CtrlPBufferHid", { link = "Normal" })

--[[
  vim-clap
  liuchengxu/vim-clap
]]
hi("ClapDir", { fg = nord.nord4_gui, })
hi("ClapDisplay", { fg = nord.nord4_gui, bg = nord.nord1_gui, ctermbg = nord.nord1_term, })
hi("ClapFile", { fg = nord.nord4_gui, ctermbg = "NONE", })
hi("ClapMatches", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("ClapNoMatchesFound", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })
hi("ClapSelected", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("ClapSelectedSign", { fg = nord.nord9_gui, ctermfg = nord.nord9_term, })

local clap_matches = {
  { nord.nord8_gui, nord.nord8_term },
  { nord.nord9_gui, nord.nord9_term },
  { nord.nord10_gui, nord.nord10_term },
}

for i = 1, 12 do
  local color = clap_matches[(i - 1) % #clap_matches + 1]

  hi("ClapMatches" .. i, { fg = color[1], ctermfg = color[2], })
  hi("ClapFuzzyMatches" .. i, { fg = color[1], ctermfg = color[2], })
end

hi("ClapCurrentSelection", { link = "PmenuSel" })
hi("ClapCurrentSelectionSign", { link = "ClapSelectedSign" })
hi("ClapInput", { link = "Pmenu" })
hi("ClapPreview", { link = "Pmenu" })
hi("ClapProviderAbout", { link = "ClapDisplay" })
hi("ClapProviderColon", { link = "Type" })
hi("ClapProviderId", { link = "Type" })

--[[
  vim-indent-guides
  nathanaelkane/vim-indent-guides
]]
hi("IndentGuidesEven", { bg = nord.nord1_gui, ctermbg = nord.nord1_term, })
hi("IndentGuidesOdd", { bg = nord.nord2_gui, ctermbg = nord.nord3_term, })

--[[
  vim-plug
  junegunn/vim-plug
]]
hi("plugDeleted", { fg = nord.nord11_gui, ctermbg = nord.nord11_term, })

--[[
  vim-signature
  kshenoy/vim-signature
]]
hi("SignatureMarkText", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })

--[[
  vim-startify
  mhinz/vim-startify
]]
hi("StartifyFile", { fg = nord.nord6_gui, ctermfg = nord.nord6_term, })
hi("StartifyFooter", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("StartifyHeader", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })
hi("StartifyNumber", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("StartifyPath", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, })

hi("StartifyBracket", { link = "Delimiter" })
hi("StartifySlash", { link = "Normal" })
hi("StartifySpecial", { link = "Comment" })

--[[
  Haskell
  neovimhaskell/haskell-vim
]]
hi("haskellPreProc", { fg = nord.nord10_gui, ctermfg = nord.nord10_term, })
hi("haskellType", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("haskellPragma", { link = "haskellPreProc" })

--[[
  JavaScript
  pangloss/vim-javascript
]]
hi("jsGlobalNodeObjects", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, italic = config.italic, cterm = { italic = config.italic }, })

hi("jsBrackets", { link = "Delimiter" })
hi("jsFuncCall", { link = "Function" })
hi("jsFuncParens", { link = "Delimiter" })
hi("jsThis", { link = "Keyword" })
hi("jsNoise", { link = "Delimiter" })
hi("jsPrototype", { link = "Keyword" })
hi("jsRegexpString", { link = "SpecialChar" })

--[[
  Pandoc
  vim-pandoc/vim-pandoc-syntax
]]
hi("pandocDefinitionBlockTerm", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, italic = config.italic, cterm = { italic = config.italic }, })
hi("pandocTableDelims", { fg = nord.nord3_gui, ctermfg = nord.nord3_term, })

hi("pandocAtxHeader", { link = "markdownH1" })
hi("pandocBlockQuote", { link = "markdownBlockquote" })
hi("pandocCiteAnchor", { link = "Operator" })
hi("pandocCiteKey", { link = "pandocReferenceLabel" })
hi("pandocDefinitionBlockMark", { link = "Operator" })
hi("pandocEmphasis", { link = "markdownItalic" })
hi("pandocFootnoteID", { link = "pandocReferenceLabel" })
hi("pandocFootnoteIDHead", { link = "markdownLinkDelimiter" })
hi("pandocFootnoteIDTail", { link = "pandocFootnoteIDHead" })
hi("pandocGridTableDelims", { link = "pandocTableDelims" })
hi("pandocGridTableHeader", { link = "pandocTableDelims" })
hi("pandocOperator", { link = "Operator" })
hi("pandocPipeTableDelims", { link = "pandocTableDelims" })
hi("pandocReferenceDefinition", { link = "pandocReferenceLabel" })
hi("pandocReferenceLabel", { link = "markdownLinkText" })
hi("pandocReferenceURL", { link = "markdownUrl" })
hi("pandocSimpleTableHeader", { link = "pandocAtxHeader" })
hi("pandocStrong", { link = "markdownBold" })
hi("pandocTableHeaderWord", { link = "pandocAtxHeader" })
hi("pandocUListItemBullet", { link = "Operator" })

--[[
  Tree-sitter
  nvim-treesitter/nvim-treesitter
]]
if vim.fn.has("nvim") == 1 then
  hi("TSAnnotation", { link = "Annotation" })
  hi("TSConstBuiltin", { link = "Constant" })
  hi("TSConstructor", { link = "Function" })
  hi("TSEmphasis", { link = "Italic" })
  hi("TSFuncBuiltin", { link = "Function" })
  hi("TSFuncMacro", { link = "Function" })
  hi("TSStringRegex", { link = "SpecialChar" })
  hi("TSStrong", { link = "Bold" })
  hi("TSStructure", { link = "Structure" })
  hi("TSTagDelimiter", { link = "TSTag" })
  hi("TSUnderline", { link = "Underline" })
  hi("TSVariable", { link = "Variable" })
  hi("TSVariableBuiltin", { link = "Keyword" })
end

--[[
  TypeScript
  HerringtonDarkholme/yats.vim
]]
hi("typescriptBOMWindowMethod", { fg = nord.nord8_gui, ctermfg = nord.nord8_term, italic = config.italic, cterm = { italic = config.italic }, })
hi("typescriptClassName", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("typescriptDecorator", { fg = nord.nord12_gui, ctermfg = nord.nord12_term, })
hi("typescriptInterfaceName", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, bold = config.bold, cterm = { bold = config.bold }, })
hi("typescriptRegexpString", { fg = nord.nord13_gui, ctermfg = nord.nord13_term, })

-- TypeScript JSX
hi("tsxAttrib", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })

hi("typescriptOperator", { link = "Operator" })
hi("typescriptBinaryOp", { link = "Operator" })
hi("typescriptAssign", { link = "Operator" })
hi("typescriptMember", { link = "Identifier" })
hi("typescriptDOMStorageMethod", { link = "Identifier" })
hi("typescriptArrowFuncArg", { link = "Identifier" })
hi("typescriptGlobal", { link = "typescriptClassName" })
hi("typescriptBOMWindowProp", { link = "Function" })
hi("typescriptArrowFuncDef", { link = "Function" })
hi("typescriptAliasDeclaration", { link = "Function" })
hi("typescriptPredefinedType", { link = "Type" })
hi("typescriptTypeReference", { link = "typescriptClassName" })
hi("typescriptTypeAnnotation", { link = "Structure" })
hi("typescriptDocNamedParamType", { link = "SpecialComment" })
hi("typescriptDocNotation", { link = "Keyword" })
hi("typescriptDocTags", { link = "Keyword" })
hi("typescriptImport", { link = "Keyword" })
hi("typescriptExport", { link = "Keyword" })
hi("typescriptTry", { link = "Keyword" })
hi("typescriptVariable", { link = "Keyword" })
hi("typescriptBraces", { link = "Normal" })
hi("typescriptObjectLabel", { link = "Normal" })
hi("typescriptCall", { link = "Normal" })
hi("typescriptClassHeritage", { link = "typescriptClassName" })
hi("typescriptFuncTypeArrow", { link = "Structure" })
hi("typescriptMemberOptionality", { link = "Structure" })
hi("typescriptNodeGlobal", { link = "typescriptGlobal" })
hi("typescriptTypeBrackets", { link = "Structure" })
hi("tsxEqual", { link = "Operator" })
hi("tsxIntrinsicTagName", { link = "htmlTag" })
hi("tsxTagName", { link = "tsxIntrinsicTagName" })

--[[
  Markdown
  plasticboy/vim-markdown
]]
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

--[[
  PHP
  StanAngeloff/php.vim
]]
hi("phpClass", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
hi("phpClassImplements", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, bold = config.bold, cterm = { bold = config.bold }, })

hi("phpClassExtends", { link = "phpClass" })
hi("phpFunction", { link = "Function" })
hi("phpMethod", { link = "Function" })
hi("phpUseClass", { link = "phpClass" })

--[[
  Vimwiki
  vimwiki/vimwiki
]]
if not vim.g.vimwiki_hl_headers or vim.g.vimwiki_hl_headers == 0 then
  for i = 1, 6 do
    hi("VimwikiHeader" .. i, {
      fg = nord.nord8_gui,
      ctermfg = nord.nord8_term,
      bold = config.bold,
      cterm = { bold = config.bold },
    })
  end
else
  local vimwiki_hcolor_guifg = {
    nord.nord7_gui,
    nord.nord8_gui,
    nord.nord9_gui,
    nord.nord10_gui,
    nord.nord14_gui,
    nord.nord15_gui,
  }

  local vimwiki_hcolor_ctermfg = {
    nord.nord7_term,
    nord.nord8_term,
    nord.nord9_term,
    nord.nord10_term,
    nord.nord14_term,
    nord.nord15_term,
  }

  for i = 1, 6 do
    hi("VimwikiHeader" .. i, {
      fg = vimwiki_hcolor_guifg[i],
      ctermfg = vimwiki_hcolor_ctermfg[i],
      bold = config.bold,
      cterm = { bold = config.bold },
    })
  end
end

hi("VimwikiLink", {
  fg = nord.nord8_gui,
  ctermfg = nord.nord8_term,
  underline = config.underline,
  cterm = { underline = config.underline },
})

hi("VimwikiHeaderChar", { link = "markdownHeadingDelimiter" })
hi("VimwikiHR", { link = "Keyword" })
hi("VimwikiList", { link = "markdownListMarker" })

--[[
  YAML
  stephpy/vim-yaml
]]
hi("yamlKey", { fg = nord.nord7_gui, ctermfg = nord.nord7_term, })
