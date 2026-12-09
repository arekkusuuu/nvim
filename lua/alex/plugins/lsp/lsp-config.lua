vim.pack.add({
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/hrsh7th/cmp-nvim-lsp",
	"https://github.com/antosha417/nvim-lsp-file-operations",
	"https://github.com/b0o/schemastore.nvim",
})

require("lsp-file-operations").setup()

vim.filetype.add({
	pattern = {
		[".*/compose%.ya?ml"] = "yaml.docker-compose",
		[".*/compose%..+%.ya?ml"] = "yaml.docker-compose",
		[".*/docker%-compose%.ya?ml"] = "yaml.docker-compose",
		[".*/docker%-compose%..+%.ya?ml"] = "yaml.docker-compose",
	},
})

local keymap = vim.keymap

local function builtin(picker)
	return function()
		Snacks.picker[picker]()
	end
end

keymap.set("n", "<leader>d", vim.diagnostic.open_float, { noremap = true, silent = true })

vim.diagnostic.config({
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.HINT] = "󰠠 ",
			[vim.diagnostic.severity.INFO] = " ",
		},
	},
	virtual_text = { prefix = "●" },
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = true, wrap = true, max_width = 80 },
})

vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

local eslint_fix_group = vim.api.nvim_create_augroup("alex-eslint-fix", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("alex-lsp-attach", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client then
			return
		end
		local bufnr = event.buf
		local opts = { noremap = true, silent = true, buffer = bufnr }

		client.server_capabilities.documentFormattingProvider = false
		client.server_capabilities.documentRangeFormattingProvider = false

		if client.server_capabilities.definitionProvider then
			keymap.set("n", "gd", builtin("lsp_definitions"), opts)
		end
		if client.server_capabilities.referencesProvider then
			keymap.set("n", "gR", builtin("lsp_references"), opts)
		end
		if client.server_capabilities.implementationProvider then
			keymap.set("n", "gi", builtin("lsp_implementations"), opts)
		end
		if client.server_capabilities.typeDefinitionProvider then
			keymap.set("n", "gt", builtin("lsp_type_definitions"), opts)
		end

		keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
		keymap.set("n", "K", function()
			local ok, ufo = pcall(require, "ufo")
			if not (ok and ufo.peekFoldedLinesUnderCursor()) then
				vim.lsp.buf.hover()
			end
		end, opts)
		keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
		keymap.set({ "n", "v" }, "<leader>vca", vim.lsp.buf.code_action, opts)
		keymap.set("n", "<leader>rs", "<cmd>lsp restart<CR>", opts)

		if client.name == "docker_compose_language_service" then
			client.server_capabilities.completionProvider = nil
		end

		if client.name == "eslint" then
			vim.api.nvim_clear_autocmds({ group = eslint_fix_group, buffer = bufnr })
			vim.api.nvim_create_autocmd("BufWritePre", {
				group = eslint_fix_group,
				buffer = bufnr,
				command = "LspEslintFixAll",
			})
		end
	end,
})

vim.lsp.config("clangd", {
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--completion-style=detailed",
		"--header-insertion=never",
	},
	filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
	settings = {
		clangd = {
			fallbackFlags = { "-std=c++17", "-Wall", "-Wextra" },
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			completion = { callSnippet = "Replace" },
			workspace = {
				library = {
					vim.fn.expand("$VIMRUNTIME/lua"),
					vim.fn.stdpath("config") .. "/lua",
				},
			},
			telemetry = { enable = false },
		},
	},
})

local astro_ls_dir = vim.fn.stdpath("data") .. "/mason/packages/astro-language-server"

vim.lsp.config("ts_ls", {
	init_options = {
		hostInfo = "neovim",
		maxTsServerMemory = 4096,
		preferences = { importModuleSpecifierPreference = "non-relative" },
		plugins = {
			{ name = "@astrojs/ts-plugin", location = astro_ls_dir },
		},
	},
})

-- TypeScript 7 (native) ships no tsserver: its projects get `tsc --lsp`, the others ts_ls.
local function native_typescript(bufnr)
	local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
	local modules = vim.fs.find("node_modules", { path = dir, upward = true, type = "directory" })[1]
	local ok, pkg = pcall(vim.fn.readfile, (modules or "") .. "/typescript/package.json")
	local version = ok and vim.version.parse(vim.json.decode(table.concat(pkg)).version)
	return version and version.major >= 7 or false
end
for name, native in pairs({ ts_ls = false, tsc = true }) do
	local root_dir = vim.lsp.config[name].root_dir
	vim.lsp.config(name, {
		root_dir = function(bufnr, on_dir)
			if native_typescript(bufnr) == native then
				root_dir(bufnr, on_dir)
			end
		end,
	})
end
vim.lsp.config("tsc", {
	-- lspconfig's own cmd falls back to the global tsc: its binary cache is not shared with root_dir.
	cmd = function(dispatchers, config)
		local bin = vim.fs.joinpath(config.root_dir, "node_modules/.bin/tsc")
		return vim.lsp.rpc.start({ vim.fn.executable(bin) == 1 and bin or "tsc", "--lsp", "--stdio" }, dispatchers)
	end,
})

vim.lsp.config("astro", {
	before_init = function(_, config)
		local tsdk = require("lspconfig.util").get_typescript_server_path(config.root_dir)
		if not vim.uv.fs_stat(tsdk .. "/tsserverlibrary.js") then
			tsdk = astro_ls_dir .. "/node_modules/typescript/lib"
		end
		config.init_options.typescript.tsdk = tsdk
	end,
})

vim.lsp.config("angularls", {
	root_markers = { "angular.json" },
	workspace_required = true,
})

vim.lsp.config("html", {
	filetypes = { "html", "htmlangular" },
})

vim.lsp.config("tailwindcss", {
	-- lspconfig falls back to `.git` (Tailwind v4 has no config file), so it attached to every repo.
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		local markers = require("lspconfig.util").insert_package_json({
			"tailwind.config.js",
			"tailwind.config.cjs",
			"tailwind.config.mjs",
			"tailwind.config.ts",
		}, "tailwindcss", fname)
		local root = vim.fs.root(bufnr, markers)
		if root then
			on_dir(root)
		end
	end,
	filetypes = {
		"html",
		"htmlangular",
		"css",
		"scss",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"vue",
		"svelte",
		"astro",
	},
	settings = {
		tailwindCSS = {
			includeLanguages = {
				htmlangular = "html",
				typescript = "javascript",
				typescriptreact = "javascript",
			},
			classAttributes = {
				"class",
				"className",
				"class:list",
				"classList",
				"ngClass",
			},
			lint = {
				cssConflict = "warning",
				invalidApply = "error",
				invalidConfigPath = "error",
				invalidScreen = "error",
				invalidTailwindDirective = "error",
				invalidVariant = "error",
				recommendedVariantOrder = "warning",
			},
			validate = true,
			experimental = {
				classRegex = {
					{ "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
					{ "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
					{ "cn\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
				},
			},
		},
	},
})

vim.lsp.config("jsonls", {
	settings = {
		json = { validate = { enable = true } },
	},
	before_init = function(_, config)
		config.settings.json.schemas = require("schemastore").json.schemas()
	end,
})

vim.lsp.config("pyright", {
	settings = {
		python = {
			analysis = {
				autoSearchPaths = true,
				useLibraryCodeForTypes = true,
				diagnosticMode = "openFilesOnly",
				typeCheckingMode = "basic",
			},
		},
	},
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = {
				command = "clippy",
				extraArgs = { "--no-deps" },
			},
		},
	},
})

vim.lsp.config("yamlls", {
	settings = {
		yaml = {
			validate = true,
			hover = true,
			completion = true,
			schemaStore = { enable = false, url = "" },
			schemas = {
				kubernetes = {
					"*-deployment.yaml",
					"*-service.yaml",
					"*-ingress.yaml",
					"*-configmap.yaml",
					"*-secret.yaml",
					"*-pod.yaml",
					"*-daemonset.yaml",
					"*-statefulset.yaml",
					"*-cronjob.yaml",
					"*-job.yaml",
					"k8s/**/*.yaml",
					"k8s/**/*.yml",
					"kubernetes/**/*.yaml",
					"kubernetes/**/*.yml",
					"manifests/**/*.yaml",
					"manifests/**/*.yml",
				},
			},
		},
	},
	before_init = function(_, config)
		local yaml = config.settings.yaml
		yaml.schemas = vim.tbl_extend("force", require("schemastore").yaml.schemas(), yaml.schemas)
	end,
})

vim.lsp.config("taplo", {
	settings = {
		evenBetterToml = {
			schema = {
				associations = {
					["Cargo\\.toml$"] = "https://www.schemastore.org/cargo.json",
					["pyproject\\.toml$"] = "https://www.schemastore.org/pyproject.json",
				},
			},
		},
	},
})

vim.lsp.enable({
	"clangd",
	"lua_ls",
	"ts_ls",
	"tsc",
	"eslint",
	"angularls",
	"html",
	"cssls",
	"tailwindcss",
	"prismals",
	"jsonls",
	"pyright",
	"rust_analyzer",
	"dockerls",
	"docker_compose_language_service",
	"yamlls",
	"taplo",
	"terraformls",
	"astro",
})
