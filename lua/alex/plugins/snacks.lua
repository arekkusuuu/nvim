vim.pack.add({
	"https://github.com/folke/snacks.nvim",
})

local header = [[
                                              
       ████ ██████           █████      ██
      ███████████             █████ 
      █████████ ███████████████████ ███   ███████████
     █████████  ███    █████████████ █████ ██████████████
    █████████ ██████████ █████████ █████ █████ ████ █████
  ███████████ ███    ███ █████████ █████ █████ ████ █████
 ██████  █████████████████████ ████ █████ █████ ████ ██████]]

-- The dashboard centers each line on its own: pad them to one width so the logo stays aligned.
local header_lines = vim.split(header, "\n")
local header_width = math.max(unpack(vim.tbl_map(vim.fn.strdisplaywidth, header_lines)))
header = table.concat(vim.tbl_map(function(l)
	return l .. string.rep(" ", header_width - vim.fn.strdisplaywidth(l))
end, header_lines), "\n")

require("snacks").setup({
	bigfile = { enabled = true },
	quickfile = { enabled = true },
	input = { enabled = true },
	image = { enabled = true },
	statuscolumn = { enabled = true, folds = { open = true } },
	notifier = { enabled = true, style = "compact", width = { min = 30, max = 40 }, height = { max = 3 } },
	indent = {
		indent = { char = "▏" },
		scope = { char = "▏" },
		animate = { enabled = false },
	},
	dashboard = {
		preset = {
			header = header,
			keys = {
				{ icon = "\u{f115} ", key = "e", desc = "File Explorer", action = "<cmd>NvimTreeToggle<CR>" },
				{ icon = "\u{f0fbc} ", key = "f", desc = "Find File", action = ":lua Snacks.picker.files()" },
				{ icon = "\u{f002} ", key = "s", desc = "Find Word", action = ":lua Snacks.picker.grep()" },
				{ icon = "\u{f00c} ", key = "t", desc = "TODOs", action = "<cmd>Trouble todo toggle<CR>" },
				{ icon = "\u{f188} ", key = "d", desc = "Diagnostics", action = ":lua Snacks.picker.diagnostics()" },
				{ icon = "\u{f01b} ", key = "u", desc = "Update packages", action = ":lua vim.pack.update()" },
				{ icon = "\u{f011} ", key = "q", desc = "Quit", action = ":qa" },
			},
		},
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1 },
		},
	},
	-- Small popups look like blink's menu: no border, NormalFloat bg, next to the cursor.
	styles = { input = { border = "none", relative = "cursor", row = 1, col = 0, title_pos = "left" } },
	picker = {
		ui_select = true,
		layouts = {
			select = {
				hidden = { "preview" },
				layout = {
					backdrop = false,
					relative = "cursor",
					row = 1,
					col = 0,
					width = 60,
					min_width = 40,
					height = 0.4,
					min_height = 2,
					box = "vertical",
					border = "none",
					{ win = "input", height = 1, border = "none" },
					{ win = "list", border = "none" },
				},
			},
		},
		sources = {
			files = {
				hidden = true,
				ignored = true,
				exclude = { ".git", "node_modules", "dist", ".venv", "target", "*.pyc", "*.o" },
			},
		},
	},
	lazygit = {
		win = {
			on_close = function()
				vim.schedule(function()
					if not _G.LazygitPending then
						return
					end
					local pending = _G.LazygitPending
					_G.LazygitPending = nil
					-- lazygit gives paths relative to the repo root, not to nvim's cwd.
					local root = vim.fs.root(vim.fn.getcwd(), ".git") or vim.fn.getcwd()
					if not vim.startswith(pending.file, "/") then
						pending.file = vim.fs.joinpath(root, pending.file)
					end
					if vim.fn.filereadable(pending.file) == 0 then
						vim.notify(pending.file .. " no longer exists (deleted in the working tree)", vim.log.levels.WARN)
						return
					end
					-- From the tree, open in a file window, or in a new split right of the tree.
					if vim.bo.filetype == "NvimTree" then
						local target = vim.iter(vim.api.nvim_tabpage_list_wins(0)):find(function(w)
							local b = vim.api.nvim_win_get_buf(w)
							return vim.api.nvim_win_get_config(w).relative == "" and vim.bo[b].filetype ~= "NvimTree"
						end)
						if target then
							vim.api.nvim_set_current_win(target)
						else
							vim.cmd("botright vsplit")
							pcall(require("nvim-tree.api").tree.resize)
						end
					end
					vim.cmd.edit(vim.fn.fnameescape(pending.file))
					if pending.line then
						vim.cmd(tostring(pending.line))
					end
				end)
			end,
		},
	},
})

-- Called by the `edit`/`editAtLine` commands of the lazygit config: the file is opened once lazygit closes.
_G.LazygitEdit = function(file, line)
	_G.LazygitPending = { file = file, line = line }
end

local picker = Snacks.picker
local map = vim.keymap.set

map("n", "<leader>ff", function() picker.files() end, { desc = "Find files in cwd" })
map("n", "<leader>fr", function() picker.recent() end, { desc = "Find recent files" })
map("n", "<leader>fs", function() picker.grep() end, { desc = "Find string in cwd" })
map({ "n", "x" }, "<leader>fc", function() picker.grep_word() end, { desc = "Find string under cursor in cwd" })
map("n", "<leader>fb", function() picker.buffers() end, { desc = "Find buffers" })
map("n", "<leader>ft", function() picker.todo_comments() end, { desc = "Find todos" })
map("n", "<leader>D", function() picker.diagnostics() end, { desc = "Workspace diagnostics" })
map("n", "<leader>fn", function() Snacks.notifier.show_history() end, { desc = "Notification history" })
map("n", "<leader>lg", function() Snacks.lazygit() end, { desc = "Open lazygit" })
map("n", "<leader>sm", function() Snacks.zen.zoom() end, { desc = "Maximize/minimize a split" })

-- Set per call, not in `terminal.win`: that one is also inherited by lazygit's float.
local term_win = { position = "bottom", height = 15 }
map("n", "<leader>tt", function()
	Snacks.terminal.toggle(nil, { count = vim.v.count1, win = term_win })
end, { desc = "Toggle terminal" })
for i = 1, 4 do
	map("n", "<leader>t" .. i, function()
		Snacks.terminal.toggle(nil, { count = i, win = term_win })
	end, { desc = "Toggle terminal " .. i })
end

vim.api.nvim_create_autocmd("TermOpen", {
	pattern = "term://*",
	callback = function(ev)
		if vim.api.nvim_buf_get_name(ev.buf):match("lazygit") then
			return
		end
		local opts = { buffer = ev.buf }
		map("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
		map("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
		map("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
		map("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
		map("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
	end,
})

local no_doc_images = {
	html = true,
	css = true,
	scss = true,
	javascript = true,
	javascriptreact = true,
	typescript = true,
	typescriptreact = true,
	vue = true,
	svelte = true,
}
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("snacks_image_no_doc", { clear = true }),
	callback = function(ev)
		if no_doc_images[vim.bo[ev.buf].filetype] then
			vim.b[ev.buf].snacks_image_attached = true
		end
	end,
})

local seen = {}
vim.api.nvim_create_autocmd("BufWinEnter", {
	group = vim.api.nvim_create_augroup("snacks_image_rerender", { clear = true }),
	callback = function(ev)
		if vim.bo[ev.buf].filetype ~= "image" then
			return
		end
		if seen[ev.buf] then
			require("snacks.image.buf").attach(ev.buf)
		end
		seen[ev.buf] = true
	end,
})
vim.api.nvim_create_autocmd({ "BufWipeout", "BufDelete" }, {
	group = "snacks_image_rerender",
	callback = function(ev)
		seen[ev.buf] = nil
	end,
})
