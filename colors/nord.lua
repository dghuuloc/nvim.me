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
local function is_enabled(value)
  return value == true or value == 1
end

local function is_disabled(value)
  return value == false or value == 0
end

local config = {
  -- General
  contrast = is_enabled(vim.g.nord_contrast),
  cursorline_transparent = is_enabled(vim.g.nord_cursorline_transparent),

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


-- hi(group, guifg, guibg, ctermfg, ctermbg, attr, guisp)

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

