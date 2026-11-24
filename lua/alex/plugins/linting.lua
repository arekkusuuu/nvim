vim.pack.add({
	"https://github.com/mfussenegger/nvim-lint",
})

local lint = require("lint")

local function find_project_root()
	local bufname = vim.api.nvim_buf_get_name(0)
	if bufname == "" then
		return vim.fn.getcwd()
	end

	local root_patterns = {
		"biome.json",
		"biome.jsonc",
		"package.json",
		".git",
	}

	local root = vim.fs.dirname(vim.fs.find(root_patterns, {
		upward = true,
		path = vim.fs.dirname(bufname),
	})[1])

	return root or vim.fn.getcwd()
end

local function has_config(files)
	local root = find_project_root()
	for _, file in ipairs(files) do
		local full_path = root .. "/" .. file
		if vim.fn.filereadable(full_path) == 1 then
			return true
		end
	end
	return false
end

local function has_biome_config()
	return has_config({
		"biome.json",
		"biome.jsonc",
		".biomerc",
		".biomerc.json",
		".biomerc.jsonc",
		".biomerc.cjs",
	})
end

local function has_oxlint_config()
	return has_config({ ".oxlintrc.json" })
end

local function get_js_linters()
	local linters = {}
	if has_oxlint_config() then
		table.insert(linters, "oxlint")
	end
	if has_biome_config() then
		table.insert(linters, "biomejs")
	end
	return linters
end

local js_filetypes = {
	javascript = true,
	typescript = true,
	javascriptreact = true,
	typescriptreact = true,
	astro = true,
	json = true,
	jsonc = true,
}

lint.linters_by_ft = {
	python = { "pylint" },
}

local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
	group = lint_augroup,
	callback = function()
		if js_filetypes[vim.bo.filetype] then
			lint.try_lint(get_js_linters())
		else
			lint.try_lint()
		end
	end,
})
