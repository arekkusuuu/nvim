local M = {}

local state_file = vim.fn.stdpath("data") .. "/last-colorscheme"
M.default = "tokyonight"

function M.get()
	local f = io.open(state_file, "r")
	if not f then
		return nil
	end
	local name = vim.trim(f:read("*l") or "")
	f:close()
	return name ~= "" and name or nil
end

function M.save(name)
	local f = io.open(state_file, "w")
	if f then
		f:write(name .. "\n")
		f:close()
	end
end

function M.set(name)
	if not vim.tbl_contains(vim.fn.getcompletion("", "color"), name) then
		return false
	end
	vim.cmd.colorscheme(name)
	return true
end

function M.setup()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("alex_persist_colorscheme", { clear = true }),
		callback = function(ev)
			if ev.match and ev.match ~= "" then
				M.save(ev.match)
			end
		end,
	})

	local name = M.get() or M.default
	if not M.set(name) then
		vim.notify("Colorscheme '" .. name .. "' introuvable, retour à " .. M.default, vim.log.levels.WARN)
		M.set(M.default)
	end
end

return M
