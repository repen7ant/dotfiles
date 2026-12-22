vim.wo.number = true
vim.o.relativenumber = true
vim.o.cursorline = true
vim.o.clipboard = 'unnamedplus'

if vim.env.SSH_TTY then
	local osc52 = require('vim.ui.clipboard.osc52')
	local last = { {}, 'v' }
	local function copy(reg)
		local send = osc52.copy(reg)
		return function(lines, regtype)
			last = { lines, regtype }
			send(lines)
		end
	end
	local function paste()
		return last
	end
	vim.g.clipboard = {
		name = 'OSC 52',
		copy = { ['+'] = copy('+'), ['*'] = copy('*') },
		paste = { ['+'] = paste, ['*'] = paste },
	}
end
vim.o.wrap = false
vim.o.linebreak = true

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    vim.opt_local.breakindent = true
    vim.opt_local.breakindentopt = 'list:-1'
  end,
})
vim.o.mouse = 'a'
vim.o.autoindent = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = 4
vim.o.expandtab = true
vim.o.pumheight = 10
vim.o.cmdheight = 1
