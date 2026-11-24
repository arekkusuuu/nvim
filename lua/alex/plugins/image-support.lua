vim.pack.add({
	"https://github.com/HakonHarnes/img-clip.nvim",
})

require("img-clip").setup({
	filetypes = {
		NvimTree = { template = "" },
	},

	default = {
		insert_mode_after_paste = true,
		url_encode_path = true,
		template = "$FILE_PATH$CURSOR",
		use_cursor_in_template = true,

		prompt_for_file_name = true,
		show_dir_path_in_prompt = true,

		use_absolute_path = false,
		relative_to_current_file = true,

		embed_image_as_base64 = false,
		max_base64_size = 10,

		dir_path = function()
			return require("alex.utils.paste").img_dir_path()
		end,
	},
})

vim.keymap.set("n", "<leader>pi", "<cmd>PasteImage<cr>", { desc = "Paste image from system clipboard" })
