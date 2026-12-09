vim.pack.add({
	"https://github.com/folke/tokyonight.nvim",
	{ src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
})

local function on_load(pattern, setup)
	vim.api.nvim_create_autocmd("ColorSchemePre", { pattern = pattern, once = true, callback = setup })
end

on_load("tokyonight*", function()
	require("tokyonight").setup({
		style = "night",
		transparent = false,
	})
end)

on_load("catppuccin*", function()
	require("catppuccin").setup({
		flavour = "macchiato",
		background = {
			light = "latte",
			dark = "mocha",
		},
		transparent_background = false,
		float = {
			transparent = false,
			solid = false,
		},
		term_colors = false,
		dim_inactive = {
			enabled = false,
			shade = "dark",
			percentage = 0.15,
		},
		no_italic = false,
		no_bold = false,
		no_underline = false,
		styles = {
			comments = { "italic" },
			conditionals = { "italic" },
			loops = {},
			functions = {},
			keywords = {},
			strings = {},
			variables = {},
			numbers = {},
			booleans = {},
			properties = {},
			types = {},
			operators = {},
		},
		lsp_styles = {
			virtual_text = {
				errors = { "italic" },
				hints = { "italic" },
				warnings = { "italic" },
				information = { "italic" },
				ok = { "italic" },
			},
			underlines = {
				errors = { "underline" },
				hints = { "underline" },
				warnings = { "underline" },
				information = { "underline" },
				ok = { "underline" },
			},
			inlay_hints = {
				background = true,
			},
		},
		color_overrides = {},
		custom_highlights = {},
		auto_integrations = true,
	})
end)
