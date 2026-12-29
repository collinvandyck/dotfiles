local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
-- check for a file, not the directory, since an interrupted clone leaves the directory behind.
if not vim.uv.fs_stat(lazypath .. "/lua/lazy/init.lua") then
	vim.fn.delete(lazypath, "rf")
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		error("failed to clone lazy.nvim:\n" .. out)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
	-- do not automatically check for plugin updates.
	checker = { enabled = false, }
})
