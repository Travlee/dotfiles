-- Odin filetype & build/run configuration

-- Ensure .odin files are recognized as 'odin' filetype
vim.filetype.add {
  extension = {
    odin = 'odin',
  },
}

-- Persistent run arguments for session
local default_run_args = ''

-- Helper function to run odin commands in a split terminal
local function run_odin(subcmd, user_args)
  local raw_args = (user_args and user_args ~= '') and user_args or default_run_args
  local cmd

  if subcmd == 'run' then
    if not raw_args or raw_args:match('^%s*$') then
      cmd = 'odin run .'
    else
      local first_word, rest = raw_args:match('^(%S+)%s*(.*)$')
      local target = '.'
      local args_str = raw_args

      if first_word and not first_word:match('^-') then
        if first_word == '.' or first_word:match('%.odin$') or vim.fn.isdirectory(first_word) == 1 then
          target = first_word
          args_str = rest
        end
      end

      if args_str == nil or args_str:match('^%s*$') then
        cmd = 'odin run ' .. target
      else
        local has_dash_dash = false
        for token in args_str:gmatch('%S+') do
          if token == '--' then
            has_dash_dash = true
            break
          end
        end

        if has_dash_dash then
          cmd = 'odin run ' .. target .. ' ' .. args_str
        else
          cmd = 'odin run ' .. target .. ' -- ' .. args_str
        end
      end
    end
  else
    local target = (raw_args and raw_args ~= '') and raw_args or '.'
    cmd = 'odin build ' .. target
  end

  vim.cmd('split | terminal ' .. cmd)
end

-- Helper function to close split terminal window
local function close_terminal()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype == 'terminal' then
      vim.api.nvim_win_close(win, true)
      return
    end
  end
  pcall(vim.cmd, 'close')
end

-- Custom Neovim user commands
vim.api.nvim_create_user_command('OdinRun', function(opts)
  run_odin('run', opts.args)
end, { nargs = '*', complete = 'file', desc = 'Run odin project with optional arguments' })

vim.api.nvim_create_user_command('OdinBuild', function(opts)
  run_odin('build', opts.args)
end, { nargs = '*', complete = 'file', desc = 'Build odin project with optional arguments' })

vim.api.nvim_create_user_command('OdinSetArgs', function(opts)
  default_run_args = opts.args
  print('Odin default run args set to: "' .. default_run_args .. '"')
end, { nargs = '*', desc = 'Set default args for future OdinRun commands' })

vim.api.nvim_create_user_command('OdinCloseTerm', close_terminal, { desc = 'Close terminal split window' })

-- Keymaps
vim.keymap.set('n', '<leader>ob', '<cmd>OdinBuild<CR>', { desc = '[O]din [B]uild' })
vim.keymap.set('n', '<leader>or', '<cmd>OdinRun<CR>', { desc = '[O]din [R]un' })
vim.keymap.set('n', '<leader>os', function()
  vim.ui.input({ prompt = 'Set persistent Odin run args (current: "' .. default_run_args .. '"): ' }, function(input)
    if input ~= nil then
      default_run_args = input
      print('Odin default run args set to: "' .. default_run_args .. '"')
    end
  end)
end, { desc = '[O]din [S]et default run args' })

vim.keymap.set('n', '<leader>oa', function()
  vim.ui.input({ prompt = 'One-time Odin run args: ' }, function(input)
    if input then
      run_odin('run', input)
    end
  end)
end, { desc = '[O]din run with [A]rgs (one-time)' })

vim.keymap.set({ 'n', 't' }, '<leader>ox', close_terminal, { desc = '[O]din e[X]it terminal' })
vim.keymap.set({ 'n', 't' }, '<leader>tc', close_terminal, { desc = '[T]erminal [C]lose' })
