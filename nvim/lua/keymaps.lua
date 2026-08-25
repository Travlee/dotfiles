-- vim.keymap.set("n", "<F5>", "<cmd>write | make<CR>", { desc = "Run CMake in current directory" })


-- KeyMaps for CMakeTools Plug
vim.keymap.set('n', '<leader>cg', ':CMakeGenerate<CR>', { desc = 'CMake Generate' })
vim.keymap.set('n', '<leader>cb', ':CMakeBuild<CR>', { desc = 'CMake Build' })
vim.keymap.set('n', '<leader>cr', ':CMakeRun<CR>', { desc = 'CMake Run' })
vim.keymap.set('n', '<leader>ct', ':CMakeTest<CR>', { desc = 'CMake Test' })
vim.keymap.set('n', '<leader>cs', ':CMakeSelectLaunchTarget<CR>', { desc = 'Select Launch Target' })
