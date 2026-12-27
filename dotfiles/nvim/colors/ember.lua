-- Ember colour scheme for Neovim (palette: ../../ember/README.md).
-- Syntax colours match the Zed theme (../../zed/themes/ember.json).
vim.cmd("highlight clear")
vim.g.colors_name = "ember"
vim.o.background = "dark"
vim.o.termguicolors = true

local c = {
  black = "#000000", base = "#0a0a0a", surface = "#120f0e", raised = "#1c1817",
  hover = "#242020", border = "#2a2524", border_hi = "#3a3433",
  faint = "#6f6e6e", muted = "#989898", fg = "#e7e7e7", bright = "#f8f8f8",
  accent = "#d2b5ab", accent_hi = "#ffe6d5", rose = "#8f6f6e", blood = "#483938",
  red = "#c25b56", amber = "#c9a26b", green = "#8fa98a",
  -- terminal extras (kitty/ember.conf)
  blue = "#7d8fa3", cyan = "#7fa3a0", pink = "#b48a89",
}
-- Tinted backgrounds for diffs and diagnostics (colour at ~10% over base).
local tint = { red = "#1f1211", amber = "#1f1a12", green = "#151a14", blue = "#13161a" }

local function hl(group, spec) vim.api.nvim_set_hl(0, group, spec) end
local function link(group, to) vim.api.nvim_set_hl(0, group, { link = to }) end

-- ---- editor UI ---------------------------------------------------------------
hl("Normal",       { fg = c.fg, bg = c.base })
hl("NormalNC",     { fg = c.fg, bg = c.base })
hl("NormalFloat",  { fg = c.fg, bg = c.surface })
hl("FloatBorder",  { fg = c.border_hi, bg = c.surface })
hl("FloatTitle",   { fg = c.faint, bg = c.surface, bold = true })
hl("FloatFooter",  { fg = c.faint, bg = c.surface })
hl("WinSeparator", { fg = c.border, bg = c.base })
hl("EndOfBuffer",  { fg = c.base })
hl("NonText",      { fg = c.border_hi })
hl("Whitespace",   { fg = c.border_hi })
hl("SpecialKey",   { fg = c.border_hi })
hl("Conceal",      { fg = c.faint })

hl("Cursor",       { fg = c.black, bg = c.accent })
hl("lCursor",      { fg = c.black, bg = c.accent })
hl("TermCursor",   { fg = c.black, bg = c.accent })
hl("CursorLine",   { bg = c.raised })
hl("CursorColumn", { bg = c.raised })
hl("ColorColumn",  { bg = c.surface })
hl("LineNr",       { fg = c.border_hi })
hl("LineNrAbove",  { fg = c.border_hi })
hl("LineNrBelow",  { fg = c.border_hi })
hl("CursorLineNr", { fg = c.accent, bold = true })
hl("SignColumn",   { bg = c.base })
hl("FoldColumn",   { fg = c.faint, bg = c.base })
hl("Folded",       { fg = c.muted, bg = c.surface })

hl("Visual",       { bg = c.blood })
hl("VisualNOS",    { bg = c.blood })
hl("Search",       { fg = c.bright, bg = "#3d332f" })
hl("CurSearch",    { fg = c.black, bg = c.accent })
hl("IncSearch",    { fg = c.black, bg = c.accent })
hl("Substitute",   { fg = c.black, bg = c.amber })
hl("MatchParen",   { fg = c.accent_hi, bg = c.border_hi, bold = true })

hl("Pmenu",        { fg = c.fg, bg = c.surface })
hl("PmenuSel",     { fg = c.bright, bg = c.raised, bold = true })
hl("PmenuKind",    { fg = c.pink, bg = c.surface })
hl("PmenuKindSel", { fg = c.pink, bg = c.raised })
hl("PmenuExtra",   { fg = c.faint, bg = c.surface })
hl("PmenuExtraSel",{ fg = c.faint, bg = c.raised })
hl("PmenuSbar",    { bg = c.surface })
hl("PmenuThumb",   { bg = c.border_hi })
hl("PmenuMatch",   { fg = c.accent, bg = c.surface, bold = true })
hl("PmenuMatchSel",{ fg = c.accent, bg = c.raised, bold = true })
hl("WildMenu",     { fg = c.bright, bg = c.raised })

hl("StatusLine",   { fg = c.muted, bg = c.black })
hl("StatusLineNC", { fg = c.faint, bg = c.black })
hl("TabLine",      { fg = c.faint, bg = c.black })
hl("TabLineFill",  { bg = c.black })
hl("TabLineSel",   { fg = c.accent, bg = c.raised, bold = true })
hl("WinBar",       { fg = c.muted, bg = c.base })
hl("WinBarNC",     { fg = c.faint, bg = c.base })

hl("ModeMsg",      { fg = c.faint, bold = true })
hl("MsgArea",      { fg = c.fg })
hl("MoreMsg",      { fg = c.accent })
hl("Question",     { fg = c.accent })
hl("ErrorMsg",     { fg = c.red })
hl("WarningMsg",   { fg = c.amber })
hl("Title",        { fg = c.bright, bold = true })
hl("Directory",    { fg = c.accent })
hl("QuickFixLine", { bg = c.raised, bold = true })

hl("SpellBad",     { sp = c.red, undercurl = true })
hl("SpellCap",     { sp = c.amber, undercurl = true })
hl("SpellLocal",   { sp = c.blue, undercurl = true })
hl("SpellRare",    { sp = c.pink, undercurl = true })

-- ---- diff / git ------------------------------------------------------------
hl("DiffAdd",      { bg = tint.green })
hl("DiffDelete",   { fg = c.red, bg = tint.red })
hl("DiffChange",   { bg = tint.amber })
hl("DiffText",     { bg = "#3a301f", bold = true })
hl("Added",        { fg = c.green })
hl("Changed",      { fg = c.amber })
hl("Removed",      { fg = c.red })
link("diffAdded", "Added")
link("diffChanged", "Changed")
link("diffRemoved", "Removed")
hl("diffFile",     { fg = c.bright, bold = true })
hl("diffLine",     { fg = c.cyan })

-- ---- syntax (legacy groups) -----------------------------------------------
hl("Comment",      { fg = c.faint, italic = true })
hl("Constant",     { fg = c.amber })
hl("String",       { fg = c.green })
hl("Character",    { fg = c.green })
hl("Number",       { fg = c.amber })
hl("Boolean",      { fg = c.amber })
hl("Float",        { fg = c.amber })
hl("Identifier",   { fg = c.fg })
hl("Function",     { fg = c.bright })
hl("Statement",    { fg = c.accent })
hl("Conditional",  { fg = c.accent })
hl("Repeat",       { fg = c.accent })
hl("Label",        { fg = c.accent })
hl("Operator",     { fg = c.muted })
hl("Keyword",      { fg = c.accent })
hl("Exception",    { fg = c.accent })
hl("PreProc",      { fg = c.rose })
hl("Include",      { fg = c.accent })
hl("Define",       { fg = c.rose })
hl("Macro",        { fg = c.rose })
hl("PreCondit",    { fg = c.rose })
hl("Type",         { fg = c.pink })
hl("StorageClass", { fg = c.accent })
hl("Structure",    { fg = c.pink })
hl("Typedef",      { fg = c.pink })
hl("Special",      { fg = c.cyan })
hl("SpecialChar",  { fg = c.cyan })
hl("Tag",          { fg = c.accent })
hl("Delimiter",    { fg = c.muted })
hl("SpecialComment", { fg = c.faint, italic = true })
hl("Debug",        { fg = c.rose })
hl("Underlined",   { underline = true })
hl("Ignore",       { fg = c.faint })
hl("Error",        { fg = c.red })
hl("Todo",         { fg = c.black, bg = c.accent, bold = true })

-- ---- tree-sitter -----------------------------------------------------------
local ts = {
  ["@variable"] = { fg = c.fg },
  ["@variable.builtin"] = { fg = c.rose },
  ["@variable.parameter"] = { fg = c.fg },
  ["@variable.member"] = { fg = c.blue },
  ["@property"] = { fg = c.blue },
  ["@constant"] = { fg = c.amber },
  ["@constant.builtin"] = { fg = c.amber },
  ["@constant.macro"] = { fg = c.rose },
  ["@module"] = { fg = c.pink },
  ["@label"] = { fg = c.accent },
  ["@string"] = { fg = c.green },
  ["@string.escape"] = { fg = c.cyan },
  ["@string.regexp"] = { fg = c.cyan },
  ["@string.special"] = { fg = c.cyan },
  ["@string.special.symbol"] = { fg = c.cyan },
  ["@string.special.url"] = { fg = c.cyan, underline = true },
  ["@character"] = { fg = c.green },
  ["@number"] = { fg = c.amber },
  ["@boolean"] = { fg = c.amber },
  ["@type"] = { fg = c.pink },
  ["@type.builtin"] = { fg = c.pink },
  ["@attribute"] = { fg = c.cyan },
  ["@function"] = { fg = c.bright },
  ["@function.builtin"] = { fg = c.bright },
  ["@function.method"] = { fg = c.bright },
  ["@function.macro"] = { fg = c.rose },
  ["@constructor"] = { fg = c.accent_hi },
  ["@operator"] = { fg = c.muted },
  ["@keyword"] = { fg = c.accent },
  ["@keyword.operator"] = { fg = c.muted },
  ["@keyword.directive"] = { fg = c.rose },
  ["@punctuation"] = { fg = c.muted },
  ["@punctuation.delimiter"] = { fg = c.faint },
  ["@punctuation.bracket"] = { fg = c.muted },
  ["@punctuation.special"] = { fg = c.rose },
  ["@comment"] = { fg = c.faint, italic = true },
  ["@comment.error"] = { fg = c.red, bold = true },
  ["@comment.warning"] = { fg = c.amber, bold = true },
  ["@comment.todo"] = { fg = c.accent, bold = true },
  ["@comment.note"] = { fg = c.blue, bold = true },
  ["@markup.heading"] = { fg = c.bright, bold = true },
  ["@markup.strong"] = { fg = c.bright, bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.quote"] = { fg = c.muted, italic = true },
  ["@markup.link"] = { fg = c.accent },
  ["@markup.link.label"] = { fg = c.accent },
  ["@markup.link.url"] = { fg = c.cyan, underline = true },
  ["@markup.raw"] = { fg = c.green },
  ["@markup.list"] = { fg = c.accent },
  ["@markup.list.checked"] = { fg = c.green },
  ["@markup.list.unchecked"] = { fg = c.faint },
  ["@diff.plus"] = { fg = c.green },
  ["@diff.minus"] = { fg = c.red },
  ["@diff.delta"] = { fg = c.amber },
  ["@tag"] = { fg = c.accent },
  ["@tag.attribute"] = { fg = c.cyan },
  ["@tag.delimiter"] = { fg = c.faint },
  ["@lsp.type.namespace"] = { fg = c.pink },
  ["@lsp.type.parameter"] = { fg = c.fg },
  ["@lsp.type.property"] = { fg = c.blue },
  ["@lsp.type.enumMember"] = { fg = c.accent_hi },
  ["@lsp.mod.deprecated"] = { strikethrough = true },
}
for group, spec in pairs(ts) do hl(group, spec) end

-- ---- diagnostics / LSP -----------------------------------------------------
local diag = { Error = c.red, Warn = c.amber, Info = c.blue, Hint = c.faint, Ok = c.green }
for name, col in pairs(diag) do
  hl("Diagnostic" .. name, { fg = col })
  hl("DiagnosticVirtualText" .. name, { fg = col, italic = true })
  hl("DiagnosticUnderline" .. name, { sp = col, undercurl = true })
  hl("DiagnosticSign" .. name, { fg = col, bg = c.base })
  hl("DiagnosticFloating" .. name, { fg = col, bg = c.surface })
end
hl("DiagnosticUnnecessary", { fg = c.faint })
hl("DiagnosticDeprecated",  { strikethrough = true })
hl("LspReferenceText",  { bg = "#211d1b" })
hl("LspReferenceRead",  { bg = "#211d1b" })
hl("LspReferenceWrite", { bg = "#2b2422" })
hl("LspInlayHint",      { fg = c.faint, italic = true })
hl("LspSignatureActiveParameter", { fg = c.accent, bold = true })
hl("LspCodeLens",       { fg = c.faint })

-- ---- statusline pieces (used by ../init.lua) ------------------------------
hl("EmberMode",     { fg = c.black, bg = c.accent, bold = true })
hl("EmberModeIns",  { fg = c.black, bg = c.green, bold = true })
hl("EmberModeVis",  { fg = c.bright, bg = c.blood, bold = true })
hl("EmberModeRep",  { fg = c.black, bg = c.red, bold = true })
hl("EmberModeCmd",  { fg = c.black, bg = c.amber, bold = true })
hl("EmberFile",     { fg = c.fg, bg = c.black })
hl("EmberModified", { fg = c.amber, bg = c.black })
hl("EmberFaint",    { fg = c.faint, bg = c.black })
hl("EmberErr",      { fg = c.red, bg = c.black })
hl("EmberWarn",     { fg = c.amber, bg = c.black })

-- ---- :terminal colours (same as kitty/ember.conf) ---------------------------
local term = {
  "#1c1817", "#c25b56", "#8fa98a", "#c9a26b", "#7d8fa3", "#b48a89", "#7fa3a0", "#b0b0b0",
  "#6f6e6e", "#d97a74", "#a9c0a3", "#dcbb8a", "#9aabbd", "#d2b5ab", "#9dbdba", "#f8f8f8",
}
for i, col in ipairs(term) do vim.g["terminal_color_" .. (i - 1)] = col end
