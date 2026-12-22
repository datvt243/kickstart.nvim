-- Build step sau khi vim.pack cài/cập nhật plugin (make, :TSUpdate, npm install...).
-- Tách khỏi init.lua để scripts/pack-install.lua (cài máy mới) dùng lại — không có hook thì plugin cài xong thiếu phần build.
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
