-----------------------------------------------------------
-- nvim config
-----------------------------------------------------------

-------------------------------
--  PLUGINS via lazy.nvim
-------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Theme
  { "morhetz/gruvbox" },

  -- Status line
  { "vim-airline/vim-airline" },

  -- Fuzzy finder
  { "junegunn/fzf", build = ":call fzf#install()" },
  { "junegunn/fzf.vim" },

  -- Commenting
  { "tpope/vim-commentary" },

  -- File explorer (NERDTree)
  { "preservim/nerdtree" },
})

-------------------------------
--  BASIC SETTINGS
-------------------------------
vim.opt.mouse = "a"
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.ruler = true
vim.opt.showcmd = true
vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

-- Start in insert mode
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    vim.cmd("startinsert")
  end,
})

-------------------------------
--  NANO-LIKE KEYMAPS
-------------------------------
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Save / Quit
map({ "i", "n" }, "<C-s>", "<Esc>:w<CR>", opts)
map({ "i", "n" }, "<C-q>", "<Esc>:q<CR>", opts)
map({ "i", "n" }, "<C-x>", "<Esc>:x<CR>", opts)

-- Cancel / Escape
map("i", "<C-c>", "<Esc>", opts)

-- File explorer like Ctrl+O (open)
map({ "i", "n" }, "<C-o>", "<Esc>:NERDTreeToggle<CR>", opts)

-- Cut line like Nano's ^K
map("n", "<C-k>", "dd", opts)
map("i", "<C-k>", "<Esc>ddi", opts)

-- Paste line like Nano's ^U
map("n", "<C-u>", "p", opts)
map("i", "<C-u>", "<Esc>pi", opts)

-- Search like Nano's ^W
map({ "i", "n" }, "<C-w>", "<Esc>:/", { noremap = true })

-- Help like Nano's ^G
map({ "i", "n" }, "<C-g>", "<Esc>:help<CR>", opts)

-------------------------------
--  COLOR THEME
-------------------------------
vim.cmd("colorscheme gruvbox")
vim.opt.laststatus = 2
vim.opt.showmode = true
vim.opt.cursorline = true

-----------------------------------------------------------
--  FALLOUT NEW VEGAS "AMBER TERMINAL" FOOTER + STATUSLINE
-----------------------------------------------------------

local M = {}

-- Colors resembling Fallout NV terminal amber glow
local colors = {
  bg      = "#0a0a0a",  -- pitch black
  amber   = "#ffb000",  -- bright amber text
  amber2  = "#ffaa33",  -- accent amber
  fg      = "#ffe7b3",  -- light warm text
}

local function setup_highlights()
  vim.api.nvim_set_hl(0, "AmberFooter", { fg = colors.bg, bg = colors.amber, bold = true })
  vim.api.nvim_set_hl(0, "AmberStatus", { fg = colors.bg, bg = colors.amber2, bold = true })
  vim.api.nvim_set_hl(0, "AmberAccent", { fg = colors.amber, bg = colors.bg, bold = true })
end

-- Nano-like footer text
local function cheat_text()
  local parts = {
    " ^S Save ",
    " ^Q Quit ",
    " ^X Save+Exit ",
    " ^O Open(NERDTree) ",
    " ^K Cut ",
    " ^U Paste ",
    " ^W Search ",
    " ^G Help ",
    " <Leader>f Footer ",
  }
  return table.concat(parts, "│")
end

local state = { buf = nil, win = nil, visible = true }

function M.create_footer()
  -- If exists, just update text and resize
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    local width = vim.o.columns
    vim.api.nvim_win_set_config(state.win, {
      relative = "editor",
      row = vim.o.lines - 2,
      col = 0,
      width = width,
      height = 1,
    })
    if vim.api.nvim_buf_is_valid(state.buf) then
      vim.api.nvim_buf_set_option(state.buf, "modifiable", true)
      vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, { cheat_text() })
      vim.api.nvim_buf_set_option(state.buf, "modifiable", false)
      return
    end
  end

  -- Create buffer and window
  state.buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(state.buf, "bufhidden", "wipe")
  vim.api.nvim_buf_set_option(state.buf, "buftype", "nofile")

  -- Write cheat text safely
  vim.api.nvim_buf_set_option(state.buf, "modifiable", true)
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, { cheat_text() })
  vim.api.nvim_buf_set_option(state.buf, "modifiable", false)

  local width = vim.o.columns
  local row = vim.o.lines - 2
  state.win = vim.api.nvim_open_win(state.buf, false, {
    relative = "editor",
    row = row,
    col = 0,
    width = width,
    height = 1,
    style = "minimal",
    focusable = false,
    zindex = 50,
  })

  vim.api.nvim_buf_add_highlight(state.buf, -1, "AmberFooter", 0, 0, -1)
  vim.api.nvim_win_set_option(state.win, "winhl", "Normal:AmberFooter")
  vim.api.nvim_win_set_option(state.win, "winblend", 0)
  state.visible = true
end

function M.hide_footer()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
  end
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    pcall(vim.api.nvim_buf_delete, state.buf, { force = true })
  end
  state.win = nil
  state.buf = nil
  state.visible = false
end

function M.toggle_footer()
  if state.visible then
    M.hide_footer()
  else
    M.create_footer()
  end
end

local function setup_statusline()
  local sl = table.concat({
    "%#AmberStatus# ",
    " NV: %{mode()} ",
    "%#AmberAccent# %f ",
    "%=%#AmberAccent# %y %m %r ",
    "%#AmberStatus# %l:%c ",
  })
  vim.o.statusline = sl
end

local function setup_once()
  setup_highlights()
  setup_statusline()
  if state.visible then M.create_footer() end
end

-- Resize/reapply on events
vim.api.nvim_create_autocmd({ "VimResized", "ColorScheme" }, {
  callback = function()
    vim.defer_fn(function()
      if state.visible then M.create_footer() end
    end, 10)
  end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function() setup_once() end,
})

-- Footer toggle
vim.keymap.set({ "n", "i" }, "<Leader>f", function() M.toggle_footer() end, { noremap = true, silent = true })

-----------------

