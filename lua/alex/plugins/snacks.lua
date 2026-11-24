vim.pack.add({
	"https://github.com/folke/snacks.nvim",
})

require("snacks").setup({
	dashboard = { enabled = false },
	image = { enabled = true },
	statuscolumn = { enabled = true, folds = { open = true } },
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
