# Quy tắc cài plugin — Neovim Config

> Các tham chiếu `## ...` / `### ...` bên dưới là các mục trong `CLAUDE.md`.

Mỗi plugin mới phải qua đủ 3 cổng. Fail một cổng → không cài / không commit.

## A. Trước khi cài — có đáng cài không?
1. **Built-in trước.** Neovim 0.12 đã có sẵn: `gc` comment, `vim.snippet`, `vim.lsp.config`/`vim.lsp.enable`, completion LSP, `vim.pack`, winbar, inlay hints, `:Inspect`. Built-in làm được thì không cài plugin.
2. **Plugin sẵn có trước.** Đã cài `mini.*` (ai/surround/move/icons) và `snacks.nvim` (đang chỉ bật `image`) — module có sẵn trong 2 bộ này làm được thì bật module, không cài thêm repo.
3. **Không trùng chức năng.** Không để 2 plugin cùng một việc (2 autopairs, 2 file explorer, 2 notify...). Thay plugin thì gỡ cái cũ trong cùng commit (xem mục D).
4. **Uy tín, lấy số thật** (`/plugin-search`): star, commit gần nhất, issue mở, có tag release không. **Archived hoặc >12 tháng không commit → không cài.**
5. **Dependency nhẹ.** Mỗi dependency mới (plenary, nui, ...) tính như một plugin, cũng phải qua cổng A. `nvim-web-devicons` thì không cần cài — `mini.icons` đã mock nó.
6. **Tool ngoài** (`make`, `cargo`, `node`, ImageMagick, binary build sẵn) phải có trên cả macOS lẫn Windows, nếu không thì phải guard `vim.fn.has 'win32'` hoặc guard theo `vim.fn.executable 'x' == 1`.

## B. Khi viết file plugin
1. **Một plugin, một file**, đặt đúng thư mục category trong `lua/custom/plugins/`; nhớ cập nhật cây `## File structure`.
2. **Guard môi trường ở dòng đầu** (terminal-only / VSCode-only, xem `## Important patterns`). Mặc định là terminal-only, trừ khi plugin thật sự cần chạy trong VSCode.
3. **Pin version:** plugin có tag semver → `version = vim.version.range 'X.*'` (như blink-cmp, luasnip). Chỉ theo branch (`'main'`) khi repo không có release.
4. **`vim.pack.add` + một block `local config`** (xem `### Plugin setup config`).
5. **Lazy-load là mặc định** — dùng một trong các mẫu ở `### Lazy-load`. Chỉ load ngay khi plugin nằm trong danh sách "Không lazy-load" ở đó; trường hợp nào khác load ngay thì phải ghi một dòng comment giải thích lý do.
6. **Không `require` plugin khác ở top-level.** Chỗ tích hợp với plugin tùy chọn (extension của telescope, source của blink...) dùng `pcall(require, 'x')`, để tắt plugin này không làm crash plugin kia.
7. **Build step** (`make`, `cargo build`...) đặt trong hook `PackChanged` ở Section 2 của `init.lua`, tuyệt đối không chạy lúc startup.
8. **Autocmd phải nằm trong augroup** có `{ clear = true }` — nếu không, mỗi lần `:ReloadConfig` sẽ nhân đôi handler.
9. **Keymap:** trước khi gán, chạy `:verbose nmap <key>` để kiểm tra xung đột; bắt buộc có `desc` (which-key cần), comment + dòng trống (theo `## Working rules`), và cập nhật `keymaps-*.md`.
10. **Không tạo global mới** ngoài `lua/globals/init.lua`.
11. **Có cờ tắt:** plugin không phải lõi thì thêm `local enabled = true` ở đầu file (mẫu `ui/bufferline.lua`), để tắt nhanh khi có lỗi mà không phải xoá file.

## C. Sau khi cài — verify (đọc output thật, không suy luận)
1. **`./scripts/health.sh` exit 0**, ERROR = 0, số WARNING **không tăng** so với trước khi cài (baseline 2026-12-22: 54 WARNING).
2. **Startup** (bước [4/4]): so với lúc trước khi cài, tăng quá **5 ms** thì phải lazy-load hoặc ghi rõ lý do (baseline 2026-12-22: 141 ms).
3. **Thử trigger thật:** mở một file đúng filetype, dùng từng keymap/command mới, rồi `:ReloadConfig` 2 lần — không có lỗi, không có handler hay notify bị nhân đôi.
4. **VSCode:** mở VSCode, xem Output → vscode-neovim không có lỗi (kể cả khi plugin đã được guard terminal-only).
5. **Windows:** chạy được trên máy Windows thì chạy `nvim --headless "+checkhealth" "+w health.txt" +qa`; không có máy thì rà tĩnh theo checklist ở `## Working rules` và ghi chú lại "chưa test end-to-end trên Windows".

## D. Gỡ plugin
Xoá file plugin → chạy `:lua vim.pack.del { '<tên-repo>' }` (không chạy thì thư mục plugin vẫn nằm lại trên đĩa) → gỡ keymap và cập nhật `keymaps-*.md` → xoá dòng tương ứng trong `## File structure` → chạy lại `health.sh`.

## E. `:PackUpdate`
Trong buffer xác nhận, đọc changelog/commit trước khi `:w`; thấy `BREAKING`/`!:` thì đọc release note trước. Nên update từng đợt nhỏ, không update tất cả cùng lúc ngay trước một ngày làm việc quan trọng. Sau khi update chạy lại cổng C1–C3.
