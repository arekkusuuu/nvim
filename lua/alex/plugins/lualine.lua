vim.pack.add({
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/nvim-tree/nvim-web-devicons",
})

local lualine = require("lualine")

local tree_folder = {
	function()
		return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
	end,
	icon = "󰉋",
}

local function formatter()
	if vim.b.formatter == nil then
		local names = vim.tbl_map(function(f)
			return f.name
		end, require("conform").list_formatters_to_run(0))
		vim.b.formatter = table.concat(names, " ")
	end
	return vim.b.formatter
end
vim.api.nvim_create_autocmd({ "BufEnter", "FileType", "BufWritePost" }, {
	callback = function(args)
		vim.b[args.buf].formatter = nil
	end,
})

local written, written_count = "", 0
local written_timer = vim.uv.new_timer()
vim.api.nvim_create_autocmd("BufWritePost", {
	callback = function(args)
		-- :wa fires BufWritePost once per buffer in the same tick: count only that batch.
		if written_count == 0 then
			vim.schedule(function()
				written_count = 0
			end)
		end
		written_count = written_count + 1
		written = written_count == 1 and ("\u{f00c} " .. vim.fn.fnamemodify(args.file, ":t") .. " written")
			or ("\u{f00c} " .. written_count .. " files written")
		written_timer:start(3000, 0, vim.schedule_wrap(function()
			written = ""
			require("lualine").refresh()
		end))
		require("lualine").refresh()
	end,
})

-- Pads the filename so it starts at the left edge of the window right of nvim-tree.
-- The left width is rebuilt from mode + branch (1-col padding each side, "" icon + space).
local function align_after_tree(str)
	local tree_width
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" and vim.api.nvim_win_get_position(win)[2] == 0 then
			tree_width = vim.api.nvim_win_get_width(win)
		end
	end
	if not tree_width then
		return str
	end
	local left = vim.fn.strdisplaywidth(require("lualine.utils.mode").get_mode()) + 2
	local branch = require("lualine.components.branch.git_branch").get_branch()
	if branch ~= "" then
		left = left + vim.fn.strdisplaywidth(branch) + 4
	end
	return string.rep(" ", math.max(tree_width + 1 - left - 1, 0)) .. str
end

local function flat_theme()
	package.loaded["lualine.themes.auto"] = nil
	local theme = require("lualine.themes.auto")
	local bg = theme.normal.c.bg
	for _, sections in pairs(theme) do
		for name, hl in pairs(sections) do
			if name == "a" then
				hl.fg, hl.gui = hl.bg, "bold"
			end
			hl.bg = bg
		end
	end
	return theme
end

local config = {
	options = {
		theme = flat_theme(),
		globalstatus = true,
		component_separators = "",
		section_separators = "",
	},
	extensions = {
		{
			filetypes = { "NvimTree" },
			sections = {
				lualine_a = { tree_folder },
				lualine_b = {
					{
						"branch",
						fmt = function(str)
							local folder = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
							local max = vim.api.nvim_win_get_width(0) - vim.fn.strdisplaywidth(folder) - 11
							if max < 5 then
								return ""
							end
							if vim.fn.strdisplaywidth(str) > max then
								return vim.fn.strcharpart(str, 0, max - 1) .. "…"
							end
							return str
						end,
					},
				},
			},
			inactive_sections = {
				lualine_a = { vim.deepcopy(tree_folder) },
			},
		},
	},
	sections = {
		lualine_b = { "branch" },
		lualine_c = { { "filename", fmt = align_after_tree } },
		lualine_x = {
			{
				function()
					return written
				end,
				cond = function()
					return written ~= ""
				end,
				color = "DiagnosticOk",
			},
			"diff",
			"diagnostics",
			{
				function()
					return require("noice").api.status.mode.get()
				end,
				cond = function()
					return package.loaded.noice ~= nil and require("noice").api.status.mode.has()
				end,
				color = "WarningMsg",
			},
			{ "lsp_status", ignore_lsp = { "copilot" } },
			{
				formatter,
				icon = "\u{f0262}",
				cond = function()
					return package.loaded.conform ~= nil
				end,
			},
			{
				"encoding",
				cond = function()
					return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8"
				end,
			},
			{
				"fileformat",
				cond = function()
					return vim.bo.fileformat ~= "unix"
				end,
			},
			{ "filetype", icons_enabled = false },
		},
		lualine_y = {},
		lualine_z = { "location" },
	},
}

lualine.setup(config)

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		config.options.theme = flat_theme()
		lualine.setup(config)
	end,
})
