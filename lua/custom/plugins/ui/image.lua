-- snacks.nvim (folke) — CHỈ bật module `image`: hiện ảnh thật trong buffer khi mở
-- png/jpg/gif/webp/svg/pdf..., và ảnh chèn trong markdown. Các module snacks khác
-- mặc định tắt nên không đụng dashboard/noice. (terminal only)
-- Cần terminal hỗ trợ kitty graphics protocol (Ghostty / kitty / WezTerm — Windows: chỉ WezTerm).
-- Ảnh không phải png cần ImageMagick: macOS `brew install imagemagick`,
-- Windows `winget install ImageMagick.ImageMagick`. Kiểm tra: :checkhealth snacks
-- https://github.com/folke/snacks.nvim/blob/main/docs/image.md
if vim.g.vscode ~= nil then return end

vim.pack.add { gh 'folke/snacks.nvim' }

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  image = { enabled = true },
}

require('snacks').setup(config)
