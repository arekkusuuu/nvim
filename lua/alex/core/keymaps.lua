local opts = { noremap = true, silent = true }

vim.g.mapleader = " "

local keymap = vim.keymap

keymap.set("i", "jk", "<ESC>", { desc = "Exit insert mode with jk" })

keymap.set("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })

keymap.set("n", "<leader>pf", function()
	require("alex.utils.paste").paste_files()
end, { desc = "Paste files/folders from system clipboard" })
keymap.set("n", "<Esc>", ":nohlsearch<CR>", { desc = "Clear search", silent = true })

vim.keymap.set("n", "<leader>y", ":co.<CR>", { desc = "Duplicate line below", silent = true })
vim.keymap.set("v", "<leader>y", ":co '><CR>gv", { desc = "Duplicate selection below", silent = true })

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "moves lines down in visual selection", silent = true })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "moves lines up in visual selection", silent = true })

keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" })
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" })

keymap.set("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" })
keymap.set("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" })
keymap.set("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" })
keymap.set("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close current split" })

for _, dir in ipairs({ "h", "j", "k", "l" }) do
	keymap.set("n", "<C-" .. dir .. ">", "<C-w>" .. dir, { desc = "Go to window " .. dir })
end

keymap.set("n", "<leader>to", "<cmd>tabnew<CR>", { desc = "Open new tab" })
keymap.set("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close current tab" })
keymap.set("n", "<leader>tn", "<cmd>tabn<CR>", { desc = "Go to next tab" })
keymap.set("n", "<leader>tp", "<cmd>tabp<CR>", { desc = "Go to previous tab" })
keymap.set("n", "<leader>tf", "<cmd>tabnew %<CR>", { desc = "Open current buffer in new tab" })

vim.keymap.set("v", "<", "<gv", opts)
vim.keymap.set("v", ">", ">gv", opts)

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank({ higroup = "Visual" })
	end,
})

vim.keymap.set("n", "gx", function()
	local line = vim.api.nvim_get_current_line()
	local url = line:match("https?://[%w-._~:/?#%[%]@!$&'()*+,;=%%]+")
	if url then
		vim.ui.open(url)
	else
		print("No URL found on this line")
	end
end, { desc = "Open URL under cursor" })
