-- Kiểm tra Neovim đang chạy trong VSCode (do vscode-neovim extension set)
local is_vscode = vim.g.vscode ~= nil

-- ============================================================
-- SECTION 1: FOUNDATION — Cài đặt cơ bản
-- ============================================================
do
  if vim.loader and vim.loader.enable then vim.loader.enable() end

  require 'options'

  -- Global helper methods dùng chung (vd: gh) — nạp trước khi load plugin để mọi file
  -- plugin gọi thẳng, không phải khai báo lại. Xem lua/globals/init.lua.
  require 'globals'

  -- Xóa highlight tìm kiếm khi bấm Esc ở normal mode
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  -- Cấu hình diagnostic (lỗi/warning từ LSP)
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = {
      border = 'rounded',
      source = 'if_many',
    },
    underline = {
      severity = {
        min = vim.diagnostic.severity.WARN,
      },
    },
    virtual_text = true,
    virtual_lines = false,
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  -- Mở danh sách lỗi/warning từ LSP vào location list để navigate
  vim.keymap.set('n', '<leader>xd', vim.diagnostic.setloclist, {
    desc = 'Mở danh sách diagnostic',
  })

  -- ### KEYMAPS CHUNG (terminal + VSCode)

  -- Di chuyển theo visual line — j/k không bỏ qua wrapped text
  -- Khi có count (5j, 10k) thì vẫn dùng j/k thật để nhảy đúng số dòng
  vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", {
    expr = true,
    silent = true,
  })
  -- Tương tự j nhưng đi lên
  vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", {
    expr = true,
    silent = true,
  })

  -- Nhảy paragraph và căn giữa màn hình
  vim.keymap.set('n', '}', '}zz', {
    desc = 'Paragraph kế (center)',
  })
  -- Nhảy về paragraph trước và căn giữa màn hình
  vim.keymap.set('n', '{', '{zz', {
    desc = 'Paragraph trước (center)',
  })

  -- Ngắt dòng tại cursor, không vào insert mode (ngược với J = nối dòng; B giữ mặc định = lùi 1 WORD)
  vim.keymap.set('n', '<leader>J', 'i<CR><Esc>', {
    desc = 'Ngắt dòng tại cursor',
  })

  -- ### BUFFER

  -- Nếu đang focus trong neo-tree, nhảy sang cửa sổ editor gần nhất trước khi thao tác buffer,
  -- để bnext/enew/đóng buffer không đè nội dung lên cây thư mục. Trả về false nếu đang ở neo-tree
  -- mà không có cửa sổ editor nào (khi đó bỏ qua thao tác để giữ nguyên cây). VSCode không có
  -- filetype 'neo-tree' nên hàm luôn trả true → không đổi hành vi.
  local function ensure_editor_win()
    if vim.bo.filetype ~= 'neo-tree' then return true end
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= 'neo-tree' then
        vim.api.nvim_set_current_win(win)
        return true
      end
    end
    return false
  end

  -- Chuyển sang buffer trước (theo thứ tự buffer list) — thao tác ở cửa sổ editor nếu đang ở neo-tree
  vim.keymap.set('n', '<S-h>', function()
    if ensure_editor_win() then vim.cmd 'bprevious' end
  end, {
    desc = 'Buffer trước',
  })

  -- Chuyển sang buffer tiếp theo — thao tác ở cửa sổ editor nếu đang ở neo-tree
  vim.keymap.set('n', '<S-l>', function()
    if ensure_editor_win() then vim.cmd 'bnext' end
  end, {
    desc = 'Buffer tiếp',
  })

  -- Đóng buffer hiện tại: về buffer vừa dùng gần nhất, nếu hết buffer thì mở Dashboard
  vim.keymap.set('n', '<leader>bq', function()
    if not ensure_editor_win() then return end
    local curbuf = vim.api.nvim_get_current_buf()
    local candidates = vim.fn.getbufinfo { buflisted = 1 }
    for i = #candidates, 1, -1 do
      if candidates[i].bufnr == curbuf then table.remove(candidates, i) end
    end
    table.sort(candidates, function(a, b) return a.lastused > b.lastused end)

    if candidates[1] then
      vim.api.nvim_set_current_buf(candidates[1].bufnr)
    else
      vim.cmd 'Dashboard'
    end
    vim.cmd('bdelete ' .. curbuf)
  end, {
    desc = '[B]uffer đóng',
  })

  -- Tạo buffer mới trống (chưa lưu file) — mở ở cửa sổ editor nếu đang ở neo-tree
  vim.keymap.set('n', '<leader>bn', function()
    if ensure_editor_win() then vim.cmd 'enew' end
  end, {
    desc = '[B]uffer mới',
  })
  -- Yank toàn bộ nội dung file vào clipboard hệ thống
  vim.keymap.set('n', '<leader>by', '<cmd>%y+<CR>', {
    desc = '[B]uffer yank toàn bộ',
  })

  -- Lưu file từ cả insert lẫn normal mode
  vim.keymap.set('i', '<C-s>', '<cmd>w<CR><Esc>', {
    desc = 'Lưu file',
  })
  -- Lưu file từ normal mode
  vim.keymap.set('n', '<C-s>', '<cmd>w<CR>', {
    desc = 'Lưu file',
  })

  -- ### INDENT / MOVE LINES

  -- Visual mode: giữ nguyên selection sau khi indent
  vim.keymap.set('v', '<tab>', '>gv', {
    desc = 'Tăng indent',
  })
  -- Giảm indent và giữ nguyên selection
  vim.keymap.set('v', '<S-tab>', '<gv', {
    desc = 'Giảm indent',
  })

  -- Di chuyển dòng trong visual mode (C-j/k không conflict vì window nav ở normal mode)
  vim.keymap.set('v', '<C-j>', ":m '>+1<CR>gv=gv", {
    silent = true,
    desc = 'Dời dòng xuống',
  })
  -- Dời selection lên (re-indent tự động sau khi move)
  vim.keymap.set('v', '<C-k>', ":m '<-2<CR>gv=gv", {
    silent = true,
    desc = 'Dời dòng lên',
  })

  -- Normal mode dùng Alt để không conflict với C-j/k (window nav ở terminal)
  vim.keymap.set('n', '<A-j>', '<cmd>m .+1<CR>==', {
    desc = 'Dời dòng xuống',
  })
  -- Dời dòng hiện tại lên và re-indent
  vim.keymap.set('n', '<A-k>', '<cmd>m .-2<CR>==', {
    desc = 'Dời dòng lên',
  })

  -- ### SPLITS
  -- Mở split dọc (cửa sổ mới bên phải)
  -- vim.keymap.set('n', '<leader>v', '<cmd>vsplit<CR>', {
  --   desc = 'Split dọc',
  -- })
  -- Mở split ngang (cửa sổ mới bên dưới)
  -- vim.keymap.set('n', '<leader>S', '<cmd>split<CR>', {
  --   desc = 'Split ngang',
  -- })

  -- ### PASTE OVER TEXT OBJECTS
  -- Thay thế nội dung bên trong/xung quanh text object bằng clipboard
  -- Ví dụ: <leader>piq → paste vào trong cặp nháy gần nhất
  -- Dùng visual `P` (không phải `p`): thay text mà KHÔNG ghi đè register → paste lặp lại được nhiều lần
  -- Paste vào trong cặp quote gần nhất (thay nội dung, giữ nguyên quote)
  vim.keymap.set('n', '<leader>piq', 'viqP', {
    -- remap: `iq`/`aq` là text object của mini.ai, Vim gốc không có
    remap = true,
    desc = 'Paste inside quote',
  })

  -- Paste đè toàn bộ cặp quote gần nhất (kể cả dấu nháy)
  vim.keymap.set('n', '<leader>paq', 'vaqP', {
    remap = true,
    desc = 'Paste around quote',
  })

  -- Paste vào trong cặp {} gần nhất (giữ nguyên dấu ngoặc)
  vim.keymap.set('n', '<leader>piB', 'viBP', {
    desc = 'Paste inside {}',
  })

  -- Paste đè toàn bộ cặp {} gần nhất (kể cả dấu ngoặc)
  vim.keymap.set('n', '<leader>paB', 'vaBP', {
    desc = 'Paste around {}',
  })

  -- Paste vào trong cặp () gần nhất
  vim.keymap.set('n', '<leader>pib', 'vibP', {
    desc = 'Paste inside ()',
  })

  -- Paste đè toàn bộ cặp () gần nhất
  vim.keymap.set('n', '<leader>pab', 'vabP', {
    desc = 'Paste around ()',
  })

  -- Paste vào trong HTML/XML tag gần nhất (giữ nguyên tag)
  vim.keymap.set('n', '<leader>pit', 'vitP', {
    desc = 'Paste inside tag',
  })

  -- Paste đè toàn bộ HTML/XML tag gần nhất (kể cả opening/closing tag)
  vim.keymap.set('n', '<leader>pat', 'vatP', {
    desc = 'Paste around tag',
  })

  -- Misc
  -- Xóa highlight kết quả tìm kiếm thủ công (khi Esc bị override ở nơi khác)
  vim.keymap.set('n', '<leader>n', '<cmd>nohlsearch<CR>', {
    desc = 'which_key_ignore',
  })
  -- Xem nội dung tất cả registers (clipboard, yank history, macro...)
  -- vim.keymap.set('n', '<leader>y', '<cmd>registers<CR>', {
  --   desc = 'Xem registers',
  -- })

  -- Cập nhật plugin: :PackUpdate (chỉ terminal)
  if not is_vscode then
    vim.api.nvim_create_user_command('PackUpdate', function()
      local ok, err = pcall(function()
        vim.pack.update(nil, {
          offline = false,
        })
      end)
      if not ok then vim.notify(('PackUpdate thất bại: %s'):format(err), vim.log.levels.ERROR) end
    end, {
      desc = 'Cập nhật plugin qua vim.pack',
    })

    -- Reload toàn bộ config sau khi sửa keymap/plugin, không cần thoát ra vào lại
    -- Clear cache của custom.*/kickstart.* trước vì require() cache module, source lại không tự áp dụng
    vim.api.nvim_create_user_command('ReloadConfig', function()
      for name in pairs(package.loaded) do
        if name:match '^custom' or name:match '^kickstart' or name == 'options' then package.loaded[name] = nil end
      end
      dofile(vim.env.MYVIMRC)
      vim.notify('Đã reload config', vim.log.levels.INFO)
    end, {
      desc = 'Reload toàn bộ Neovim config',
    })
  end

  -- Thoát terminal mode bằng C-q; không dùng Esc Esc vì nó làm Esc đơn trễ timeoutlen và chặn Esc Esc của app (Claude Code)
  vim.keymap.set('t', '<C-q>', '<C-\\><C-n>', {
    desc = 'Thoát terminal mode',
  })

  -- File explorer: VSCode dùng sidebar (Section 9); terminal dùng neo-tree (keymap đặt trong neo-tree.lua)

  -- ### WINDOW NAVIGATION (chỉ terminal)
  -- VSCode: C-j/k dùng để move lines; focus pane dùng <leader>w ở Section 9
  if not is_vscode then
    -- Nhảy sang cửa sổ bên trái
    vim.keymap.set('n', '<C-h>', '<C-w><C-h>', {
      desc = 'Focus cửa sổ trái',
    })
    -- Nhảy sang cửa sổ bên phải
    vim.keymap.set('n', '<C-l>', '<C-w><C-l>', {
      desc = 'Focus cửa sổ phải',
    })
    -- Nhảy xuống cửa sổ bên dưới
    vim.keymap.set('n', '<C-j>', '<C-w><C-j>', {
      desc = 'Focus cửa sổ dưới',
    })
    -- Nhảy lên cửa sổ bên trên
    vim.keymap.set('n', '<C-k>', '<C-w><C-k>', {
      desc = 'Focus cửa sổ trên',
    })

    -- Nhảy sang cửa sổ bên trái (alias phím mũi tên; cần tắt Mission Control
    -- Ctrl+Left/Right trong System Settings để không bị macOS chiếm)
    vim.keymap.set('n', '<C-Left>', '<C-w><C-h>', {
      desc = 'Focus cửa sổ trái',
    })

    -- Nhảy sang cửa sổ bên phải (alias phím mũi tên, xem ghi chú Mission Control ở trên)
    vim.keymap.set('n', '<C-Right>', '<C-w><C-l>', {
      desc = 'Focus cửa sổ phải',
    })

    -- Nhảy xuống cửa sổ bên dưới (alias phím mũi tên)
    vim.keymap.set('n', '<C-Down>', '<C-w><C-j>', {
      desc = 'Focus cửa sổ dưới',
    })

    -- Nhảy lên cửa sổ bên trên (alias phím mũi tên)
    vim.keymap.set('n', '<C-Up>', '<C-w><C-k>', {
      desc = 'Focus cửa sổ trên',
    })
  end

  -- Highlight vùng text vừa yank
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight khi yank',
    group = vim.api.nvim_create_augroup('kickstart-highlight-yank', {
      clear = true,
    }),
    callback = function() vim.hl.on_yank() end,
  })
end

-- ============================================================
-- SECTION 2: PLUGIN MANAGER — vim.pack (chỉ terminal)
-- ============================================================
if not is_vscode then
  do
    -- vim.pack: plugin manager tích hợp sẵn trong Neovim
    -- Cập nhật:        :lua vim.pack.update()
    -- Xem trạng thái:  :lua vim.pack.update(nil, { offline = true })
    -- Cập nhật nhanh:  :PackUpdate

    local function run_build(name, cmd, cwd)
      -- Windows: npm là npm.cmd (batch); libuv CreateProcess không chạy trực tiếp .cmd/.bat (chỉ .exe)
      -- nên spawn 'npm' sẽ ENOENT → route qua cmd.exe /c để chạy được cả .cmd lẫn .exe trên PATH.
      if vim.fn.has 'win32' == 1 then cmd = vim.list_extend({ 'cmd.exe', '/c' }, cmd) end
      local result = vim
        .system(cmd, {
          cwd = cwd,
        })
        :wait()
      if result.code ~= 0 then
        local stderr = result.stderr or ''
        local stdout = result.stdout or ''
        local output = stderr ~= '' and stderr or stdout
        if output == '' then output = 'Không có output.' end
        vim.notify(('Build thất bại cho %s:\n%s'):format(name, output), vim.log.levels.ERROR)
      end
    end

    -- Chạy build step sau khi plugin được cài/cập nhật
    vim.api.nvim_create_autocmd('PackChanged', {
      group = vim.api.nvim_create_augroup('custom-pack-build', {
        clear = true,
      }),
      callback = function(ev)
        local name = ev.data.spec.name
        local kind = ev.data.kind
        if kind ~= 'install' and kind ~= 'update' then return end
        if not name then return end

        if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
          run_build(name, { 'make' }, ev.data.path)
          return
        end

        if name == 'LuaSnip' then
          if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
          return
        end

        if name == 'nvim-treesitter' then
          if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
          vim.cmd 'TSUpdate'
          return
        end

        if name == 'vim-import-cost' and vim.fn.executable 'npm' == 1 then
          run_build(name, { 'npm', 'install', '--production' }, ev.data.path)
          return
        end
      end,
    })
  end
end

-- Load tất cả plugin từ lua/custom/plugins/
require 'custom.plugins'

-- Chọn colorscheme active — setup{} của từng theme nằm trong
-- custom/plugins/colorscheme/*.lua, ở đây chỉ quyết định theme nào được áp dụng.
-- Đổi giá trị bên dưới để chuyển theme (vd: 'tokyonight-night', 'catppuccin').
if not is_vscode then
  local active_colorscheme = 'catppuccin'
  vim.cmd.colorscheme(active_colorscheme)
end

-- ============================================================
-- SECTION 10: PLUGINS TÙY CHỌN
-- Bỏ comment để bật; khởi động lại Neovim sau khi thay đổi
-- (autopairs, indent_line, todo-comments, bufferline... đã chuyển sang các
--  subfolder dưới custom/plugins/, tự động load — xem CLAUDE.md để biết chỗ
--  toggle từng plugin: local `enabled`/`active` flag trong chính file đó)
-- ============================================================
do
  -- require 'kickstart.plugins.debug'         -- DAP debugger
  -- require 'kickstart.plugins.lint'          -- linter
  require 'kickstart.plugins.neo-tree' -- file explorer nâng cao
  require 'kickstart.plugins.gitsigns' -- git keymaps đầy đủ
end

-- vim: ts=2 sts=2 sw=2 et
