# Cài đặt — Windows / macOS / Linux

Các bước: **(1)** cài tool → **(2)** clone config → **(3)** cài plugin lần đầu → **(4)** mở nvim → **(5)** kiểm tra.

> VSCode (vscode-neovim) chỉ cần bước 1 (Neovim + git) và bước 2, rồi cài extension theo mục [VSCode — Extensions cần cài](README.md#vscode--extensions-cần-cài) trong README.

## 1. Tool cần có

| Tool | Dùng cho | Bắt buộc? |
|---|---|---|
| **Neovim ≥ 0.12** | `vim.pack` (plugin manager built-in) chỉ có từ 0.12 | ✅ |
| **git** | `vim.pack` clone plugin | ✅ |
| **tree-sitter-cli ≥ 0.26.1** + **C compiler** + `curl`, `tar` | nvim-treesitter (branch `main`) tải và build parser. Cài tree-sitter-cli qua package manager / GitHub release, **không cài qua npm** | ✅ |
| **Node.js LTS** (kèm npm) | Mason cài `ts_ls`, `vue_ls`, `html`, `tailwindcss`, `eslint`, `prettierd`, `cds_lsp`; vim-import-cost | ✅ nếu code web |
| **ripgrep** (`rg`) | Telescope live grep | ✅ |
| **fd** | Telescope tìm file nhanh hơn | khuyên dùng |
| **make** | build telescope-fzf-native (sort nhanh hơn) và LuaSnip jsregexp (chỉ macOS/Linux) | khuyên dùng |
| **unzip**, **gzip** | Mason giải nén package (Linux) | ✅ trên Linux |
| **Nerd Font** | icon (`vim.g.have_nerd_font = true` trong `lua/options.lua`); chọn font này trong terminal | ✅ |
| ImageMagick + terminal Ghostty / kitty / WezTerm | xem ảnh trong buffer (snacks image); ảnh không phải PNG cần ImageMagick | tuỳ chọn |
| Go | `gopls` chỉ bật khi có `go` | tuỳ chọn |
| Claude Code CLI (`claude`) | claudecode.nvim | tuỳ chọn |

### macOS (Homebrew)

```bash
xcode-select --install          # C compiler (clang) + make
brew install neovim git tree-sitter-cli node ripgrep fd
brew install imagemagick        # tuỳ chọn
brew install --cask font-jetbrains-mono-nerd-font
```

### Linux

**Debian / Ubuntu** — bản `neovim` trong apt thường cũ hơn 0.12, nên cài Neovim và tree-sitter-cli từ GitHub release:

```bash
sudo apt update
sudo apt install -y git build-essential curl tar unzip gzip ripgrep fd-find
sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd      # Ubuntu đặt tên binary là fdfind

# Neovim 0.12.2 (đổi x86_64 → arm64 nếu máy ARM)
curl -LO https://github.com/neovim/neovim/releases/download/v0.12.2/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# tree-sitter-cli (bản mới nhất: https://github.com/tree-sitter/tree-sitter/releases)
curl -L https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz | gunzip > tree-sitter
chmod +x tree-sitter && sudo mv tree-sitter /usr/local/bin/

# Node.js LTS: qua nvm (https://github.com/nvm-sh/nvm) hoặc NodeSource
```

**Arch**:

```bash
sudo pacman -S --needed neovim git base-devel curl tar unzip tree-sitter-cli nodejs npm ripgrep fd imagemagick
```

Nerd Font: tải từ <https://www.nerdfonts.com/font-downloads>, giải nén vào `~/.local/share/fonts`, chạy `fc-cache -f`.

### Windows (PowerShell, winget)

```powershell
winget install Neovim.Neovim Git.Git tree-sitter.tree-sitter-cli OpenJS.NodeJS.LTS BurntSushi.ripgrep.MSVC sharkdp.fd ezwinports.make
winget install ImageMagick.ImageMagick     # tuỳ chọn

# C compiler cho tree-sitter build parser: MSVC (Visual Studio Build Tools, workload C++)
winget install Microsoft.VisualStudio.2022.BuildTools --override "--add Microsoft.VisualStudio.Workload.VCTools --includeRecommended --passive"
```

- Mở **terminal mới** sau khi cài để PATH được cập nhật.
- Nerd Font: tải từ <https://www.nerdfonts.com/font-downloads>, chuột phải file `.ttf` → *Install*, rồi chọn font trong Windows Terminal (Settings → Profile → Appearance).
- Muốn xem ảnh trong nvim thì dùng **WezTerm** (Windows Terminal không hỗ trợ kitty graphics).

## 2. Clone config

| OS | Thư mục config |
|---|---|
| macOS / Linux | `~/.config/nvim` |
| Windows | `%LOCALAPPDATA%\nvim` |

```bash
# macOS / Linux
git clone https://github.com/datvt243/kickstart.nvim.git ~/.config/nvim
cd ~/.config/nvim
```

```powershell
# Windows (PowerShell)
git clone https://github.com/datvt243/kickstart.nvim.git "$env:LOCALAPPDATA\nvim"
cd "$env:LOCALAPPDATA\nvim"
```

Đã có config cũ ở thư mục đó thì đổi tên nó trước (vd `nvim.bak`). Nên đổi tên luôn thư mục data cũ (`~/.local/share/nvim` / `%LOCALAPPDATA%\nvim-data`) để cài sạch.

## 3. Cài plugin lần đầu

Chạy trong thư mục config, **trước** lần mở nvim đầu tiên (lệnh giống nhau trên mọi OS):

```bash
nvim -u NONE --headless -l scripts/pack-install.lua
```

Script cài đủ plugin theo `nvim-pack-lock.json` (đúng revision đã pin) theo từng đợt 8 plugin, và chạy luôn các bước build (`make`, `:TSUpdate`, `npm install`). Thành công sẽ in ra `pack-install: <N> plugin(s) OK`.

> Vì sao không mở thẳng `nvim`: `vim.pack` cài cả lockfile trong **một** lần chờ cứng 120 giây. Trên Windows git clone chậm nên quá giờ → timeout, plugin bị cài dở và config báo lỗi khi load. macOS/Linux thường kịp, nhưng chạy script vẫn an toàn hơn.

## 4. Mở nvim lần đầu

```bash
nvim
```

- **Mason** tự cài LSP server + formatter (`stylua`, `prettierd`...) ở nền, mất vài phút. Xem tiến độ bằng `:Mason`.
- **Treesitter** tự tải parser khi mở một filetype lần đầu.
- Thấy cảnh báo trong lần đầu này thì cứ đợi Mason cài xong rồi mở lại nvim.

## 5. Kiểm tra

```bash
./scripts/health.sh        # Windows: chạy trong Git Bash
```

Kết quả tốt là exit 0 với dòng `DONE ✓ — không có lỗi`. Trong nvim có thể chạy thêm `:checkhealth`: các dòng ERROR "tool not found" (lazygit, gs, mmdc...) là tool tuỳ chọn, không ảnh hưởng.

Sửa config thường xuyên thì bật pre-commit hook (một lần cho mỗi clone) để commit nào làm hỏng config sẽ bị chặn:

```bash
git config core.hooksPath .githooks
```

## Cập nhật config từ máy khác

```bash
git pull
```

Sau đó trong nvim chạy `:lua vim.pack.update(nil, { target = 'lockfile' })`, đọc danh sách thay đổi rồi `:w` để xác nhận. Lệnh này đưa plugin về đúng revision trong lockfile vừa pull về. Plugin mới có trong lockfile sẽ được cài khi khởi động lại nvim.

## Sự cố thường gặp

| Triệu chứng | Cách xử lý |
|---|---|
| `vim/_async.lua:53: timeout` khi mở nvim lần đầu, plugin thiếu | Xoá thư mục `site/pack/core/opt` trong data dir (`~/.local/share/nvim` / `%LOCALAPPDATA%\nvim-data`) rồi chạy lại bước 3 |
| `Failed Git command inside plugin "<tên>"` | Plugin đó cài dở: xoá `site/pack/core/opt/<tên>` trong data dir rồi chạy lại bước 3 |
| `tree-sitter-cli not found` / parser không build được | Cài tree-sitter-cli (không qua npm) và C compiler, mở terminal mới |
| conform báo `prettierd` / `stylua` "not executable" | Mason chưa cài xong: mở `:Mason` đợi xong rồi mở lại nvim |
| Icon hiện thành ô vuông | Terminal chưa dùng Nerd Font |
| Windows: build `npm` báo ENOENT | Node chưa có trong PATH: mở terminal mới sau khi cài Node |

## Tuỳ chọn

- **UI5 / SAPUI5** (Mason không quản được): `npm install -g @ui5-language-assistant/language-server`, xem comment đầu `lua/custom/plugins/tools/ui5.lua`.
- **Claude Code**: cài `claude` CLI để dùng claudecode.nvim.
