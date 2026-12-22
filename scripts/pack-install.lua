-- Cài plugin theo nvim-pack-lock.json thành từng đợt nhỏ, cho máy mới (Windows/CI).
-- vim.pack cài cả lockfile trong MỘT lần chờ cứng 120s (vim/_async.lua): git clone chậm trên Windows
-- vượt mức đó → timeout, plugin cài dở. Mỗi vim.pack.add() dưới đây có 120s riêng cho một đợt.
-- Dùng (từ thư mục config): nvim --clean --headless -l scripts/pack-install.lua
local BATCH = 8

local lock_path = vim.fs.joinpath(vim.fn.stdpath 'config', 'nvim-pack-lock.json')
local lock = vim.json.decode(table.concat(vim.fn.readfile(lock_path), '\n'))

-- Tạm cất lockfile: còn lockfile thì lệnh vim.pack đầu tiên sẽ đồng bộ cả file trong một lần (đúng cái timeout cần tránh)
local backup = lock_path .. '.bak'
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
