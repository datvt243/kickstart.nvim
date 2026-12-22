-- Cài plugin theo nvim-pack-lock.json thành từng đợt nhỏ, cho máy mới (Windows/CI).
-- vim.pack cài cả lockfile trong MỘT lần chờ cứng 120s (vim/_async.lua): git clone chậm trên Windows
-- vượt mức đó → timeout, plugin cài dở. Mỗi vim.pack.add() dưới đây có 120s riêng cho một đợt.
-- Dùng (từ thư mục config): nvim -u NONE --headless -l scripts/pack-install.lua
local BATCH = 8

local config_dir = vim.fn.stdpath 'config'
local lock_path = vim.fs.joinpath(config_dir, 'nvim-pack-lock.json')
local backup = lock_path .. '.bak'
-- Lần chạy trước bị ngắt (Ctrl-C) giữa chừng → lockfile còn nằm ở .bak; trả về trước khi đọc
if not vim.uv.fs_stat(lock_path) and vim.uv.fs_stat(backup) then assert(os.rename(backup, lock_path)) end
local lock = vim.json.decode(table.concat(vim.fn.readfile(lock_path), '\n'))

-- Build hook (make/:TSUpdate/npm) giống lúc mở nvim thường; -u NONE không chạy init.lua nên nạp trực tiếp
dofile(vim.fs.joinpath(config_dir, 'lua', 'custom', 'pack-build.lua'))

-- Tạm cất lockfile: còn lockfile thì lệnh vim.pack đầu tiên sẽ đồng bộ cả file trong một lần (đúng cái timeout cần tránh)
assert(os.rename(lock_path, backup))

local ok, err = pcall(function()
  local specs = {}
  for name, p in pairs(lock.plugins) do
    table.insert(specs, { src = p.src, name = name, version = p.rev })
  end
  for i = 1, #specs, BATCH do
    vim.pack.add(vim.list_slice(specs, i, i + BATCH - 1), { confirm = false, load = false })
  end
end)

-- vim.pack.add vừa ghi lockfile mới (version = rev); trả lại bản gốc trong repo
os.remove(lock_path)
assert(os.rename(backup, lock_path))
if not ok then error(err) end
print(('pack-install: %d plugin(s) OK'):format(vim.tbl_count(lock.plugins)))
