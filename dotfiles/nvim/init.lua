-- Neovim, Ember theme. No plugin manager: everything here is built in.
-- Colours: colors/ember.lua (palette: ../ember/README.md).

local o = vim.opt
vim.g.mapleader = " "

-- ---- look ------------------------------------------------------------------
vim.cmd.colorscheme("ember")
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.showmode = false        -- the statusline shows the mode
o.laststatus = 3          -- one statusline for all windows
o.fillchars = { eob = " ", vert = "│", horiz = "─" }
o.list = true
o.listchars = { tab = "→ ", trail = "·", nbsp = "␣" }
o.winborder = "single"    -- square floating windows
o.pumheight = 12
o.scrolloff = 6
o.sidescrolloff = 8
o.wrap = false
o.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20"

-- ---- editing ---------------------------------------------------------------
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.mouse = "a"
o.clipboard = "unnamedplus"   -- yank/paste through wl-clipboard
o.splitright = true
o.splitbelow = true
o.updatetime = 300
o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

-- ---- keys ------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "quit" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "file browser" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "line diagnostics" })
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("v", "<", "<gv")
map("v", ">", ">gv")

-- ---- diagnostics -----------------------------------------------------------
vim.diagnostic.config({
  virtual_text = { prefix = "■", spacing = 2 },
  severity_sort = true,
  float = { border = "single" },
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = "■",
    [vim.diagnostic.severity.WARN] = "■",
    [vim.diagnostic.severity.INFO] = "□",
    [vim.diagnostic.severity.HINT] = "·",
  } },
})

-- ---- behaviour -------------------------------------------------------------
local group = vim.api.nvim_create_augroup("ember", { clear = true })
-- Flash yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ higroup = "Visual", timeout = 150 }) end,
})
-- Back to the last cursor position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = group,
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})
-- Tree-sitter highlighting wherever a parser is available
-- (Neovim ships parsers for c, lua, vim, vimdoc, query, markdown).
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev) pcall(vim.treesitter.start, ev.buf) end,
})
-- netrw: no banner, tree view.
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3

-- ---- statusline ------------------------------------------------------------
--  NORMAL  path/to/file.lua ●                    ■ 2 ■ 1  lua  12:4  38%
local modes = {
  n = { "NORMAL", "EmberMode" }, no = { "PENDING", "EmberMode" },
  i = { "INSERT", "EmberModeIns" }, ic = { "INSERT", "EmberModeIns" },
  v = { "VISUAL", "EmberModeVis" }, V = { "V-LINE", "EmberModeVis" },
  ["\22"] = { "V-BLOCK", "EmberModeVis" },
  s = { "SELECT", "EmberModeVis" }, S = { "S-LINE", "EmberModeVis" },
  R = { "REPLACE", "EmberModeRep" }, Rv = { "REPLACE", "EmberModeRep" },
  c = { "COMMAND", "EmberModeCmd" }, t = { "TERMINAL", "EmberModeIns" },
}

function _G.ember_statusline()
  local m = modes[vim.api.nvim_get_mode().mode] or modes[vim.fn.mode():sub(1, 1)] or { "?", "EmberMode" }
  local s = "%#" .. m[2] .. "# " .. m[1] .. " %#EmberFile# %<%f"
  if vim.bo.modified then s = s .. " %#EmberModified#●" end
  if vim.bo.readonly then s = s .. " %#EmberFaint#[ro]" end
  s = s .. "%#EmberFile#%="
  local n = vim.diagnostic.count(0)
  local err, warn = n[vim.diagnostic.severity.ERROR], n[vim.diagnostic.severity.WARN]
  if err then s = s .. "%#EmberErr#■ " .. err .. " " end
  if warn then s = s .. "%#EmberWarn#■ " .. warn .. " " end
  if vim.bo.filetype ~= "" then s = s .. "%#EmberFaint# " .. vim.bo.filetype:upper() .. " " end
  return s .. "%#EmberFile# %l:%c %#EmberFaint#%p%% "
end
o.statusline = "%!v:lua.ember_statusline()"

-- Local, untracked additions.
pcall(require, "local")
