vim.pack.add({
	"https://github.com/nvim-treesitter/nvim-treesitter",
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("alex-treesitter", { clear = true }),
	callback = function(args)
		local lang = vim.treesitter.language.get_lang(args.match:match("^[^.]+"))
		if not pcall(vim.treesitter.start, args.buf, lang) then
			return
		end
		if #vim.treesitter.query.get_files(lang, "indents") > 0 then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

require("nvim-treesitter").install({
	"json",
	"javascript",
	"typescript",
	"tsx",
	"go",
	"yaml",
	"html",
	"css",
	"scss",
	"python",
	"http",
	"prisma",
	"markdown",
	"markdown_inline",
	"svelte",
	"graphql",
	"bash",
	"lua",
	"vim",
	"dockerfile",
	"cpp",
	"gitignore",
	"query",
	"vimdoc",
	"c",
	"java",
	"rust",
	"ron",
	"angular",
	"terraform",
	"hcl",
	"astro",
})
