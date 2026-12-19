local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-------------------------------------------------------------------------------
--> Highlight the region on yank
-------------------------------------------------------------------------------
local yank_group = augroup('HighlightYank', {})

autocmd('TextYankPost', {
  group = yank_group,
  pattern = '*',
  callback = function()
    -- Neovim before 0.11 names the module vim.highlight, and before 0.13
    -- names the function on_yank. The fallbacks serve the other machines,
    -- whose nvim can be older.
    local hl = vim.hl or vim.highlight
    ---@diagnostic disable-next-line: deprecated
    local highlight_op = hl.hl_op or hl.on_yank
    highlight_op({
      higroup = 'IncSearch',
      timeout = 200,
    })
  end,
})

-------------------------------------------------------------------------------
--> Comment continuation
--
-- Drop two of the defaults every filetype plugin sets:
--   c  auto-wrap comments at 'textwidth' while typing
--   o  insert the comment leader when opening a line with o or O
--
-- `r` is deliberately kept, so <CR> inside a comment still continues it.
--
-- On FileType rather than once at startup: the runtime ftplugins set
-- 'formatoptions' themselves, so anything set earlier is overwritten.
-------------------------------------------------------------------------------
autocmd('FileType', {
  group = augroup('FormatOptions', { clear = true }),
  pattern = '*',
  command = 'setlocal formatoptions-=c formatoptions-=o',
})

-------------------------------------------------------------------------------
--> Hybrid relative line numbers
-- Disable rnu on insert mode and when out of focus
-------------------------------------------------------------------------------
local number_group = augroup('numberToggle', { clear = true })

autocmd({ 'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter' }, {
  group = number_group,
  pattern = { '*' },
  command = "if &nu && mode() != 'i' | set rnu | endif",
})

autocmd({ 'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave' }, {
  group = number_group,
  pattern = { '*' },
  command = 'if &nu | set nornu | endif',
})

-------------------------------------------------------------------------------
--> Remember last cursor position
--  TODO: fix undesired jumps
-------------------------------------------------------------------------------
-- autocmd(
--   'BufReadPost',
--   {
--     callback = function()
--       local row, col = unpack(vim.api.nvim_buf_get_mark(0, '"'))
--       if row > 0 and row <= vim.api.nvim_buf_line_count(0) then
--         vim.api.nvim_win_set_cursor(0, { row, col })
--       end
--     end,
--   }
-- )

-------------------------------------------------------------------------------
--> Large files
--
-- Treesitter parsing, LSP attach and syntax highlighting are all O(file size).
-- Past a threshold they make opening a file take seconds and every keystroke
-- lag. Past `bigfile_bytes` below, open the file as plain text instead.
--
-- :e! after opening restores everything for that buffer if the file really
-- does need highlighting.
-------------------------------------------------------------------------------
local bigfile_bytes = 1024 * 1024

autocmd('BufReadPre', {
  group = augroup('BigFile', { clear = true }),
  callback = function(args)
    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
    if not ok or not stats or stats.size <= bigfile_bytes then
      return
    end

    vim.b[args.buf].large_file = true

    -- Cheaper redraws: no wrapping, no folds, no cursorline, no undo history.
    vim.opt_local.wrap = false
    vim.opt_local.foldmethod = 'manual'
    vim.opt_local.cursorline = false
    vim.opt_local.undofile = false
    vim.opt_local.swapfile = false
    vim.opt_local.list = false
    -- 'syntax off' also stops treesitter starting via the FileType autocmd.
    vim.opt_local.syntax = 'off'

    vim.notify(
      ('Large file (%.1f MB): highlighting and LSP disabled'):format(stats.size / 1024 / 1024),
      vim.log.levels.WARN
    )
  end,
})

-- Keep language servers off those buffers too.
autocmd('LspAttach', {
  group = augroup('BigFileLsp', { clear = true }),
  callback = function(args)
    if vim.b[args.buf].large_file then
      vim.schedule(function()
        vim.lsp.buf_detach_client(args.buf, args.data.client_id)
      end)
    end
  end,
})

-------------------------------------------------------------------------------
--> Re-equalize splits when the terminal is resized
--
-- Splits keep their absolute sizes when the terminal window or the zellij pane
-- around them changes, which usually leaves one of them a couple of lines
-- tall. nvim-tree is unaffected: its window is 'winfixwidth'.
-------------------------------------------------------------------------------
autocmd('VimResized', {
  group = augroup('ResizeSplits', { clear = true }),
  command = 'wincmd =',
})

-------------------------------------------------------------------------------
--> Per-filetype settings
--
-- These live in after/ftplugin/<filetype>.lua now -- text, markdown, qf and
-- help. Neovim sources those once per buffer, which is what an autocmd on
-- BufEnter/BufWinEnter/TabEnter was approximating.
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
--> `nvim some_dir` starts in that directory
--
-- Showing the directory is mini.files' job, through its default
-- options.use_as_default_explorer -- see its spec in plugins/init.lua for why
-- that plugin is the one thing loaded eagerly. What mini.files deliberately
-- does not do is change directory, so `cd ~ && nvim project` would leave
-- <C-p> and 'r searching all of ~ instead of the project just opened.
--
-- Only the command-line argument, so `:e some_dir` mid-session still browses
-- without moving cwd out from under the buffers already open.
-------------------------------------------------------------------------------
autocmd('VimEnter', {
  group = augroup('DirArgChdir', { clear = true }),
  callback = function()
    if vim.fn.argc() ~= 1 then
      return
    end

    local dir = vim.fn.argv(0) --[[@as string]]
    if vim.fn.isdirectory(dir) == 1 then
      vim.cmd.chdir(vim.fn.fnameescape(dir))
    end
  end,
})
