-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local set = vim.keymap.set
local del = vim.keymap.del

-- NOTE: 这里 remap 设置为 false 表示非递归映射，因为 <C-o> 设置了打开浮动窗口，如果是递归映射会导致触发这个映射
set({ "n" }, "<C-y>", "<C-o>", { desc = "Jump List Backwards", remap = false })

-- 删除默认配置，不然快速按下 <leader>wr 不会触发（新版本已修复）
-- del("n", "<leader>w")
set("n", "<leader>wb", "<C-W>s", { desc = "Split window below", remap = true })
set("n", "<leader>wr", "<C-W>v", { desc = "Split window right", remap = true })
set("n", "<leader>wo", "<C-W>o", { desc = "Only keep current window", remap = true })
set("n", "<leader>we", "<C-W>=", { desc = "Equal window size", remap = true })
set("n", "<leader>wk", "5<C-W>+", { desc = "Increase window height", remap = true })
set("n", "<leader>wj", "5<C-W>-", { desc = "Decrease window height", remap = true })
set("n", "<leader>wh", "5<C-W><", { desc = "Decrease window width", remap = true })
set("n", "<leader>wl", "5<C-W>>", { desc = "Increase window width", remap = true })
-- 移除，LazyVim 已支持
-- set("n", "<leader>wm", "<C-W>_<C-W>|", { desc = "Maximize window", remap = true })

-- move lines
set("v", "J", ":move '>+1<cr>gv=gv", { desc = "Move down", silent = true })
set("v", "K", ":move '<-2<cr>gv=gv", { desc = "Move up", silent = true })

-- file
del("n", "<leader>fn")
-- 注意，避免写 : 加命令的形式执行命令，不然底部栏会切换到 command 模式而导致闪烁
set("n", "<leader>fs", "<cmd>w!<cr>", { desc = "Force Save", silent = true })
set("n", "<leader>fq", "<cmd>wq<cr>", { desc = "Save and Quit", silent = true })
set("n", "<leader>fn", "<cmd>noa w!<cr>", { desc = "Force Save Without Autocommands", silent = true })
set("n", "<leader>fN", "<cmd>enew<cr>", { desc = "New Buffer", silent = true })

-- edit
-- bug with WhichKey: https://github.com/folke/which-key.nvim/issues/271
set({ "n", "v" }, "d", '"_d', { desc = "Delete (Keep Registers)" })
set({ "n", "v" }, "dd", '"_dd', { desc = "Delete Line (Keep Registers)" })
set("n", "D", '"_D', { desc = "Delete to End of Line (Keep Registers)" })
set("v", "D", '"_D', { desc = "Delete Lines or Block to End (Keep Registers)" })
set({ "n", "v" }, "c", '"_c', { desc = "Change (Keep Registers)" })
set({ "n", "v" }, "cc", '"_cc', { desc = "Change Line (Keep Registers)" })
set("n", "C", '"_C', { desc = "Change to End of Line (Keep Registers)" })
set("v", "C", '"_C', { desc = "Change Lines or Block to End (Keep Registers)" })
set("n", "s", '"_s', { desc = "Substitute Character (Keep Registers)" })
set("v", "s", '"_s', { desc = "Substitute Selection (Keep Registers)" })
set("n", "S", '"_S', { desc = "Substitute Line (Keep Registers)" })
set("v", "S", '"_S', { desc = "Substitute Selected Lines (Keep Registers)" })
set("n", "X", "yydd", { desc = "Cut Line" })
set("v", "p", '"_dp', { desc = "Paste (Keep Registers)" })

-- cmdline
set("c", "<C-j>", "<C-n>", { desc = "Select Next Item", remap = true })
set("c", "<C-k>", "<C-p>", { desc = "Select Prev Item", remap = true })

-- quit all
set("n", "<leader>qq", function()
  -- 退出之前，关闭所有 floaterm
  vim.api.nvim_command("FloatermKill!")
  vim.api.nvim_command("qa")
end, { desc = "Quit All" })

-- reload
set("n", "<leader>rh", "<cmd>syntax sync fromstart<cr>", { desc = "Resync Syntax from Start", silent = true })

-- diff file
-- 标记一个 buffer，当标记到两个及以上 buffer 后，开启 diff
set("n", "<leader>Dt", "<cmd>diffthis<cr>", { desc = "Enable Diff in Current Window", silent = true })
-- 当有 split 时，直接开启 diff
set("n", "<leader>Ds", "<cmd>windo diffthis<cr>", { desc = "Enable Diff in All Windows", silent = true })
-- 退出 diff
set("n", "<leader>Do", "<cmd>diffoff<cr>", { desc = "Disable Diff in Current Window", silent = true })

-- 用法参考 LazyVim（https://github.dev/LazyVim/LazyVim）搜索 snacks.toggle
Snacks.toggle({
  name = "Transparent Background",
  get = function()
    return vim.g.transparent_enabled == true
  end,
  set = function(enabled)
    if enabled then
      vim.api.nvim_command("TransparentEnable")
    else
      vim.api.nvim_command("TransparentDisable")
    end
  end,
}):map("<leader>ub")

-- Tab page
-- reference: https://neovim.io/doc/user/tabpage.html
set("n", "<leader>th", "<cmd>tabprevious<cr>", { desc = "Tab Previous", silent = true })
set("n", "<leader>tl", "<cmd>tabnext<cr>", { desc = "Tab Next", silent = true })
set("n", "<leader>tc", "<cmd>tabclose<cr>", { desc = "Tab Close", silent = true })
set("n", "<leader>tO", "<cmd>tabonly<cr>", { desc = "Tab Close Other", silent = true })
set("n", "<leader>tH", "<cmd>tabfirst<cr>", { desc = "Tab First", silent = true })
set("n", "<leader>tL", "<cmd>tablast<cr>", { desc = "Tab Last", silent = true })
-- 新建一个 tab 时，不创建一个新的 buffer 而是使用当前 buffer
-- https://vi.stackexchange.com/questions/6746/how-can-i-open-a-buffer-in-a-new-tab-leaving-the-current-window-and-buffer-intac
set("n", "<leader>tn", "<cmd>tabe %<cr>", { desc = "Open Current File in New Tab", silent = true })

-- 当前行的 Git 历史
del("n", "<leader>gb")
set("n", "<leader>gl", function()
  -- 设置浮动窗口样式
  Snacks.git.blame_line({ win = { backdrop = 100, width = 0.9, height = 0.9 } })
end, { desc = "Git Line History" })

-- lazy
del("n", "<leader>l")
del("n", "<leader>L")
set("n", "<leader>ll", "<cmd>Lazy<cr>", { desc = "Lazy" })
-- 将插件版本重置到 lock 版本
set("n", "<leader>lr", "<cmd>Lazy restore<cr>", { desc = "Lazy Restore" })
set("n", "<leader>lc", function()
  -- 给 changelog 浮窗补上边框、并调大到与 Lazy(<leader>ll) 一致的尺寸
  Snacks.config.style("news", { border = "rounded", width = 0.8, height = 0.8 })
  LazyVim.news.changelog()
end, { desc = "LazyVim Changelog" })

-- 禁用 LazyVim 默认的终端快捷键映射，防止冲突
del("n", "<leader>ft")
del("n", "<leader>fT")

-- Supermaven 开关
Snacks.toggle({
  name = "Supermaven",
  get = function()
    local api = require("supermaven-nvim.api")
    return api.is_running() or false
  end,
  set = function(enabled)
    local api = require("supermaven-nvim.api")
    if enabled then
      api.start()
    else
      api.stop()
    end
  end,
}):map("<leader>ast")

-- 使用 <leader>N 代替，避免 org-roam 键位冲突
del("n", "<leader>n")

-- 显示最大字数竖线
Snacks.toggle({
  name = "Column Guide (80)",
  get = function()
    return vim.o.colorcolumn ~= ""
  end,
  set = function(enabled)
    if enabled then
      vim.opt.colorcolumn = "80"
    else
      vim.opt.colorcolumn = ""
    end
  end,
}):map("<leader>uB")

local function copy_location(is_visual)
  -- 1. 处理模式差异
  local start_line, end_line

  if is_visual then
    -- 退出可视模式以更新标记
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "x", false)
    start_line = vim.api.nvim_buf_get_mark(0, "<")[1]
    end_line = vim.api.nvim_buf_get_mark(0, ">")[1]
  else
    -- Normal 模式下，起始和结束行都是当前行
    local cursor_line = vim.api.nvim_win_get_cursor(0)[1]
    start_line, end_line = cursor_line, cursor_line
  end

  -- 2. 获取文件路径 (相对路径)
  local file_path = vim.fn.expand("%:.")
  if file_path == "" then
    file_path = "[No Name]"
  end

  -- 3. 格式化：单行显示 "file:10"，范围显示 "file:10-20"
  local result
  if start_line == end_line then
    result = string.format("%s:%d", file_path, start_line)
  else
    result = string.format("%s:%d-%d", file_path, start_line, end_line)
  end

  -- 4. 写入剪贴板
  vim.fn.setreg("+", result)
  vim.fn.setreg('"', result)

  vim.notify("已复制: " .. result, vim.log.levels.INFO)
end

-- Normal 模式：复制当前行号
set("n", "<leader>cr", function()
  copy_location(false)
end, { desc = "Copy File Location", silent = true })

-- Visual 模式：复制选区行号范围
set("v", "<leader>cr", function()
  copy_location(true)
end, { desc = "Copy File Location Range", silent = true })

-- Neovim 0.13+ 原生多光标：保留 <C-h/j/k/l> 切窗口的同时，在 Normal 模式按 <Esc> 顺手清除多光标
set("n", "<Esc>", function()
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
  if vim.fn.has("nvim-0.13") == 1 then
    local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
    if #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0 then
      vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
    end
  end
  return "<Esc>"
end, { expr = true, desc = "Escape, Clear hlsearch and Multicursors" })
