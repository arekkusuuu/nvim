vim.pack.add({
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/nvim-lua/plenary.nvim",
})

local todo_comments = require("todo-comments")

local keymap = vim.keymap

keymap.set("n", "]t", function()
	todo_comments.jump_next()
end, { desc = "Next todo comment" })

keymap.set("n", "[t", function()
	todo_comments.jump_prev()
end, { desc = "Previous todo comment" })

todo_comments.setup()
