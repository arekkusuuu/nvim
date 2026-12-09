vim.pack.add({
	"https://github.com/sindrets/diffview.nvim",
})

local close = { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" } }

require("diffview").setup({
	enhanced_diff_hl = true,
	keymaps = { view = { close }, file_panel = { close }, file_history_panel = { close } },
})

vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<CR>", { desc = "Diff working tree" })
vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", { desc = "File history" })
vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory<CR>", { desc = "Repo history" })
