vim.pack.add({
	"https://github.com/zbirenbaum/copilot.lua",
})

require("copilot").setup({
	server = { type = "binary" },
	panel = { enabled = false },
	suggestion = {
		enabled = true,
		auto_trigger = true,
		hide_during_completion = false,
		debounce = 15,
		max_lines = nil,
		trigger_on_accept = true,
		keymap = {
			accept = "<Tab>",
			accept_word = "<C-l>",
			accept_line = false,
			next = "<M-]>",
			prev = "<M-[>",
			dismiss = "<C-]>",
			toggle_auto_trigger = false,
		},
	},
	filetypes = {
		yaml = true,
		markdown = false,
		help = false,
		gitcommit = false,
		gitrebase = false,
		hgcommit = false,
		svn = false,
		cvs = false,
		snacks_picker_input = false,
		["."] = false,
	},
})

local suggestion = require("copilot.suggestion")
local accept = suggestion.accept
suggestion.accept = function(modifier)
	local was_visible = suggestion.is_visible()
	accept(modifier)
	if was_visible then
		vim.schedule(function()
			if not suggestion.is_visible() then
				accept()
			end
		end)
	end
end

local client = require("copilot.client")
local command = require("copilot.command")
local manual = false
local disable, enable, teardown = command.disable, command.enable, client.teardown
command.disable = function()
	manual = true
	disable()
end
command.enable = function()
	manual = false
	enable()
end
local restarts = 0
client.teardown = function()
	teardown()
	if manual or vim.v.exiting ~= vim.NIL or restarts >= 5 then
		return
	end
	restarts = restarts + 1
	vim.defer_fn(function()
		if not manual and client.is_disabled() then
			client.setup()
		end
	end, 1000)
end

local function set_hl()
	vim.api.nvim_set_hl(0, "CopilotSuggestion", { fg = "#6c7086", ctermfg = 244 })
end
set_hl()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("alex_copilot", { clear = true }),
	callback = set_hl,
})
