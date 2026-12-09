vim.pack.add({
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1") },
	"https://github.com/folke/lazydev.nvim",
})

require("lazydev").setup({})

require("blink.cmp").setup({
	keymap = {
		preset = "enter",
		-- Falls back to copilot's <Tab> when the menu is closed (copilot is hidden while it is open).
		["<Tab>"] = { "accept", "snippet_forward", "fallback" },
		["<C-j>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<C-b>"] = { "scroll_documentation_up", "fallback" },
		["<C-f>"] = { "scroll_documentation_down", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	completion = {
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 400,
			draw = function(opts)
				if opts.item.client_name ~= "jdtls" or not opts.item.documentation then
					return opts.default_implementation()
				end
				local lines = vim.lsp.util.convert_input_to_markdown_lines(opts.item.documentation)
				local code = false
				for i, line in ipairs(lines) do
					if line:match("^%s*```") then
						code = not code
					elseif not code then
						-- Concealed Java URLs still occupy wrapped screen lines.
						lines[i] = line:gsub("(%b[])(%b())", function(label)
							return label:sub(2, -2)
						end)
					end
				end
				opts.default_implementation({ documentation = { kind = "markdown", value = table.concat(lines, "\n") } })
			end,
		},
		ghost_text = { enabled = false },
	},
	signature = { enabled = true },
	sources = {
		default = { "lazydev", "lsp", "path", "snippets", "buffer" },
		providers = {
			lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
			lsp = {
				transform_items = function(_, items)
					for _, item in ipairs(items) do
						if item.client_name == "jdtls" and item.kind == vim.lsp.protocol.CompletionItemKind.EnumMember then
							item.label = item.filterText or item.label
						end
					end
					return items
				end,
			},
		},
	},
	fuzzy = { implementation = "prefer_rust_with_warning" },
	cmdline = {
		enabled = true,
		keymap = {
			preset = "cmdline",
			-- The preset's <Tab> skips the preselected first item: accept it instead.
			["<Tab>"] = { "accept", "show_and_insert", "fallback" },
			["<C-j>"] = { "select_next", "fallback" },
			["<C-k>"] = { "select_prev", "fallback" },
		},
	},
})

-- copilot.lua's hide_during_completion only knows nvim-cmp.
for _, event in ipairs({ "BlinkCmpMenuOpen", "BlinkCmpMenuClose" }) do
	vim.api.nvim_create_autocmd("User", {
		pattern = event,
		callback = function()
			vim.b.copilot_suggestion_hidden = event == "BlinkCmpMenuOpen"
		end,
	})
end
