-- todo-comments.nvim: highlight TODO/FIXME/NOTE/HACK/WARN trong comment (terminal only)
-- https://github.com/folke/todo-comments.nvim
if vim.g.vscode ~= nil then return end

vim.pack.add { gh 'folke/todo-comments.nvim' }

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  signs = false,
}

-- Dời setup ra sau khởi động (vim.schedule): không cần cho khung hình đầu tiên
vim.schedule(function() require('todo-comments').setup(config) end)
