vim.pack.add({
	"https://github.com/williamboman/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
})

require("mason").setup({
	ui = {
		border = "rounded",
		icons = {
			package_installed = "✓",
			package_pending = "➜",
			package_uninstalled = "✗",
		},
	},
})

require("mason-tool-installer").setup({
	ensure_installed = {
		"lua-language-server",
		"typescript-language-server",
		"html-lsp",
		"css-lsp",
		"tailwindcss-language-server",
		"prisma-language-server",
		"emmet-ls",
		"emmet-language-server",
		"eslint-lsp",
		"marksman",
		"angular-language-server",
		"json-lsp",
		"pyright",
		"rust-analyzer",
		"dockerfile-language-server",
		"docker-compose-language-service",
		"yaml-language-server",
		"taplo",
		"terraform-ls",
		"astro-language-server",
		"jdtls",

		"prettierd",
		"stylua",
		"isort",
		"pylint",
		"ruff",
		"clangd",
		"biome",
		"oxlint",
		"oxfmt",
		"terraform",
		"google-java-format",
		"java-debug-adapter",
		"java-test",
	},
})
