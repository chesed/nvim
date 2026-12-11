-- lua/user/init.lua

local config_dir = vim.fn.stdpath("config") .. "/lua/user"

-- Use entry_type instead of type to avoid shadowing Lua's built-in type() function
for name, entry_type in vim.fs.dir(config_dir) do
   if entry_type == "file" and name:match("%.lua$") then
      local module_name = name:sub(1, -5)

      if module_name ~= "init" then
         local ok, mod = pcall(require, "user." .. module_name)

         if not ok then
            vim.notify("Error loading user." .. module_name .. ":\n" .. tostring(mod), vim.log.levels.ERROR)
         -- Now type(mod) calls Lua's global type function safely
         elseif type(mod) == "table" and type(mod.setup) == "function" then
            mod.setup()
         end
      end
   end
end
