-- Telescope: fuzzy finder — tìm file, grep toàn project, xem buffer, LSP symbols... (terminal only)
-- telescope-fzf-native: tăng tốc bằng native C (cần make)
-- telescope-ui-select: dùng Telescope làm UI picker cho vim.ui.select (code actions...)
-- https://github.com/nvim-telescope/telescope.nvim
-- Keymap nổi bật: <leader>s* (search: file/grep/help/diagnostics...), gr* (LSP: references/definitions...)
-- xem đầy đủ ở marker ### TELESCOPE KEYMAPS bên dưới

if vim.g.vscode ~= nil then return end

local telescope_plugins = {
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-telescope/telescope.nvim',
  gh 'nvim-telescope/telescope-ui-select.nvim',
}

if vim.fn.executable 'make' == 1 then table.insert(telescope_plugins, gh 'nvim-telescope/telescope-fzf-native.nvim') end
vim.pack.add(telescope_plugins)

-- Cửa sổ để mở file được chọn. Mặc định Telescope mở vào cửa sổ đang focus lúc gọi picker —
-- nếu đó là neo-tree (vd bấm <leader>sf khi đang đứng trong cây thư mục) thì file mở đè lên cây.
-- Ở đây: cửa sổ gốc là editor bình thường → giữ nguyên; là neo-tree → nhảy sang cửa sổ editor đầu tiên.
local function pick_editor_window(picker)
  local ori = picker and picker.original_win_id
  if ori and vim.api.nvim_win_is_valid(ori) and vim.bo[vim.api.nvim_win_get_buf(ori)].filetype ~= 'neo-tree' then return ori end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= 'neo-tree' then return win end
  end
  return 0 -- không có cửa sổ editor nào (chỉ mỗi neo-tree) → để Telescope xử lý mặc định
end

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  defaults = {
    get_selection_window = pick_editor_window,
  },
  extensions = {
    ['ui-select'] = { require('telescope.themes').get_dropdown() },
  },
}

-- setup + extension (~15ms) dời tới lần đầu dùng telescope
local load = once(function()
  require('telescope').setup(config)
  pcall(require('telescope').load_extension, 'fzf')
  pcall(require('telescope').load_extension, 'ui-select')
  pcall(require('telescope').load_extension, 'projects')
end)

-- Hook ở tầng module: mọi lối vào (keymap, :Telescope, action chuỗi của dashboard, project.nvim...) đều
-- require 1 trong 3 module này → nạp file thật, đặt vào package.loaded (tránh lỗi loop khi setup require lại) rồi setup
for _, mod in ipairs { 'telescope', 'telescope.builtin', 'telescope.command' } do
  package.preload[mod] = function()
    package.preload[mod] = nil
    local m = loadfile(vim.loader.find(mod)[1].modpath)(mod)
    package.loaded[mod] = m
    load()
    return m
  end
end

-- vim.ui.select (code action, <leader>qF...) vẫn dùng Telescope: lần gọi đầu nạp Telescope, ui-select
-- thay vim.ui.select bằng bản của nó; nạp extension lỗi thì trả về bản gốc để không đệ quy
local native_select = vim.ui.select
local function lazy_select(...)
  load()
  if vim.ui.select == lazy_select then vim.ui.select = native_select end
  return vim.ui.select(...)
end
vim.ui.select = lazy_select

-- ### TELESCOPE KEYMAPS
-- Trong cửa sổ Telescope: <C-/> (insert) hoặc ? (normal) để xem toàn bộ keymaps
-- Proxy: builtin.x chỉ require telescope.builtin khi keymap được bấm (load() để :ReloadConfig áp lại config)
local builtin = setmetatable({}, {
  __index = function(_, name)
    return function(...)
      load()
      return require('telescope.builtin')[name](...)
    end
  end,
})

-- ## [S]EARCH
-- Tìm file theo tên trong project (tôn trọng .gitignore)
vim.keymap.set('n', '<leader>sf', builtin.find_files, {
  desc = '[S]earch [F]iles',
})

-- Alias quen tay kiểu VSCode/Sublime: <C-p> mở nhanh find_files (giống <leader>sf)
vim.keymap.set('n', '<C-p>', builtin.find_files, {
  desc = '[S]earch [F]iles (Ctrl-P)',
})

-- Live grep toàn project theo thời gian thực (kết quả cập nhật khi gõ)
vim.keymap.set('n', '<leader>sg', builtin.live_grep, {
  desc = '[S]earch by [G]rep',
})

-- Tìm kiếm trong danh sách lỗi/warning từ LSP
vim.keymap.set('n', '<leader>sd', builtin.diagnostics, {
  desc = '[S]earch [D]iagnostics',
})

-- Mở lại Telescope session trước (giữ nguyên query và kết quả)
vim.keymap.set('n', '<leader>sr', builtin.resume, {
  desc = '[S]earch [R]esume',
})

-- Grep từ hoặc cụm từ dưới cursor trong toàn project
vim.keymap.set({ 'n', 'v' }, '<leader>sw', builtin.grep_string, {
  desc = '[S]earch từ tại vị trí con trỏ',
})

-- Danh sách file đã mở gần đây (oldfiles)
vim.keymap.set('n', '<leader>so', builtin.oldfiles, {
  desc = '[S]earch file gần đây',
})
-- Chuyển đổi buffer bằng Telescope picker
vim.keymap.set('n', '<leader><leader>', builtin.buffers, {
  desc = 'Tìm buffer đang mở',
})

-- Alias: mở danh sách buffer đang mở bằng Shift+Tab
vim.keymap.set('n', '<S-Tab>', builtin.buffers, {
  desc = 'Tìm buffer đang mở',
})

-- Alias: mở danh sách buffer đang mở qua <leader>bl (namespace [b]uffer)
vim.keymap.set('n', '<leader>bl', builtin.buffers, {
  desc = 'Tìm buffer đang mở',
})

-- Tìm kiếm trong Neovim help tags
-- vim.keymap.set('n', '<leader>sh', builtin.help_tags, {
--   desc = '[S]earch [H]elp',
-- })

-- Tìm kiếm keymap đang active theo tên hoặc phím
-- vim.keymap.set('n', '<leader>sk', builtin.keymaps, {
--   desc = '[S]earch [K]eymaps',
-- })

-- Chọn Telescope picker từ danh sách tất cả pickers có sẵn
-- vim.keymap.set('n', '<leader>ss', builtin.builtin, {
--   desc = '[S]earch [S]elect Telescope',
-- })

-- Tìm command Neovim theo tên và chạy ngay
-- vim.keymap.set('n', '<leader>sc', builtin.commands, {
--   desc = '[S]earch [C]ommands',
-- })

-- Fuzzy search trong nội dung buffer hiện tại (dropdown, không có preview)
vim.keymap.set(
  'n',
  '<leader>/',
  function()
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 30,
      previewer = false,
    })
  end,
  {
    desc = 'Tìm kiếm trong buffer hiện tại',
  }
)
-- Fuzzy search trong buffer hiện tại (g-prefix alias, giống <leader>/)
vim.keymap.set(
  'n',
  'gf',
  function()
    builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
      winblend = 30,
      previewer = false,
    })
  end,
  {
    desc = 'Fuzzy search trong file',
  }
)
-- Live grep toàn project (g-prefix alias, giống <leader>sg)
vim.keymap.set('n', 'gF', builtin.live_grep, {
  desc = 'Fuzzy search toàn workspace',
})
-- Live grep chỉ trong các file đang mở (buffer đang có)
vim.keymap.set('n', '<leader>s/', function()
  builtin.live_grep {
    grep_open_files = true,
    prompt_title = 'Grep trong các file đang mở',
  }
end, {
  desc = '[S]earch trong file đang mở',
})

-- Gán LSP pickers tự động khi LSP attach vào buffer
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('telescope-lsp-attach', {
    clear = true,
  }),
  callback = function(event)
    local buf = event.buf
    -- Tìm tất cả references của symbol trong Telescope (thay vì quickfix list)
    vim.keymap.set('n', 'grr', builtin.lsp_references, {
      buffer = buf,
      desc = '[G]oto [R]eferences',
    })
    -- Tìm implementations của interface/abstract class trong Telescope
    vim.keymap.set('n', 'gri', builtin.lsp_implementations, {
      buffer = buf,
      desc = '[G]oto [I]mplementation',
    })
    -- Mở definition trong Telescope (thay vì nhảy thẳng như gd)
    vim.keymap.set('n', 'grd', builtin.lsp_definitions, {
      buffer = buf,
      desc = '[G]oto [D]efinition',
    })
    -- Xem tất cả symbols trong file hiện tại (functions, classes, variables...)
    vim.keymap.set('n', 'gs', builtin.lsp_document_symbols, {
      buffer = buf,
      desc = 'Document Symbols',
    })
    -- Tìm symbol trong toàn workspace (tìm động, cập nhật khi gõ)
    vim.keymap.set('n', 'gS', builtin.lsp_dynamic_workspace_symbols, {
      buffer = buf,
      desc = 'Workspace Symbols',
    })
    -- Mở type definition trong Telescope (kiểu của biến/function)
    vim.keymap.set('n', 'grt', builtin.lsp_type_definitions, {
      buffer = buf,
      desc = '[G]oto [T]ype Definition',
    })
  end,
})
