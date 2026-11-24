vim.pack.add({
	"https://github.com/goolord/alpha-nvim",
})

local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

local function i(n)
	return vim.fn.nr2char(n)
end

local header = {
	"                                                                       ",
	"                                                                     ",
	"       ████ ██████           █████      ██                     ",
	"      ███████████             █████                             ",
	"      █████████ ███████████████████ ███   ███████████   ",
	"     █████████  ███    █████████████ █████ ██████████████   ",
	"    █████████ ██████████ █████████ █████ █████ ████ █████   ",
	"  ███████████ ███    ███ █████████ █████ █████ ████ █████  ",
	" ██████  █████████████████████ ████ █████ █████ ████ ██████ ",
	"                                                                       ",
}
dashboard.section.header.val = header

dashboard.section.buttons.val = {
	dashboard.button("SPC ee", i(0xf115) .. "  File Explorer", "<cmd>NvimTreeToggle<CR>"),
	dashboard.button("SPC ff", i(0xf0fbc) .. "  Find File", "<cmd>Telescope find_files<CR>"),
	dashboard.button("SPC fs", i(0xf002) .. "  Find Word", "<cmd>Telescope live_grep<CR>"),
	dashboard.button("SPC xt", i(0xf00c) .. "  TODOs", "<cmd>Trouble todo toggle<CR>"),
	dashboard.button("SPC D", i(0xf188) .. "  Diagnostics", "<cmd>Telescope diagnostics<CR>"),
	dashboard.button("u", i(0xf01b) .. "  Update packages", "<cmd>lua vim.pack.update()<CR>"),
	dashboard.button("q", i(0xf011) .. "  Quit", "<cmd>qa<CR>"),
}

alpha.setup(dashboard.opts)

vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])
