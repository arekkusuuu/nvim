vim.pack.add({
	"https://github.com/folke/noice.nvim",
	"https://github.com/MunifTanjim/nui.nvim",
})

require("noice").setup({
	-- Same look as blink's doc window: no border, NormalFloat bg.
	views = { hover = { border = { style = "none", padding = { 0, 1 } } } },
	cmdline = { view = "cmdline" },
	lsp = {
		signature = { enabled = false },
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
		},
	},
	presets = {
		long_message_to_split = true,
	},
	routes = {
		{
			filter = {
				event = "notify",
				find = "No information available",
			},
			opts = { skip = true },
		},
		{
			filter = { event = "msg_show", find = "written" },
			opts = { skip = true },
		},
	},
})
