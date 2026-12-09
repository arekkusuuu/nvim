vim.pack.add({
	"https://github.com/nvim-tree/nvim-web-devicons",
	{ src = "https://github.com/akinsho/bufferline.nvim", version = vim.version.range("*") },
})

require("bufferline").setup({
	options = {
		mode = "tabs",
		diagnostics = "nvim_lsp",
		themable = false,
		always_show_bufferline = false,
		separator_style = { "", "" },
		indicator = { style = "none" },
		show_buffer_close_icons = false,
		show_close_icon = false,
		custom_filter = function(buf)
			return vim.bo[buf].filetype ~= "NvimTree"
		end,
	},
	highlights = function(defaults)
		local tree_bg = vim.api.nvim_get_hl(0, { name = "NvimTreeNormal", link = false }).bg
		if not tree_bg then
			return {}
		end
		local dark = {}
		for _, group in ipairs({ "fill", "background", "buffer_selected" }) do
			local bg = defaults.highlights[group].bg
			if bg then
				dark[bg] = true
			end
		end
		local hl = {}
		for name, attrs in pairs(defaults.highlights) do
			for key, value in pairs(attrs) do
				if dark[value] then
					hl[name] = hl[name] or {}
					hl[name][key] = ("#%06x"):format(tree_bg)
				end
			end
		end
		return hl
	end,
})
