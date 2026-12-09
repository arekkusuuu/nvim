vim.pack.add({
	"https://github.com/folke/noice.nvim",
	"https://github.com/MunifTanjim/nui.nvim",
	"https://github.com/rcarriga/nvim-notify",
})

require("notify").setup({
	max_width = 40,
	max_height = 3,
	render = "wrapped-compact",
	stages = "fade",
})

require("noice").setup({
	cmdline = { view = "cmdline" },
	lsp = {
		override = {
			["vim.lsp.util.convert_input_to_markdown_lines"] = true,
			["vim.lsp.util.stylize_markdown"] = true,
			["cmp.entry.get_documentation"] = true,
		},
	},
	presets = {
		lsp_doc_border = true,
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
