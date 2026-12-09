vim.pack.add({
	"https://github.com/mawkler/modicator.nvim",
})

require("modicator").setup({
	highlights = { defaults = { bold = true } },
	integration = {
		-- The flat lualine theme puts the mode color in section a's fg, not its bg.
		lualine = { enabled = true, mode_section = "a", highlight = "fg" },
	},
})
