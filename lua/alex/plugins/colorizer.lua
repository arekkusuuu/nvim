vim.pack.add({
	"https://github.com/catgoose/nvim-colorizer.lua",
})

require("colorizer").setup({
	filetypes = {
		"*",
		"!nvim-pack",
		"!mason",
		"!snacks_picker_input",
		"!trouble",
		css = { names = true },
		scss = { names = true },
		sass = { names = true },
		less = { names = true },
		html = { names = true },
	},
	user_default_options = {
		names = false,
		RRGGBBAA = true,
		AARRGGBB = true,
		rgb_fn = true,
		hsl_fn = true,
		css_fn = true,
		tailwind = "both",
		tailwind_opts = { update_names = true },
		sass = { enable = true, parsers = { "css" } },
		mode = "virtualtext",
		virtualtext = "󱓻",
		virtualtext_inline = "before",
		virtualtext_mode = "foreground",
	},
})

vim.keymap.set("n", "<leader>ct", "<cmd>ColorizerToggle<cr>", { desc = "Toggle colorizer" })
