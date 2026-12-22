-- project.nvim: tự động detect project root (.git, package.json...) và tích hợp Telescope (terminal only)
-- https://github.com/ahmedkhalf/project.nvim
-- Keymap nổi bật: <leader>sp mở Telescope picker danh sách project — marker ### PROJECT
if vim.g.vscode ~= nil then return end

vim.pack.add { gh 'ahmedkhalf/project.nvim' }

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  detection_methods = { 'pattern', 'lsp' },
  patterns = { '.git', 'package.json', 'Makefile', '.project' },
  show_hidden = true,
  silent_chdir = true,
  -- gd vào node_modules/foo (có package.json) không được coi là project mới → cwd giữ nguyên; dạng `\` cho path Windows
  exclude_dirs = { '*/node_modules/*', [[*\\node_modules\\*]] },
}

require('project_nvim').setup(config)

-- Chỉ chạy khi đổi project qua <leader>sp, không gắn DirChanged: auto-detect root lúc mở file cũng bắn DirChanged → xoá luôn file vừa mở
local function close_clean_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    -- buftype == '' bỏ qua terminal (job đang chạy → nvim_buf_delete báo lỗi, cắt ngang handler)
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == '' and not vim.bo[buf].modified then
      vim.api.nvim_buf_delete(buf, {})
    end
  end
  -- Xoá buffer listed cuối cùng thì Neovim tự tạo 1 [No Name] rỗng → chỉ đếm buffer có tên hoặc đang sửa
  local remaining = vim.tbl_filter(function(b) return b.name ~= '' or b.changed == 1 end, vim.fn.getbufinfo { buflisted = 1 })
  if #remaining == 0 then vim.cmd 'Dashboard' end
end

-- ### PROJECT
-- <leader>sp → mở Telescope picker danh sách project
-- Sau khi chọn: cd vào project + mở Neo-tree
vim.keymap.set('n', '<leader>sp', function()
  require('telescope').extensions.projects.projects(require('telescope.themes').get_ivy {
    -- Hiển thị "parent/folder" thay vì chỉ "folder" — hữu ích khi 2 project trùng tên
    -- entry_maker = function(entry)
    --   local folder = vim.fn.fnamemodify(entry, ':t')
    --   local parent = vim.fn.fnamemodify(entry, ':h:t')
    --   return {
    --     value = entry,
    --     display = parent .. '/' .. folder,
    --     ordinal = parent .. '/' .. folder,
    --   }
    -- end,
    attach_mappings = function(_, map)
      map('i', '<CR>', function(prompt_bufnr)
        local entry = require('telescope.actions.state').get_selected_entry()
        require('telescope.actions').close(prompt_bufnr)
        if entry then
          -- fnameescape để path có dấu cách / ký tự đặc biệt (hay gặp trên Windows) không làm hỏng lệnh :cd
          local path = vim.fn.fnameescape(entry.value)
          local switching = vim.fs.normalize(vim.fn.getcwd()) ~= vim.fs.normalize(entry.value)
          vim.cmd.cd(path)
          -- Chọn lại đúng project đang mở (vd chỉ để reveal Neo-tree) thì giữ nguyên buffer
          if switching then close_clean_buffers() end
          -- Từ khi bind_to_cwd=false (xem kickstart/plugins/neo-tree.lua), lệnh "Neotree reveal" trơn
          -- không còn tự đổi root nữa: nó fallback về state.path (root CŨ) chứ không đọc cwd vừa :cd,
          -- nên cây vẫn đứng yên ở project cũ. Truyền thẳng dir= để ép root sang project mới.
          vim.cmd('Neotree focus dir=' .. path)
        end
      end)
      return true
    end,
  })
end, { desc = '[S]earch [P]rojects' })
