vim.pack.add({
	"https://github.com/nvim-tree/nvim-tree.lua",
	"https://github.com/nvim-tree/nvim-web-devicons",
})

local nvimtree = require("nvim-tree")

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

nvimtree.setup({
	view = {
		width = 40,
		relativenumber = true,
	},
	renderer = {
		root_folder_label = ":~",
		highlight_git = "name",
		indent_markers = {
			enable = true,
			icons = { corner = "╰" },
		},
		icons = {
			git_placement = "signcolumn",
			glyphs = {
				git = {
					unstaged = "●",
					staged = "✓",
					unmerged = "\u{e727}",
					renamed = "➜",
					untracked = "★",
					deleted = "\u{f458}",
					ignored = "◌",
				},
				folder = {
					arrow_closed = "\u{f460}",
					arrow_open = "\u{f47c}",
				},
			},
		},
	},
	actions = {
		open_file = {
			window_picker = {
				enable = false,
			},
		},
	},
	filters = {
		custom = { ".DS_Store", "^\\.git$" },
	},
	git = {
		ignore = false,
	},
})

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		local bg = vim.api.nvim_get_hl(0, { name = "NvimTreeNormal", link = false }).bg
		if bg then
			vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { fg = bg, bg = bg })
		end
	end,
})

local keymap = vim.keymap

keymap.set("n", "<leader>ee", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
keymap.set("n", "<leader>ef", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Toggle file explorer on current file" })
keymap.set("n", "<leader>ec", "<cmd>NvimTreeCollapse<CR>", { desc = "Collapse file explorer" })
keymap.set("n", "<leader>er", "<cmd>NvimTreeRefresh<CR>", { desc = "Refresh file explorer" })
