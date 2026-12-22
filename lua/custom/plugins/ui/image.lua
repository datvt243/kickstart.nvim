-- snacks.nvim (folke) — CHỈ bật module `image` + `bigfile`:
-- image: hiện ảnh thật trong buffer khi mở png/jpg/gif/webp/svg/pdf..., và ảnh chèn trong markdown.
-- bigfile: file > 1.5MB hoặc dòng trung bình > 10000 ký tự (minified) → filetype `bigfile`,
-- nên treesitter/LSP không attach; colorizer/ibl/ufo exclude `bigfile` trong file riêng của chúng.
-- Các module snacks khác mặc định tắt nên không đụng dashboard/noice. (terminal only)
-- Cần terminal hỗ trợ kitty graphics protocol (Ghostty / kitty / WezTerm — Windows: chỉ WezTerm).
-- Ảnh không phải png cần ImageMagick: macOS `brew install imagemagick`,
-- Windows `winget install ImageMagick.ImageMagick`. Kiểm tra: :checkhealth snacks
-- https://github.com/folke/snacks.nvim/blob/main/docs/image.md
if vim.g.vscode ~= nil then return end

vim.pack.add { gh 'folke/snacks.nvim' }

-- ═══ CONFIG — chỉnh giá trị plugin ở đây; setup(config) bên dưới dùng lại ═══
local config = {
  image = { enabled = true },
  -- line_length mặc định 1000 bắt nhầm file 1 dòng vài KB (json/svg nhỏ); 10000 vẫn bắt file minified thật
  bigfile = { enabled = true, line_length = 10000 },
}

require('snacks').setup(config)
