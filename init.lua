local is_tty = vim.env.TERM == "linux"
local map = vim.keymap.set

-- ==========================================
-- 1. Цвета и внешний вид (TTY vs GUI-терминал)
-- ==========================================
if is_tty then
  vim.opt.termguicolors = false
  vim.cmd.colorscheme("habamax")
  vim.opt.fillchars = { eob = " ", vert = "|", horiz = "-" }
  vim.opt.listchars = { tab = ">-", trail = "." }
else
  vim.opt.termguicolors = true
  vim.cmd.colorscheme("habamax")
  vim.opt.fillchars = { eob = " " }
  vim.opt.listchars = { tab = "▸ ", trail = "·" }
end

-- ==========================================
-- 2. Базовые настройки редактора
-- ==========================================
vim.g.mapleader = " "
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.mouse = "a" -- В TTY работает при запущенном сервисе gpm

-- Отступы (4 пробела)
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Поиск
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Автодополнение в командной строке
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"
vim.opt.completeopt = "menuone,noselect"

-- ==========================================
-- 3. Кириллица и переключение раскладки
-- ==========================================
-- Работа команд в Normal-режиме на русской раскладке
vim.opt.langmap = "ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz"

-- Встроенная русская раскладка (работает даже без X11/Wayland)
vim.opt.keymap = "russian-jcukenwin"
vim.opt.iminsert = 0 -- По умолчанию английский при входе в Insert
vim.opt.imsearch = 0 -- По умолчанию английский при поиске

-- Переключение раскладки EN/RU по Ctrl + Space (и Ctrl + 6)
map({ "i", "c" }, "<C-Space>", "<C-^>", { desc = "Переключить раскладку EN/RU" })
map({ "i", "c" }, "<C-@>", "<C-^>", { desc = "Переключить раскладку EN/RU (TTY)" })

-- ==========================================
-- 4. Хоткеи: файлы, окна, сплиты и вкладки
-- ==========================================
map("n", "<leader>w", ":w<CR>", { desc = "Сохранить файл" })
map("n", "<leader>q", ":q<CR>", { desc = "Закрыть окно" })
map("n", "<leader>Q", ":qa!<CR>", { desc = "Выйти без сохранения" })
map("n", "<Esc>", ":nohlsearch<CR>", { silent = true, desc = "Снять подсветку поиска" })

-- Сплиты (разделение экрана)
map("n", "<leader>sv", ":vsplit<CR>", { desc = "Вертикальный сплит" })
map("n", "<leader>sh", ":split<CR>", { desc = "Горизонтальный сплит" })
map("n", "<leader>sx", ":close<CR>", { desc = "Закрыть текущий сплит" })

-- Навигация между окнами через Ctrl + hjkl
map("n", "<C-h>", "<C-w>h", { desc = "Окно влево" })
map("n", "<C-j>", "<C-w>j", { desc = "Окно вниз" })
map("n", "<C-k>", "<C-w>k", { desc = "Окно вверх" })
map("n", "<C-l>", "<C-w>l", { desc = "Окно вправо" })

-- Изменение размера окон через Ctrl + стрелки
map("n", "<C-Up>", ":resize +2<CR>", { silent = true })
map("n", "<C-Down>", ":resize -2<CR>", { silent = true })
map("n", "<C-Left>", ":vertical resize -2<CR>", { silent = true })
map("n", "<C-Right>", ":vertical resize +2<CR>", { silent = true })

-- Вкладки (Tabs) и буферы
map("n", "<leader>tn", ":tabnew<CR>", { desc = "Новая вкладка" })
map("n", "<leader>tx", ":tabclose<CR>", { desc = "Закрыть вкладку" })
map("n", "<S-l>", ":bnext<CR>", { silent = true, desc = "Следующий буфер" })
map("n", "<S-h>", ":bprevious<CR>", { silent = true, desc = "Предыдущий буфер" })

-- ==========================================
-- 5. Проводник и поиск без плагинов
-- ==========================================
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
map("n", "<leader>e", ":Ex<CR>", { desc = "Открыть проводник" })

-- Рекурсивный поиск файлов через :find
vim.opt.path:append("**")
vim.opt.wildignore:append({ "*.o", "*.obj", "*.git/*", "*/node_modules/*", "*.pyc" })
map("n", "<leader>ff", ":find ", { desc = "Найти файл по имени" })

-- Поиск текста по проекту через :grep (ripgrep или стандартный grep)
if vim.fn.executable("rg") == 1 then
  vim.opt.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git'"
  vim.opt.grepformat = "%f:%l:%c:%m"
else
  vim.opt.grepprg = "grep -rnI --exclude-dir=.git"
end

vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  pattern = "[^l]*",
  command = "cwindow",
})

map("n", "<leader>fg", ":grep ", { desc = "Поиск текста по проекту" })
map("n", "<leader>fw", ":grep <C-r><C-w><CR>", { desc = "Найти слово под курсором" })

-- ==========================================
-- 6. Буфер обмена (TTY-файл / OSC 52 / Система)
-- ==========================================
if is_tty then
  vim.g.clipboard = {
    name = "tty-file-clipboard",
    copy = {
      ["+"] = { "sh", "-c", "cat > /tmp/nvim_tty_clip" },
      ["*"] = { "sh", "-c", "cat > /tmp/nvim_tty_clip" },
    },
    paste = {
      ["+"] = { "sh", "-c", "cat /tmp/nvim_tty_clip 2>/dev/null || true" },
      ["*"] = { "sh", "-c", "cat /tmp/nvim_tty_clip 2>/dev/null || true" },
    },
    cache_enabled = 0,
  }
elseif vim.env.SSH_TTY then
  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = require("vim.ui.clipboard.osc52").paste("+"),
      ["*"] = require("vim.ui.clipboard.osc52").paste("*"),
    },
  }
end

map({ "n", "v" }, "<leader>y", '"+y', { desc = "Копировать в общий буфер" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Вставить из общего буфера" })

-- ==========================================
-- 7. Статусная строка без плагинов
-- ==========================================
_G.statusline_keymap = function()
  return vim.bo.iminsert == 1 and "RU" or "EN"
end

_G.statusline_mode = function()
  local modes = {
    n = "NORM",
    i = "INS",
    v = "VIS",
    V = "V-LINE",
    ["\22"] = "V-BLOCK",
    c = "CMD",
    R = "REPL",
    t = "TERM",
  }
  local m = vim.api.nvim_get_mode().mode
  return modes[m] or m
end

vim.opt.laststatus = 2
vim.opt.showmode = false

vim.opt.statusline = table.concat({
  " [%{v:lua.statusline_mode()}]",
  " %f",
  " %m%r",
  "%=",
  "[%{v:lua.statusline_keymap()}] ",
  "%{&fileencoding?&fileencoding:&encoding} ",
  "[%{&fileformat}] ",
  "%y ",
  "%l:%c (%p%%) ",
})

-- ==========================================
-- 8. Восстановление позиции курсора
-- ==========================================
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("RestoreCursor", { clear = true }),
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local lcount = vim.api.nvim_buf_line_count(args.buf)
    local excluded_ft = { gitcommit = true, gitrebase = true }

    if not excluded_ft[vim.bo[args.buf].filetype] and mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
      vim.cmd("normal! zz")
    end
  end,
})
