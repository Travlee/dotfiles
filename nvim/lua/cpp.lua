local is_windows = vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1
local bit = require("bit")

-- Function to set makeprg dynamically for C++ files based on CMakeLists.txt presence
local function set_cpp_makeprg()
  local file_dir = vim.fn.expand('%:p:h')
  if file_dir == "" then
    return
  end
  -- Search upward for CMakeLists.txt starting from file's directory
  local cmake_roots = vim.fs.find('CMakeLists.txt', { upward = true, path = file_dir })

  if #cmake_roots > 0 then
    -- CMake project found
    local cmake_dir = vim.fs.dirname(cmake_roots[1])
    if is_windows then
      vim.opt_local.makeprg = "cmake -G Ninja -B \"" .. cmake_dir .. "\\build\" -S \"" .. cmake_dir .. "\" && cmake --build \"" .. cmake_dir .. "\\build\""
    else
      vim.opt_local.makeprg = "cmake -G Ninja -B \"" .. cmake_dir .. "/build\" -S \"" .. cmake_dir .. "\" && cmake --build \"" .. cmake_dir .. "/build\""
    end
  else
    -- Standard g++ compilation
    local src_dir = file_dir .. "/src"
    if vim.fn.isdirectory(src_dir) == 1 then
      if is_windows then
        vim.opt_local.makeprg = "g++ -Wall -Wextra -std=c++20 src\\*.cpp -o main.exe"
      else
        vim.opt_local.makeprg = "g++ -Wall -Wextra -std=c++20 src/*.cpp -o main"
      end
    else
      if is_windows then
        vim.opt_local.makeprg = "g++ -Wall -Wextra -std=c++20 % -o %:r.exe"
      else
        vim.opt_local.makeprg = "g++ -Wall -Wextra -std=c++20 % -o %:r"
      end
    end
  end
end

-- Set makeprg when entering a C++ file
vim.api.nvim_create_autocmd("FileType", {
  pattern = "cpp",
  callback = set_cpp_makeprg,
})

-- KEYMAPS
-- F5 to save and build (make)
vim.keymap.set("n", "<F5>", "<cmd>write | make<CR>", { desc = "Build project (CMake or g++)" })

-- F6 to toggle the Quickfix window
vim.keymap.set("n", "<F6>", function()
  local qf_exists = false
  for _, win in pairs(vim.fn.getwininfo()) do
    if win.quickfix == 1 then
      qf_exists = true
    end
  end
  if qf_exists then
    vim.cmd("cclose")
  else
    vim.cmd("copen")
  end
end, { desc = "Toggle Quickfix Window" })

-- Helper to find executables recursively in a directory
local function find_executables(dir, executables)
  for name, type in vim.fs.dir(dir) do
    local path = dir .. "/" .. name
    if type == "directory" then
      if name ~= "CMakeFiles" and name ~= ".charsets" then
        find_executables(path, executables)
      end
    elseif type == "file" then
      if is_windows then
        if name:match("%.exe$") then
          table.insert(executables, path)
        end
      else
        local stat = vim.loop.fs_stat(path)
        if stat then
          local is_exec = bit.band(stat.mode, 64) ~= 0
          local is_shared_lib = name:match("%.so$") or name:match("%.so%.")
          if is_exec and not is_shared_lib then
            table.insert(executables, path)
          end
        end
      end
    end
  end
end

-- Helper to get the newest executable inside the build directory
local function get_newest_executable(build_dir)
  local executables = {}
  local normalized_dir = build_dir:gsub("\\", "/")
  pcall(find_executables, normalized_dir, executables)
  
  if #executables == 0 then
    return nil
  end
  
  table.sort(executables, function(a, b)
    local stat_a = vim.loop.fs_stat(a)
    local stat_b = vim.loop.fs_stat(b)
    local mtime_a = stat_a and stat_a.mtime.sec or 0
    local mtime_b = stat_b and stat_b.mtime.sec or 0
    return mtime_a > mtime_b
  end)
  
  return executables[1]
end

-- F7 to run the compiled binary
vim.keymap.set("n", "<F7>", function()
  local file_dir = vim.fn.expand('%:p:h')
  if file_dir == "" then return end
  local cmake_roots = vim.fs.find('CMakeLists.txt', { upward = true, path = file_dir })
  
  local cmd
  if #cmake_roots > 0 then
    local cmake_dir = vim.fs.dirname(cmake_roots[1])
    local build_dir = cmake_dir .. "/build"
    cmd = get_newest_executable(build_dir)
    if not cmd then
      print("No executable found in build directory. Build first using F5!")
      return
    end
  else
    local src_dir = file_dir .. "/src"
    if vim.fn.isdirectory(src_dir) == 1 then
      if is_windows then
        cmd = "main.exe"
      else
        cmd = "./main"
      end
    else
      if is_windows then
        cmd = vim.fn.expand('%:p:r') .. ".exe"
      else
        cmd = "./" .. vim.fn.expand('%:t:r')
      end
    end
  end
  
  if cmd then
    -- Run binary in a split terminal pane
    vim.cmd("split | terminal " .. cmd)
  end
end, { desc = "Run compiled binary" })
