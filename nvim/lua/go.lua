-- Go LSP & formatting configuration

-- Ensure gopls is installed via Mason
local mr_ok, mr = pcall(require, 'mason-registry')
if mr_ok then
  mr.refresh(function()
    local ok, pkg = pcall(mr.get_package, 'gopls')
    if ok and not pkg:is_installed() then
      pkg:install()
    end
  end)
end

-- Configure and enable Go LSP (gopls)
vim.lsp.config('gopls', {})
vim.lsp.enable('gopls')

-- Use gopls LSP for Go formatting in conform.nvim (<leader>f)
local conform_ok, conform = pcall(require, 'conform')
if conform_ok then
  conform.formatters_by_ft.go = { lsp_format = 'prefer' }
end
