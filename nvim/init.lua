-- 以 neovim 內建的 vim.pack 管理外掛，首次啟動時自動安裝
-- 可用 :lua vim.pack.update() 更新
vim.pack.add({
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/nvim-lualine/lualine.nvim',
  'https://github.com/nvim-tree/nvim-tree.lua',
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/Raimondi/delimitMate',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/ibhagwan/fzf-lua',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',
  'https://github.com/kylechui/nvim-surround',
  'https://github.com/mason-org/mason.nvim',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/rebelot/kanagawa.nvim', -- 配色
  'https://github.com/folke/trouble.nvim',
  'https://github.com/sindrets/diffview.nvim',
})

-- 配色：kanagawa 有 wave、dragon、lotus（淺色）三種變體，:FzfLua colorschemes 可邊選邊預覽
vim.cmd.colorscheme('kanagawa-wave')

-- treesitter：語法樹上色（需要 tree-sitter CLI 編譯 parser）
-- 新增語言加進清單即可，下次啟動會自動安裝；外掛更新後執行 :TSUpdate
-- c、lua、vim、vimdoc、query、markdown 由 Neovim 內建
require('nvim-treesitter').install({
  'cpp', 'rust', 'python', 'bash', 'json', 'yaml', 'toml',
  'make', 'cmake', 'diff', 'gitcommit', 'git_rebase', 'wgsl',
})
vim.api.nvim_create_autocmd('FileType', {
  callback = function() pcall(vim.treesitter.start) end,
})

-- 行號
vim.o.number = true

-- 搜尋不管大小寫（hlsearch、incsearch 預設已開啟）
vim.o.ignorecase = true

-- tab
vim.o.shiftwidth = 4 -- 1 tab == 4 空白
vim.o.expandtab = true
vim.o.tabstop = 4

-- 當檔案被外部程序修改時，自動讀取最新狀態
vim.fn.timer_start(1000, function() vim.cmd('silent! checktime') end, { ['repeat'] = -1 })

-- LSP 預設快捷鍵見 :h lsp-defaults（K、grn、gra、grr、gri、[d、]d…）
-- language server 用 mason 安裝：:Mason 開介面，或 :MasonInstall <名稱>
-- 安裝的程式放在 ~/.local/share/nvim/mason，setup() 會把它加進 PATH
require('mason').setup()
vim.lsp.enable({ 'rust_analyzer', 'clangd' })

-- inlay hints：在程式碼中顯示 LSP 推導的型別、參數名稱
vim.lsp.inlay_hint.enable(true)

-- 錯誤訊息：其他行顯示在行尾，游標所在那行改在下方展開完整訊息（兩者不重複）
-- 其他查看方式：<C-w>d 浮動視窗、]d [d 跳下／上一個、\xb \xx 用 trouble 列表、gra 自動修正
vim.diagnostic.config({
  virtual_text = { current_line = false },
  virtual_lines = { current_line = true },
})

-- 自動補全：一般文字用內建的 autocomplete，有 LSP 時改用 LSP 的補全
vim.o.autocomplete = true
vim.o.completeopt = 'menuone,noselect,popup'
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
    -- gd、gD 改用 LSP 跳轉（原本是 vim 內建的文字搜尋）；<C-o> 跳回來
    -- 只綁在有 LSP 的 buffer，其他檔案維持 vim 原本的行為
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf, desc = '跳到定義' })
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { buffer = ev.buf, desc = '跳到宣告' })
  end,
})

local map = vim.keymap.set

-- 狀態列美化
require('lualine').setup({
  sections = {
    lualine_x = {
      'lsp_status',
      -- 只有 Windows 換行（CRLF）才顯示警示，:set ff=unix 存檔即可轉換
      {
        'fileformat',
        symbols = { dos = ' CRLF' },
        color = 'DiagnosticWarn',
        cond = function() return vim.bo.fileformat == 'dos' end,
      },
      'filetype',
    },
  },
})

-- git 改動標示， ]c [c 跳到下／上一個 hunk，其餘功能見 :Gitsigns
require('gitsigns').setup()
map('n', ']c', function() return vim.wo.diff and ']c' or '<Cmd>Gitsigns nav_hunk next<CR>' end, { expr = true })
map('n', '[c', function() return vim.wo.diff and '[c' or '<Cmd>Gitsigns nav_hunk prev<CR>' end, { expr = true })

-- 模糊搜尋（取代 ctrlp）：fzf-lua，其他搜尋對象見 :FzfLua
-- 視窗內 <C-/> 切換預覽、<F1> 看說明
map('n', '<C-p>', '<Cmd>FzfLua files<CR>')            -- 找檔名
map('n', '<F2>', '<Cmd>FzfLua live_grep<CR>')         -- 全專案搜尋檔案內容（rg），邊打邊找
map('n', '<leader>*', '<Cmd>FzfLua grep_cword<CR>')   -- 全專案搜尋游標下的字

-- 檔案樹（取代 nerdtree）：F5 開關並定位到目前檔案，在樹中按 g? 看操作說明
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
-- 開檔時選哪個視窗：上一個編輯中的視窗 → 任一般檔案視窗 → 都沒有就在樹的右邊開新視窗
-- （避免把檔案開進終端機、trouble 等特殊視窗）
local function tree_pick_win()
  local function usable(win)
    if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_config(win).relative ~= '' then
      return false
    end
    local buf = vim.api.nvim_win_get_buf(win)
    return vim.bo[buf].buftype == '' and vim.bo[buf].filetype ~= 'NvimTree'
  end
  local prev = vim.fn.win_getid(vim.fn.winnr('#'))
  if usable(prev) then return prev end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if usable(win) then return win end
  end
  local tree_win = vim.api.nvim_get_current_win()
  vim.cmd('belowright vsplit')
  local new_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_width(tree_win, 30) -- 樹維持原本寬度
  return new_win
end
require('nvim-tree').setup({
  update_focused_file = { enable = true },
  actions = { open_file = { window_picker = { picker = tree_pick_win } } },
})
map('n', '<F5>', '<Cmd>NvimTreeFindFileToggle<CR>')

-- 註解（取代 tcomment）：用內建的 gc
map('n', ',/', 'gcc', { remap = true })
map('x', ',/', 'gc', { remap = true })

-- 消除高亮搜尋（內建的 <C-l> 也有同樣效果）
map('n', '<F3>', '<Cmd>nohlsearch<CR>')

-- 切換 buffer（取代 bufexplorer）
map('n', '<F4>', '<Cmd>FzfLua buffers<CR>')

-- 按下前綴鍵（<leader>、g、]、[、z…）稍停，會提示接下來能按哪些鍵
require('which-key').setup()

-- 括號／引號操作（同 vim-surround）：ysiw" 幫單字加引號、cs"' 雙引號換單引號、ds( 刪括號、visual 模式按 S
require('nvim-surround').setup()

-- markdown 直接在編輯器內渲染標題、表格、程式碼區塊；:RenderMarkdown toggle 開關
require('render-markdown').setup()

-- 問題面板（類似 VS Code 的 Problems）：清單中 <CR> 跳過去、o 跳過去並關閉、p 預覽、q 關閉、? 看說明
require('trouble').setup()
map('n', '<leader>xx', '<Cmd>Trouble diagnostics toggle<CR>', { desc = '整個專案的錯誤' })
map('n', '<leader>xb', '<Cmd>Trouble diagnostics toggle filter.buf=0<CR>', { desc = '目前檔案的錯誤' })
map('n', '<leader>xs', '<Cmd>Trouble symbols toggle focus=false<CR>', { desc = '檔案大綱（函式、結構）' })
map('n', '<leader>xr', '<Cmd>Trouble lsp toggle focus=false win.position=right<CR>', { desc = '游標下符號的定義／引用' })
map('n', '<leader>xq', '<Cmd>Trouble qflist toggle<CR>', { desc = 'quickfix 清單' })

-- git diff 與歷史（分頁顯示），在 diffview 中按 g? 看說明
local function diffview_toggle(cmd)
  return function()
    if require('diffview.lib').get_current_view() then
      vim.cmd('DiffviewClose')
    else
      vim.cmd(cmd)
    end
  end
end
map('n', '<leader>gd', diffview_toggle('DiffviewOpen'), { desc = '開關 git diff（未提交的變更）' })
map('n', '<leader>gh', diffview_toggle('DiffviewFileHistory %'), { desc = '目前檔案的 git 歷史' })
map('n', '<leader>gH', diffview_toggle('DiffviewFileHistory'), { desc = '整個 repo 的 git 歷史' })

-- 格式化：<leader>f 用 LSP 格式化整個檔案，visual 模式只格式化選取範圍
-- C/C++ 是 clangd（內建 clang-format，讀專案的 .clang-format），Rust 是 rust-analyzer（呼叫 rustfmt）
map({ 'n', 'x' }, '<leader>f', function() vim.lsp.buf.format() end, { desc = '格式化' })

-- 底部終端機（類似 VS Code 的 Ctrl-`）：開關時保留同一個 shell，關掉只是隱藏
-- 終端機裡按兩下 <Esc> 回到 normal 模式（可捲動、複製），按 i 回去打字
local term = { buf = nil, win = nil }
local function term_toggle()
  if term.win and vim.api.nvim_win_is_valid(term.win) then
    vim.api.nvim_win_hide(term.win)
    term.win = nil
    return
  end
  vim.cmd('botright split')
  vim.api.nvim_win_set_height(0, math.floor(vim.o.lines * 0.3))
  term.win = vim.api.nvim_get_current_win()
  if term.buf and vim.api.nvim_buf_is_valid(term.buf) then
    vim.api.nvim_win_set_buf(term.win, term.buf)
  else
    vim.cmd.terminal()
    term.buf = vim.api.nvim_get_current_buf()
    vim.bo[term.buf].buflisted = false -- 不出現在 F4 的 buffer 清單
  end
  vim.wo[term.win].number = false
  vim.cmd.startinsert()
end
map({ 'n', 'i', 't' }, '<C-`>', term_toggle, { desc = '開關終端機' })
map('t', '<Esc><Esc>', [[<C-\><C-n>]], { desc = '終端機回到 normal 模式' })

for _, key in ipairs({ '<F2>', '<F3>', '<F4>', '<F5>' }) do
  map('i', key, '<Esc>' .. key, { remap = true })
end
