vim.pack.add({
	"https://github.com/gbprod/substitute.nvim",
})

local substitute = require("substitute")

substitute.setup()

local keymap = vim.keymap

keymap.set("n", "<leader>r", substitute.operator, { desc = "Substitute with motion" })
keymap.set("n", "<leader>rr", substitute.line, { desc = "Substitute line" })
keymap.set("n", "<leader>R", substitute.eol, { desc = "Substitute to end of line" })
keymap.set("x", "<leader>r", substitute.visual, { desc = "Substitute in visual mode" })
